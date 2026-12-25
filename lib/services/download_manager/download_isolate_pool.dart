import 'dart:async';
import 'dart:collection';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/file_download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/ts_info.dart';
import 'package:mangayomi/services/download_manager/segment_download.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/src/rust/frb_generated.dart';

final downloadTaskCancellation = <String, bool>{};

/// Workers are kept and reused: an isolate per download costs too much.
class DownloadIsolatePool {
  static DownloadIsolatePool? _instance;

  /// Null for a worker added by [grow] that no task has reached yet.
  final List<_PoolWorker?> _workers = [];
  final Queue<_DownloadTask> _taskQueue = Queue();
  final Set<int> _availableWorkers = {}; // Track available workers by index
  int poolSize;
  bool _initialized = false;
  Future<void>? _initializing;
  final Map<String, _PoolWorker> _runningTasks = {};
  void Function(SendPort)? _testWorkerEntryPoint;

  @visibleForTesting
  DownloadIsolatePool.forTesting({
    this.poolSize = 1,
    required void Function(SendPort) workerEntryPoint,
  }) : _testWorkerEntryPoint = workerEntryPoint;

  DownloadIsolatePool._() : poolSize = 1;

  /// Get the singleton instance of the pool
  static DownloadIsolatePool get instance {
    _instance ??= DownloadIsolatePool._();
    return _instance!;
  }

  /// Exercises the real file/HTTP worker without the optional Rust transport.
  /// Tests run on CI before the native app library is built.
  @visibleForTesting
  static void configureForTesting() {
    _instance?.dispose();
    _instance = DownloadIsolatePool.forTesting(
      workerEntryPoint: _dartHttpWorkerEntryPoint,
    );
  }

  /// Raises the pool to [size] workers, one for each download the person
  /// lets run at once. They are spawned by the first download, not at launch.
  void grow(int size) {
    if (size <= poolSize) return;
    poolSize = size;
    if (!_initialized) return;
    while (_workers.length < size) {
      _availableWorkers.add(_workers.length);
      _workers.add(null);
    }
    _processQueue();
  }

  /// Initialize the Isolate pool
  Future<void> initialize() =>
      _initializing ??= _initialize().catchError((Object error) {
        for (final worker in _workers) {
          worker?.dispose();
        }
        _workers.clear();
        _availableWorkers.clear();
        _initializing = null;
        throw error;
      });

  Future<void> _initialize() async {
    if (_initialized) return;

    if (kDebugMode) {
      print('[DownloadPool] Initializing with $poolSize workers...');
    }

    for (int i = 0; i < poolSize; i++) {
      final worker = await _PoolWorker.create(
        i,
        entryPoint: _testWorkerEntryPoint,
      );
      _workers.add(worker);
      _availableWorkers.add(i); // All workers start as available
    }

    _initialized = true;
    if (kDebugMode) {
      print('[DownloadPool] Pool initialized with $poolSize workers');
    }
  }

  /// Submit a file download task (manga/anime)
  Future<bool> _prepareSubmission(
    String taskId,
    void Function(Exception) onError,
  ) async {
    downloadTaskCancellation[taskId] = false;
    try {
      if (!_initialized) await initialize();
    } catch (_) {
      downloadTaskCancellation.remove(taskId);
      rethrow;
    }
    if (downloadTaskCancellation[taskId] == true) {
      downloadTaskCancellation.remove(taskId);
      onError(const DownloadCancelledException());
      return false;
    }
    return true;
  }

  Future<void> submitFileDownload({
    required String taskId,
    required List<PageUrl> pageUrls,
    required int concurrentDownloads,
    required ItemType itemType,
    required void Function(DownloadProgress) onProgress,
    required void Function() onComplete,
    required void Function(Exception) onError,
  }) async {
    if (!await _prepareSubmission(taskId, onError)) return;

    final receivePort = ReceivePort();
    final task = _DownloadTask(
      taskId: taskId,
      type: _TaskType.fileDownload,
      params: FileDownloadParams(
        pageUrls: pageUrls,
        concurrentDownloads: concurrentDownloads,
        itemType: itemType,
      ),
      sendPort: receivePort.sendPort,
    );

    _listenToTask(receivePort, taskId, onProgress, onComplete, onError);
    _enqueueTask(task);
  }

  void _listenToTask(
    ReceivePort receivePort,
    String taskId,
    void Function(DownloadProgress) onProgress,
    void Function() onComplete,
    void Function(Exception) onError,
  ) {
    receivePort.listen((message) {
      if (message is DownloadProgress) {
        onProgress(message);
      } else if (message is DownloadComplete || message is Exception) {
        downloadTaskCancellation.remove(taskId);
        receivePort.close();
        if (message is DownloadComplete) onComplete();
        if (message is Exception) onError(message);
      }
    });
  }

  /// Submit an M3U8 segment download task
  Future<void> submitM3u8Download({
    required String taskId,
    required List<TsInfo> segments,
    required String tempDir,
    required Uint8List? key,
    required Uint8List? iv,
    required int? mediaSequence,
    required int concurrentDownloads,
    required Map<String, String>? headers,
    required ItemType itemType,
    required void Function(DownloadProgress) onProgress,
    required void Function() onComplete,
    required void Function(Exception) onError,
  }) async {
    if (!await _prepareSubmission(taskId, onError)) return;

    final receivePort = ReceivePort();
    final task = _DownloadTask(
      taskId: taskId,
      type: _TaskType.m3u8Download,
      params: M3u8DownloadParams(
        segments: segments,
        tempDir: tempDir,
        key: key,
        iv: iv,
        mediaSequence: mediaSequence,
        concurrentDownloads: concurrentDownloads,
        headers: headers,
        itemType: itemType,
      ),
      sendPort: receivePort.sendPort,
    );

    _listenToTask(receivePort, taskId, onProgress, onComplete, onError);

    _enqueueTask(task);
  }

  /// Cancel a download task
  void cancelTask(String taskId) {
    if (downloadTaskCancellation.containsKey(taskId)) {
      downloadTaskCancellation[taskId] = true;
    }
    final queued = _taskQueue.where((task) => task.taskId == taskId).toList();
    _taskQueue.removeWhere((task) => task.taskId == taskId);
    for (final task in queued) {
      task.sendPort.send(const DownloadCancelledException());
    }
    _runningTasks[taskId]?.cancelCurrentTask();
  }

  /// Add a task to the queue and try to process it
  void _enqueueTask(_DownloadTask task) {
    _taskQueue.add(task);
    _processQueue();
  }

  /// Process the task queue
  void _processQueue() {
    while (_taskQueue.isNotEmpty && _availableWorkers.isNotEmpty) {
      final task = _taskQueue.removeFirst();
      final workerIndex = _availableWorkers.first;
      _availableWorkers.remove(workerIndex);
      if (kDebugMode) {
        print(
          '[DownloadPool] Worker $workerIndex starting task ${task.taskId}',
        );
      }

      unawaited(_runTask(task, workerIndex));
    }
  }

  /// A failed respawn costs that task, not the worker's slot.
  Future<void> _runTask(_DownloadTask task, int workerIndex) async {
    try {
      var worker = _workers[workerIndex];
      if (worker == null || worker.terminated) {
        worker = _workers[workerIndex] = await _PoolWorker.create(
          workerIndex,
          entryPoint: _testWorkerEntryPoint,
        );
      }
      if (downloadTaskCancellation[task.taskId] == true) {
        task.sendPort.send(const DownloadCancelledException());
      } else {
        _runningTasks[task.taskId] = worker;
        await worker.executeTask(task);
      }
    } catch (e) {
      task.sendPort.send(
        DownloadPoolException('Download worker could not start', e),
      );
    } finally {
      _runningTasks.remove(task.taskId);
      if (workerIndex < _workers.length) {
        _availableWorkers.add(workerIndex);
        if (kDebugMode) {
          print(
            '[DownloadPool] Worker $workerIndex finished task ${task.taskId}, available workers: ${_availableWorkers.length}',
          );
        }
        _processQueue();
      }
    }
  }

  /// Number of pending tasks
  int get pendingTasks => _taskQueue.length;

  /// Number of active workers
  int get activeWorkers => _workers.length - _availableWorkers.length;

  /// Close the pool
  void dispose() {
    for (final worker in _workers) {
      worker?.dispose();
    }
    _workers.clear();
    _taskQueue.clear();
    _availableWorkers.clear();
    downloadTaskCancellation.clear();
    _initialized = false;
    _initializing = null;
    _runningTasks.clear();
  }
}

/// Supported task types
enum _TaskType { fileDownload, m3u8Download }

/// Download task
class _DownloadTask {
  final String taskId;
  final _TaskType type;
  final dynamic params;
  final SendPort sendPort;

  _DownloadTask({
    required this.taskId,
    required this.type,
    required this.params,
    required this.sendPort,
  });
}

/// Pool worker that executes tasks in a persistent Isolate
class _PoolWorker {
  final int id;
  late Isolate _isolate;
  late SendPort _sendPort;
  late ReceivePort _receivePort;
  final Completer<void> _ready = Completer();
  void Function(Exception)? _cancelCurrent;
  bool terminated = false;

  void cancelCurrentTask() =>
      _cancelCurrent?.call(const DownloadCancelledException());

  _PoolWorker._(this.id);

  static Future<_PoolWorker> create(
    int id, {
    void Function(SendPort)? entryPoint,
  }) async {
    final worker = _PoolWorker._(id);
    await worker._spawn(entryPoint);
    return worker;
  }

  Future<void> _spawn(void Function(SendPort)? entryPoint) async {
    _receivePort = ReceivePort();

    _isolate = await Isolate.spawn(
      entryPoint ?? _workerEntryPoint,
      _receivePort.sendPort,
      onError: _receivePort.sendPort,
      onExit: _receivePort.sendPort,
    );

    final completer = Completer<SendPort>();
    _receivePort.listen((message) {
      if (message is SendPort) {
        if (!completer.isCompleted) completer.complete(message);
      } else {
        final error = DownloadPoolException(
          'Download worker exited or failed to initialize',
          message,
        );
        if (!completer.isCompleted) {
          completer.completeError(error);
        } else if (_cancelCurrent != null) {
          _cancelCurrent!(error);
        } else {
          // Died idle: the pool replaces it before its next task.
          terminated = true;
          _receivePort.close();
        }
      }
    });

    try {
      _sendPort = await completer.future.timeout(const Duration(seconds: 30));
    } catch (_) {
      _isolate.kill(priority: Isolate.immediate);
      _receivePort.close();
      rethrow;
    }
    _ready.complete();
  }

  /// Execute a task in this worker
  Future<void> executeTask(_DownloadTask task) async {
    await _ready.future;

    final completer = Completer<void>();

    final taskPort = ReceivePort();
    _cancelCurrent = (error) {
      // Cancellation must stop disk writes and settle the waiting downloader,
      // otherwise its per-source gate remains held forever.
      _cancelCurrent = null;
      terminated = true;
      _isolate.kill(priority: Isolate.immediate);
      _receivePort.close();
      taskPort.close();
      task.sendPort.send(error);
      if (!completer.isCompleted) completer.complete();
    };

    taskPort.listen((message) {
      task.sendPort.send(message);

      if (message is DownloadComplete || message is Exception) {
        _cancelCurrent = null;
        taskPort.close();
        completer.complete();
      }
    });

    _sendPort.send(
      _WorkerTask(
        taskId: task.taskId,
        type: task.type,
        params: task.params,
        replyPort: taskPort.sendPort,
      ),
    );

    return completer.future;
  }

  void dispose() {
    _isolate.kill();
    _receivePort.close();
  }
}

/// Task sent to the worker
class _WorkerTask {
  final String taskId;
  final _TaskType type;
  final dynamic params;
  final SendPort replyPort;

  _WorkerTask({
    required this.taskId,
    required this.type,
    required this.params,
    required this.replyPort,
  });
}

/// Isolate worker entry point
void _workerEntryPoint(SendPort mainPort) async {
  await RustLib.init();

  await _runWorker(
    mainPort,
    MClient.httpClient(settings: MClient.downloadSettings),
  );
}

void _dartHttpWorkerEntryPoint(SendPort mainPort) async {
  await _runWorker(
    mainPort,
    MClient.httpClient(reqcopyWith: {'useDartHttpClient': true}),
  );
}

Future<void> _runWorker(SendPort mainPort, Client httpClient) async {
  final receivePort = ReceivePort();

  mainPort.send(receivePort.sendPort);

  if (kDebugMode) {
    print('[Download worker] Ready');
  }

  await for (final message in receivePort) {
    if (message is _WorkerTask) {
      try {
        if (message.type == _TaskType.fileDownload) {
          await processFileDownload(
            message.params as FileDownloadParams,
            message.replyPort,
            httpClient,
          );
        } else if (message.type == _TaskType.m3u8Download) {
          await processM3u8Download(
            message.params as M3u8DownloadParams,
            message.replyPort,
            httpClient,
          );
        }
      } catch (e) {
        message.replyPort.send(DownloadPoolException('Task failed', e));
      }
    }
  }
}
