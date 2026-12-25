import 'dart:async';
import 'dart:ffi';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/decoder_worker.dart';
import 'package:mangayomi/services/reader/page_ground.dart';

class DecodeParams {
  final String filePath;
  final int left;
  final int top;
  final int right;
  final int bottom;
  final int sampleSize;
  final bool cropBorders;

  DecodeParams({
    required this.filePath,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    required this.sampleSize,
    this.cropBorders = false,
  });
}

class DecodeResult {
  final int? pointerAddress;
  final int width;
  final int height;
  final String? error;

  DecodeResult({
    this.pointerAddress,
    this.width = 0,
    this.height = 0,
    this.error,
  });
}

/// Queues decoding jobs for the native decoder's isolate.
class FfiImageDecoder {
  bool _isRunning = false;
  Future<void>? _startFuture;
  Isolate? _cIsolate;
  ReceivePort? _receivePort;
  SendPort? _sendPort;

  final List<_DecodeJob> _queue = [];
  // The isolate runs its jobs one after another, so a second queued job only
  // waits there, out of reach of priority and cancel.
  static const int _maxConcurrent = 1;
  int _activeJobs = 0;

  void cancel(Object token) {
    _queue.removeWhere((job) {
      if (job.cancelToken != token) return false;
      job.cancel();
      return true;
    });
  }

  Future<void> start() {
    if (_isRunning) {
      return Future.value();
    }
    _startFuture ??= _doStart();
    return _startFuture!;
  }

  Future<void> _doStart() async {
    try {
      await _initCIsolate();
    } catch (e, stackTrace) {
      if (kDebugMode) {
        print('Error starting FFI isolate: $e');
        print(stackTrace);
      }
      await stop();
    } finally {
      _startFuture = null;
    }
  }

  Future<void> _initCIsolate() async {
    _receivePort = ReceivePort();

    _cIsolate = await Isolate.spawn(decoderWorker, _receivePort!.sendPort);

    final completer = Completer<SendPort>();
    _receivePort!.listen((message) {
      if (message is SendPort) {
        completer.complete(message);
      }
    });

    _sendPort = await completer.future;
    _isRunning = true;
  }

  Future<DecodeResult> decodeRegionAsync(
    DecodeParams params, {
    Object? cancelToken,
  }) async {
    await start();
    if (_sendPort == null) {
      if (kDebugMode) {
        print('FfiImageDecoder isolate is not running');
      }
      return DecodeResult(error: 'The image decoder is not running');
    }

    final completer = Completer<DecodeResult>();
    final job = _DecodeJob(
      params: params,
      completer: completer,
      cancelToken: cancelToken,
    );

    _queue.add(job);
    _processNext();

    return completer.future;
  }

  /// The width and height of [filePath], or null when the job was cancelled.
  /// Completes with an error when the file cannot be read.
  Future<List<int>?> getImageDimensionsAsync(
    String filePath, {
    bool cropBorders = false,
    Object? cancelToken,
  }) async {
    await start();
    if (_sendPort == null) {
      if (kDebugMode) {
        print('FfiImageDecoder isolate is not running');
      }
      throw StateError('The image decoder is not running');
    }

    final completer = Completer<List<int>?>();
    final job = _DecodeJob(
      params: DecodeParams(
        filePath: filePath,
        left: 0,
        top: 0,
        right: 0,
        bottom: 0,
        sampleSize: 1,
        cropBorders: cropBorders,
      ),
      completer: completer,
      cancelToken: cancelToken,
      action: 'getDimensions',
    );

    _queue.add(job);
    _processNext();

    return completer.future;
  }

  /// Null when it cannot be read; [keep] leaves the file open for its view.
  Future<PageGround?> getPageGroundAsync(
    String filePath, {
    ui.Rect? region,
    bool keep = true,
  }) async {
    await start();
    if (_sendPort == null) return null;

    final completer = Completer<PageGround?>();
    _queue.add(
      _DecodeJob(
        params: DecodeParams(
          filePath: filePath,
          left: region?.left.round() ?? 0,
          top: region?.top.round() ?? 0,
          right: region?.right.round() ?? 0,
          bottom: region?.bottom.round() ?? 0,
          sampleSize: 1,
        ),
        completer: completer,
        action: 'ground',
        keep: keep,
      ),
    );
    _processNext();

    return completer.future;
  }

  void _processNext() {
    while (_activeJobs < _maxConcurrent && _queue.isNotEmpty) {
      final job = _queue.removeAt(
        highestPriorityIndex([for (final j in _queue) j.priority]),
      );
      _activeJobs++;

      final responsePort = ReceivePort();
      responsePort.listen((response) {
        responsePort.close();
        _activeJobs--;
        job.answer(response);
        _processNext();
      });

      _sendPort!.send({
        'action': job.action,
        'params': job.params,
        'keep': job.keep,
        'responsePort': responsePort.sendPort,
      });
    }
  }

  /// Frees the images the decoder holds open, leaving it ready for the next.
  void clearCache() {
    try {
      _sendPort?.send('clear');
    } catch (_) {}
  }

  Future<void> stop() async {
    _startFuture = null;
    if (!_isRunning && _cIsolate == null && _receivePort == null) {
      return;
    }

    try {
      _sendPort?.send('dispose');
    } catch (_) {}
    _cIsolate?.kill(priority: Isolate.immediate);
    _receivePort?.close();
    _sendPort = null;
    _cIsolate = null;
    _receivePort = null;
    _isRunning = false;
    _activeJobs = 0;

    for (final job in _queue) {
      job.cancel();
    }
    _queue.clear();
  }
}

class _DecodeJob {
  final DecodeParams params;
  final Completer<dynamic> completer;
  final Object? cancelToken;
  final String? action;
  final bool keep;

  _DecodeJob({
    required this.params,
    required this.completer,
    this.cancelToken,
    this.action,
    this.keep = true,
  });

  /// Answers a job that will not run.
  void cancel() {
    if (completer.isCompleted) return;
    completer.complete(
      action != null ? null : DecodeResult(error: 'Cancelled'),
    );
  }

  /// Answers with what the isolate sent back.
  void answer(Object? response) {
    if (completer.isCompleted) return;
    final reply = response is Map<String, dynamic> ? response : null;
    if (reply != null && reply['success'] == true) {
      completer.complete(switch (action) {
        'getDimensions' => [reply['width'] as int, reply['height'] as int],
        'ground' => reply['ground'] as PageGround,
        _ => DecodeResult(
          pointerAddress: reply['pointerAddress'] as int?,
          width: reply['width'] as int,
          height: reply['height'] as int,
        ),
      });
      return;
    }
    if (kDebugMode) {
      if (reply != null) print('Image job failed: ${reply['error']}');
    }
    final error = reply == null
        ? 'The image decoder gave no answer'
        : reply['error'];
    switch (action) {
      case 'getDimensions':
        completer.completeError(
          StateError(
            reply == null ? '$error' : 'Could not read the image: $error',
          ),
        );
      case 'ground':
        completer.complete(null);
      default:
        completer.complete(DecodeResult(error: error));
    }
  }

  // Size probes open the file the tiles reuse, then grounds, then coarse tiles.
  int get priority => switch (action) {
    'getDimensions' => 1000,
    'ground' => 999,
    _ => params.sampleSize,
  };
}

/// The index of the first of the highest [priorities], so jobs of equal
/// priority run in the order they were queued.
@visibleForTesting
int highestPriorityIndex(List<int> priorities) {
  var best = 0;
  for (var i = 1; i < priorities.length; i++) {
    if (priorities[i] > priorities[best]) best = i;
  }
  return best;
}

/// Frees RGBA pixels from a decode whose image is no longer wanted.
void freeNativePixels(int pointerAddress) =>
    calloc.free(Pointer<Uint8>.fromAddress(pointerAddress));

/// [pointerAddress]'s RGBA pixels as an image. The native buffer is freed
/// once Flutter has copied it, whether or not the image is made.
Future<ui.Image> imageFromNativePixels(
  int pointerAddress,
  int width,
  int height,
) async {
  final pointer = Pointer<Uint8>.fromAddress(pointerAddress);
  final ui.ImmutableBuffer buffer;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(
      pointer.asTypedList(width * height * 4),
    );
  } finally {
    calloc.free(pointer);
  }
  try {
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    try {
      final codec = await descriptor.instantiateCodec();
      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}

final ffiImageDecoder = FfiImageDecoder();
