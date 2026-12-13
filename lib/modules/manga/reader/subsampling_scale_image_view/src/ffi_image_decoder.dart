import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:ffi/ffi.dart';
import 'package:flutter/foundation.dart';

/// Required parameters to decode an image region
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

  Map<String, dynamic> toJson() => {
    "filePath": filePath,
    "left": left,
    "top": top,
    "right": right,
    "bottom": bottom,
    "sampleSize": sampleSize,
    "cropBorders": cropBorders,
  };
  factory DecodeParams.fromJson(Map<String, dynamic> json) {
    return DecodeParams(
      bottom: json['bottom'],
      filePath: json['filePath'],
      left: json['left'],
      top: json['top'],
      right: json['right'],
      sampleSize: json['sampleSize'],
      cropBorders: json['cropBorders'] ?? false,
    );
  }
}

/// Result returned after decoding a region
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

/// FFI interop interface with the native C++ library.
/// Manages loading the dynamic library and asynchronous execution
/// of decoding tasks in background Isolates.
class FfiImageDecoder {
  static DynamicLibrary? _dylib;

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
      if (job.cancelToken == token) {
        if (!job.completer.isCompleted) {
          if (job.action == 'getDimensions') {
            job.completer.complete(null);
          } else {
            job.completer.complete(DecodeResult(error: 'Cancelled'));
          }
        }
        return true;
      }
      return false;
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

    _cIsolate = await Isolate.spawn(
      _cIsolateEntryPoint,
      _receivePort!.sendPort,
    );

    final completer = Completer<SendPort>();
    _receivePort!.listen((message) {
      if (message is SendPort) {
        completer.complete(message);
      }
    });

    _sendPort = await completer.future;
    _isRunning = true;
  }

  static DynamicLibrary get dylib {
    if (_dylib == null) {
      if (Platform.isAndroid) {
        _dylib = DynamicLibrary.open("libsubsampling_scale_image_view.so");
      } else if (Platform.isIOS || Platform.isMacOS) {
        try {
          _dylib = DynamicLibrary.open(
            "subsampling_scale_image_view.framework/subsampling_scale_image_view",
          );
        } catch (_) {
          _dylib = DynamicLibrary.process();
        }
      } else if (Platform.isWindows) {
        final exeDir = File(Platform.resolvedExecutable).parent.path;
        final candidates = [
          "$exeDir\\subsampling_scale_image_view.dll",
          "subsampling_scale_image_view.dll",
          "libsubsampling_scale_image_view.dll",
          "$exeDir\\libsubsampling_scale_image_view.dll",
          "${Directory.current.path}\\build\\native_assets\\windows\\subsampling_scale_image_view.dll",
          "$exeDir\\..\\..\\..\\native_assets\\windows\\subsampling_scale_image_view.dll",
        ];
        for (final path in candidates) {
          try {
            _dylib = DynamicLibrary.open(path);
            if (_dylib != null) break;
          } catch (_) {}
        }
        _dylib ??= DynamicLibrary.process();
      } else if (Platform.isLinux) {
        final exeDir = File(Platform.resolvedExecutable).parent.path;
        final candidates = [
          "$exeDir/lib/libsubsampling_scale_image_view.so",
          "$exeDir/libsubsampling_scale_image_view.so",
          "libsubsampling_scale_image_view.so",
          "${Directory.current.path}/build/native_assets/linux/libsubsampling_scale_image_view.so",
        ];
        for (final path in candidates) {
          try {
            _dylib = DynamicLibrary.open(path);
            if (_dylib != null) break;
          } catch (_) {}
        }
        _dylib ??= DynamicLibrary.process();
      } else {
        _dylib = DynamicLibrary.process();
      }
    }
    return _dylib!;
  }

  static final Pointer<Opaque> Function(
    Pointer<Utf8>,
    bool,
    Pointer<Int32>,
    Pointer<Int32>,
  )
  _initDecoder = dylib
      .lookupFunction<
        Pointer<Opaque> Function(
          Pointer<Utf8>,
          Bool,
          Pointer<Int32>,
          Pointer<Int32>,
        ),
        Pointer<Opaque> Function(
          Pointer<Utf8>,
          bool,
          Pointer<Int32>,
          Pointer<Int32>,
        )
      >('init_decoder');

  static final bool Function(
    Pointer<Opaque>,
    int,
    int,
    int,
    int,
    int,
    Pointer<Uint8>,
  )
  _decodeRegion = dylib
      .lookupFunction<
        Bool Function(
          Pointer<Opaque>,
          Int32,
          Int32,
          Int32,
          Int32,
          Int32,
          Pointer<Uint8>,
        ),
        bool Function(Pointer<Opaque>, int, int, int, int, int, Pointer<Uint8>)
      >('decode_region');

  static final void Function(Pointer<Opaque>) _freeDecoder = dylib
      .lookupFunction<
        Void Function(Pointer<Opaque>),
        void Function(Pointer<Opaque>)
      >('free_decoder');

  /// Decodes a specific region of the image asynchronously in a background Isolate.
  /// This prevents blocking the main UI thread during disk reads and decoding.
  static Future<void> _cIsolateEntryPoint(SendPort mainSendPort) async {
    final receivePort = ReceivePort();
    mainSendPort.send(receivePort.sendPort);

    // LRU cache: keys are kept in access order and eviction drops the first.
    final Map<String, Pointer<Opaque>> cachedContexts = {};
    final Map<String, List<int>> cachedDimensions = {};
    final Map<String, String> cachedStamps = {};
    // Insertion-ordered set of the keys, oldest first.
    final Map<String, bool> lruOrder = {};
    const int maxCacheSize = 5;
    // Native contexts keep the decoded page (about width x height x 4 bytes),
    // so the cache is also bounded by that estimate.
    const int maxCacheBytes = 128 * 1024 * 1024;

    void evict(String key) {
      lruOrder.remove(key);
      cachedDimensions.remove(key);
      cachedStamps.remove(key);
      final ctx = cachedContexts.remove(key);
      if (ctx != null && ctx.address != 0) _freeDecoder(ctx);
    }

    Future<void> serve(
      Map<String, dynamic> message,
      SendPort responsePort,
    ) async {
      final action = message['action'] as String?;
      final params = DecodeParams.fromJson(message['params']);

      final key = "${params.filePath}_${params.cropBorders}";
      // A file rewritten at the same path (a retry) must not reuse old pixels.
      final stat = FileStat.statSync(params.filePath);
      final stamp = "${stat.size}_${stat.modified.microsecondsSinceEpoch}";
      if (cachedStamps[key] != stamp) {
        evict(key);
        cachedStamps[key] = stamp;
      }
      Pointer<Opaque> ctx = cachedContexts[key] ?? Pointer.fromAddress(0);
      int imgWidth = 0;
      int imgHeight = 0;

      if (ctx.address == 0) {
        // LRU Eviction: O(1) — remove first (oldest) entry from ordered map
        if (cachedContexts.length >= maxCacheSize) {
          evict(lruOrder.keys.first);
        }

        final Pointer<Utf8> pathPtr = params.filePath.toNativeUtf8();
        final Pointer<Int32> wPtr = calloc<Int32>();
        final Pointer<Int32> hPtr = calloc<Int32>();
        try {
          final Pointer<Opaque> newCtx = _initDecoder(
            pathPtr,
            params.cropBorders,
            wPtr,
            hPtr,
          );
          if (newCtx.address == 0) {
            responsePort.send({
              'success': false,
              'error':
                  "Failed to initialize decoder for file: ${params.filePath}",
            });
            return;
          }
          ctx = newCtx;
          cachedContexts[key] = ctx;
          lruOrder[key] = true; // O(1) insertion at end
          imgWidth = wPtr.value;
          imgHeight = hPtr.value;
          cachedDimensions[key] = [imgWidth, imgHeight];
          var cachedBytes = 0;
          for (final d in cachedDimensions.values) {
            cachedBytes += d[0] * d[1] * 4;
          }
          for (final oldKey in lruOrder.keys.toList()) {
            if (cachedBytes <= maxCacheBytes || oldKey == key) break;
            final d = cachedDimensions[oldKey]!;
            cachedBytes -= d[0] * d[1] * 4;
            evict(oldKey);
          }
        } catch (e) {
          responsePort.send({
            'success': false,
            'error': "Error initializing FFI decoder: $e",
          });
          return;
        } finally {
          calloc.free(pathPtr);
          calloc.free(wPtr);
          calloc.free(hPtr);
        }
      } else {
        // Update LRU order: O(1) — remove and re-insert at end
        lruOrder.remove(key);
        lruOrder[key] = true;
        final dims = cachedDimensions[key]!;
        imgWidth = dims[0];
        imgHeight = dims[1];
      }

      if (action == 'getDimensions') {
        responsePort.send({
          'success': true,
          'width': imgWidth,
          'height': imgHeight,
        });
        return;
      }

      // Calculates required size for destination pixel buffer (RGBA)
      final int rectWidth = params.right - params.left;
      final int rectHeight = params.bottom - params.top;
      final int destWidth = rectWidth ~/ params.sampleSize;
      final int destHeight = rectHeight ~/ params.sampleSize;
      if (destWidth <= 0 || destHeight <= 0) {
        responsePort.send({
          'success': false,
          'error': 'Empty region ${params.filePath}',
        });
        return;
      }
      final int bufferSize = destWidth * destHeight * 4;

      final Pointer<Uint8> rgbaBuffer = calloc<Uint8>(bufferSize);

      try {
        final bool success = _decodeRegion(
          ctx,
          params.left,
          params.top,
          params.right,
          params.bottom,
          params.sampleSize,
          rgbaBuffer,
        );

        if (!success) {
          calloc.free(rgbaBuffer);
          responsePort.send({'error': "Region decoding failed."});
          return;
        }

        responsePort.send({
          'success': true,
          'pointerAddress': rgbaBuffer.address,
          'width': imgWidth,
          'height': imgHeight,
        });
      } catch (e) {
        calloc.free(rgbaBuffer);
        responsePort.send({'success': false, 'error': "FFI error: $e"});
      }
    }

    receivePort.listen((message) async {
      if (message is Map<String, dynamic>) {
        final responsePort = message['responsePort'] as SendPort;
        // An error left uncaught would end this isolate and leave every job
        // unanswered, so each job gets a reply whatever fails.
        try {
          await serve(message, responsePort);
        } catch (e) {
          responsePort.send({'success': false, 'error': 'FFI error: $e'});
        }
      } else if (message == 'clear') {
        for (final key in lruOrder.keys.toList()) {
          evict(key);
        }
      } else if (message == 'dispose') {
        for (final ctx in cachedContexts.values) {
          if (ctx.address != 0) {
            _freeDecoder(ctx);
          }
        }
        cachedContexts.clear();
        lruOrder.clear();
        cachedDimensions.clear();
        receivePort.close();
      }
    });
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

        if (!job.completer.isCompleted) {
          if (response is Map<String, dynamic>) {
            if (response['success'] == true) {
              if (job.action == 'getDimensions') {
                job.completer.complete([
                  response['width'] as int,
                  response['height'] as int,
                ]);
              } else {
                final pointerAddress = response['pointerAddress'] as int?;
                job.completer.complete(
                  DecodeResult(
                    pointerAddress: pointerAddress,
                    width: response['width'] as int,
                    height: response['height'] as int,
                  ),
                );
              }
            } else {
              if (kDebugMode) {
                print('Image job failed: ${response['error']}');
              }
              if (job.action == 'getDimensions') {
                job.completer.completeError(
                  StateError('Could not read the image: ${response['error']}'),
                );
              } else {
                job.completer.complete(DecodeResult(error: response['error']));
              }
            }
          } else if (job.action == 'getDimensions') {
            job.completer.completeError(
              StateError('The image decoder gave no answer'),
            );
          } else {
            job.completer.complete(
              DecodeResult(error: 'The image decoder gave no answer'),
            );
          }
        }

        _processNext();
      });

      _sendPort!.send({
        'action': job.action,
        'params': job.params.toJson(),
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
      if (!job.completer.isCompleted) {
        if (job.action == 'getDimensions') {
          job.completer.complete(null);
        } else {
          job.completer.complete(DecodeResult(error: 'Cancelled'));
        }
      }
    }
    _queue.clear();
  }
}

class _DecodeJob {
  final DecodeParams params;
  final Completer<dynamic> completer;
  final Object? cancelToken;
  final String? action;

  _DecodeJob({
    required this.params,
    required this.completer,
    this.cancelToken,
    this.action,
  });

  /// Size probes first: they open the file the tile decodes then reuse. Then
  /// the coarser the sample, the sooner.
  int get priority => action == 'getDimensions' ? 1000 : params.sampleSize;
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
