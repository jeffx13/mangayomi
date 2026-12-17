import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mangayomi/eval/interface.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/src/rust/frb_generated.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/log.dart';

Future<dynamic> _callService(
  ExtensionService service,
  String? serviceType, {
  String? url,
  int? page,
  String? query,
  List<dynamic>? filterList,
}) async {
  switch (serviceType) {
    case 'getDetail':
      return await service.getDetail(url!);
    case 'getPopular':
      return await service.getPopular(page!);
    case 'getLatestUpdates':
      return await service.getLatestUpdates(page!);
    case 'search':
      return await service.search(query!, page!, filterList!);
    case 'getVideoList':
      return await service.getVideoList(url!);
    case 'getDanmaku':
      return await service.getDanmaku(url!);
    case 'getPageList':
      return await service.getPageList(url!);
    case 'getHtmlContent':
      return await service.getHtmlContent(query ?? '', url!);
    case 'getHeaders':
      return service.getHeaders();
    default:
      throw Exception('Unknown service type: $serviceType');
  }
}

/// A JavaScript source's comments, fetched and read in an isolate of their
/// own: a popular episode has tens of thousands, and reading them held the
/// app's own thread, the video's picture with it, for a second or more.
Future<List<Danmaku>> _danmakuApart(Source source, String url) async {
  final database = isar.directory!;
  final (port, token, logging) = (cfPort, webviewBridgeToken, useLogger);
  final (comments, failure, logs) = await Isolate.run(() async {
    try {
      await RustLib.init();
    } catch (e) {
      // MClient has Dart's HTTP client to fall back on.
      Logger.add(LoggerLevel.warning, 'getDanmaku: $e');
    }
    isar = await StorageProvider().initDB(database);
    cfPort = port;
    webviewBridgeToken = token;
    useLogger = logging;
    var comments = const <Danmaku>[];
    Object? failure;
    try {
      comments = await withExtensionService(
        source,
        '',
        (service) => service.getDanmaku(url),
      );
    } catch (e) {
      failure = e;
    }
    await isar.close();
    return (comments, failure, Logger.logs);
  });
  for (final (level, line, _) in logs) {
    Logger.add(level, line);
  }
  if (failure != null) throw failure;
  return comments;
}

class _IsolateData {
  final SendPort sendPort;
  final RootIsolateToken rootIsolateToken;

  _IsolateData({required this.sendPort, required this.rootIsolateToken});
}

class _IsolateWorker {
  Isolate? isolate;
  ReceivePort? receivePort;
  StreamSubscription? receiveSub;
  SendPort? sendPort;
  ReceivePort? exitPort;
  bool isBusy = false;
  bool retired = false;

  Future<void> start(
    RootIsolateToken rootToken, {
    required void Function() onExit,
  }) async {
    receivePort = ReceivePort();
    exitPort = ReceivePort()..listen((_) => onExit());
    isolate = await Isolate.spawn(
      GetIsolateService._getIsolateServiceEntryPoint,
      _IsolateData(
        sendPort: receivePort!.sendPort,
        rootIsolateToken: rootToken,
      ),
      onExit: exitPort!.sendPort,
    );

    final completer = Completer<SendPort>();
    receiveSub = receivePort!.listen((message) {
      if (message is SendPort) {
        completer.complete(message);
      }
      if (message is String) {
        final logged = redactHeadersInText(message);
        if (logged.startsWith('LoggerLevel.warning:')) {
          Logger.add(
            LoggerLevel.warning,
            logged.replaceFirst('LoggerLevel.warning:', ''),
          );
        } else {
          Logger.add(LoggerLevel.info, logged);
        }
        if (kDebugMode) {
          print(message.replaceFirst('LoggerLevel.warning:', ''));
        }
      }
    });

    sendPort = await completer.future.timeout(
      const Duration(seconds: 5),
      onTimeout: () => throw StateError('Isolate handshake timed out'),
    );
  }

  Future<void> stop() async {
    retired = true;
    exitPort?.close();
    sendPort?.send('dispose');
    isolate?.kill(priority: Isolate.immediate);
    await receiveSub?.cancel();
    receivePort?.close();
  }
}

class GetIsolateService {
  bool _isRunning = false;
  final List<_IsolateWorker> _workers = [];
  final List<Completer<_IsolateWorker>> _pendingWorkers = [];
  static const int _poolSize = 4;

  Future<void>? _starting;

  Future<void> start() {
    if (_isRunning) return Future.value();
    return _starting ??= _spawnPool().whenComplete(() => _starting = null);
  }

  Future<void> _spawnPool() async {
    try {
      final rootToken = RootIsolateToken.instance!;
      for (int i = 0; i < _poolSize; i++) {
        final worker = _IsolateWorker();
        _workers.add(worker);
        await worker.start(rootToken, onExit: () => _retire(worker));
      }
      _isRunning = true;
    } catch (_) {
      for (final worker in _workers) {
        await worker.stop();
      }
      _workers.clear();
      rethrow;
    }
  }

  static Future<void> _getIsolateServiceEntryPoint(
    _IsolateData isolateData,
  ) async {
    BackgroundIsolateBinaryMessenger.ensureInitialized(
      isolateData.rootIsolateToken,
    );

    await initializeDateFormatting();

    isar = await StorageProvider().initDB(null, inspector: kDebugMode);

    final receivePort = ReceivePort();
    Zone.current
        .fork(
          specification: ZoneSpecification(
            print: (self, parent, zone, line) {
              isolateData.sendPort.send(line);
            },
          ),
        )
        .run(() async {
          isolateData.sendPort.send(receivePort.sendPort);
          receivePort.listen((message) async {
            if (message is Map<String, dynamic>) {
              final responsePort = message['responsePort'] as SendPort;
              try {
                final url = message['url'] as String?;
                final page = message['page'] as int?;
                final query = message['query'] as String?;
                final filterList = message['filterList'] as List?;
                final source = message['source'] as Source?;
                final proxyServer = message['proxyServer'] as String?;
                final serviceType = message['serviceType'] as String?;
                final useLoggerValue = message['useLogger'] as bool?;
                cfPort = message['cfPort'] as int;
                webviewBridgeToken =
                    message['webviewBridgeToken'] as String? ?? '';
                if (useLoggerValue != null) {
                  useLogger = useLoggerValue;
                }
                final result = await withExtensionService(
                  source!,
                  proxyServer ?? '',
                  (service) => _callService(
                    service,
                    serviceType,
                    url: url,
                    page: page,
                    query: query,
                    filterList: filterList,
                  ),
                );
                responsePort.send({'success': true, 'data': result});
              } catch (e) {
                responsePort.send({'success': false, 'error': e.toString()});
              } finally {
                useLogger = false;
              }
            } else if (message == 'dispose') {
              receivePort.close();
            }
          });
        });
  }

  Future<_IsolateWorker> _getAvailableWorker() async {
    if (!_isRunning) {
      throw Exception('Isolate service not running');
    }
    for (final worker in _workers) {
      if (!worker.isBusy) {
        worker.isBusy = true;
        return worker;
      }
    }
    final completer = Completer<_IsolateWorker>();
    _pendingWorkers.add(completer);
    return completer.future;
  }

  /// Drops a worker that died or timed out and spawns its replacement, so
  /// the pool never hands out an isolate that cannot answer.
  void _retire(_IsolateWorker worker) {
    if (worker.retired) return;
    _workers.remove(worker);
    unawaited(worker.stop());
    unawaited(_replaceWorker());
  }

  Future<void> _replaceWorker() async {
    final worker = _IsolateWorker()..isBusy = true;
    try {
      await worker.start(
        RootIsolateToken.instance!,
        onExit: () => _retire(worker),
      );
    } catch (error, stack) {
      unawaited(worker.stop());
      recordError(error, stack: stack, source: 'isolate_service');
      if (_workers.isEmpty) {
        _isRunning = false;
        for (final pending in _pendingWorkers) {
          if (!pending.isCompleted) pending.completeError(error);
        }
        _pendingWorkers.clear();
      }
      return;
    }
    if (!_isRunning) {
      unawaited(worker.stop());
      return;
    }
    _workers.add(worker);
    _releaseWorker(worker);
  }

  void _releaseWorker(_IsolateWorker worker) {
    worker.isBusy = false;
    if (_pendingWorkers.isNotEmpty) {
      final next = _pendingWorkers.removeAt(0);
      worker.isBusy = true;
      next.complete(worker);
    }
  }

  Future<T> get<T>({
    String? url,
    int? page,
    String? query,
    List<dynamic>? filterList,
    Source? source,
    String? serviceType,
    String? proxyServer,
    bool? useLogger,
  }) async {
    if (source?.sourceCodeLanguage != SourceCodeLanguage.lnreader) {
      final answer =
          serviceType == 'getDanmaku' &&
              source!.sourceCodeLanguage == SourceCodeLanguage.javascript
          ? _danmakuApart(source, url!) as Future<T>
          : withExtensionService(
              source!,
              proxyServer ?? '',
              (service) async => await _callService(
                service,
                serviceType,
                url: url,
                page: page,
                query: query,
                filterList: filterList,
              ) as T,
            );
      return answer.timeout(
        const Duration(seconds: 60),
        onTimeout: () => throw TimeoutException(
          'No response from ${source.name}',
          const Duration(seconds: 60),
        ),
      );
    }
    if (!_isRunning) {
      await start();
    }

    final worker = await _getAvailableWorker();
    final responsePort = ReceivePort();
    final completer = Completer<T>();
    late final StreamSubscription sub;

    final timer = Timer(const Duration(seconds: 40), () {
      if (!completer.isCompleted) {
        sub.cancel();
        responsePort.close();
        // The isolate may still be inside a script's loop; a new one takes its place.
        _retire(worker);
        completer.completeError(
          TimeoutException(
            'No response from ${source?.name ?? 'the source'}',
            const Duration(seconds: 40),
          ),
        );
      }
    });

    sub = responsePort.listen((response) {
      timer.cancel();
      sub.cancel();
      responsePort.close();
      _releaseWorker(worker);
      if (completer.isCompleted) return;
      if (response is Map<String, dynamic>) {
        if (response['success'] == true) {
          completer.complete(response['data'] as T);
        } else {
          completer.completeError(response['error']);
        }
      } else {
        completer.completeError('Invalid isolate response: $response');
      }
    });

    try {
      worker.sendPort!.send({
        'url': ?url,
        'page': ?page,
        'query': ?query,
        'filterList': ?filterList,
        'serviceType': ?serviceType,
        'source': ?source,
        'proxyServer': ?proxyServer,
        'responsePort': responsePort.sendPort,
        'useLogger': ?useLogger,
        'cfPort': cfPort,
        'webviewBridgeToken': webviewBridgeToken,
      });
    } catch (e) {
      timer.cancel();
      sub.cancel();
      responsePort.close();
      _releaseWorker(worker);
      completer.completeError(e);
    }

    return completer.future;
  }

  Future<void> stop() async {
    if (!_isRunning) {
      return;
    }

    for (final worker in _workers) {
      await worker.stop();
    }
    _workers.clear();
    for (final pending in _pendingWorkers) {
      if (!pending.isCompleted) {
        pending.completeError(StateError('Isolate service stopped'));
      }
    }
    _pendingWorkers.clear();
    _isRunning = false;
  }
}

final getIsolateService = GetIsolateService();
