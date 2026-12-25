import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:ffi/ffi.dart';

import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/ffi_image_decoder.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/native_decoder.dart';
import 'package:mangayomi/services/reader/page_ground.dart';

/// A picture the native decoder holds open.
typedef _Open = ({
  Pointer<Opaque> context,
  int width,
  int height,
  String stamp,
});

// A context keeps the decoded page, width x height x 4 bytes: hence the bounds.
class _OpenPictures {
  static const _maxPictures = 5;
  static const _maxBytes = 128 * 1024 * 1024;

  final _open = <String, _Open>{};

  void close(String key) {
    final picture = _open.remove(key);
    if (picture != null) nativeFreeDecoder(picture.context);
  }

  void clear() {
    for (final key in _open.keys.toList()) {
      close(key);
    }
  }

  /// The picture of [params], opened if need be; null when it cannot be.
  _Open? of(String key, DecodeParams params) {
    // A file rewritten at the same path (a retry) must not reuse old pixels.
    final stat = FileStat.statSync(params.filePath);
    final stamp = "${stat.size}_${stat.modified.microsecondsSinceEpoch}";
    final held = _open.remove(key);
    if (held != null && held.stamp == stamp) return _open[key] = held;
    if (held != null) nativeFreeDecoder(held.context);
    if (_open.length >= _maxPictures) close(_open.keys.first);

    final Pointer<Utf8> pathPtr = params.filePath.toNativeUtf8();
    final Pointer<Int32> wPtr = calloc<Int32>();
    final Pointer<Int32> hPtr = calloc<Int32>();
    try {
      final context = nativeInitDecoder(
        pathPtr,
        params.cropBorders,
        wPtr,
        hPtr,
      );
      if (context.address == 0) return null;
      final picture = (
        context: context,
        width: wPtr.value,
        height: hPtr.value,
        stamp: stamp,
      );
      _open[key] = picture;
      _closeOverBudget(keep: key);
      return picture;
    } finally {
      calloc.free(pathPtr);
      calloc.free(wPtr);
      calloc.free(hPtr);
    }
  }

  void _closeOverBudget({required String keep}) {
    var bytes = 0;
    for (final picture in _open.values) {
      bytes += picture.width * picture.height * 4;
    }
    for (final key in _open.keys.toList()) {
      if (bytes <= _maxBytes || key == keep) break;
      final picture = _open[key]!;
      bytes -= picture.width * picture.height * 4;
      close(key);
    }
  }
}

/// The decoder's isolate, so reading and decoding never block the app. It takes
/// one job at a time, each answered on its own port.
Future<void> decoderWorker(SendPort mainSendPort) async {
  final receivePort = ReceivePort();
  mainSendPort.send(receivePort.sendPort);
  final pictures = _OpenPictures();

  Future<void> serve(
    Map<String, dynamic> message,
    SendPort responsePort,
  ) async {
    final action = message['action'] as String?;
    final params = message['params'] as DecodeParams;
    final key = "${params.filePath}_${params.cropBorders}";

    final _Open? picture;
    try {
      picture = pictures.of(key, params);
    } catch (e) {
      responsePort.send({
        'success': false,
        'error': "Error initializing FFI decoder: $e",
      });
      return;
    }
    if (picture == null) {
      responsePort.send({
        'success': false,
        'error': "Failed to initialize decoder for file: ${params.filePath}",
      });
      return;
    }
    final (context: ctx, width: imgWidth, height: imgHeight, stamp: _) =
        picture;

    if (action == 'getDimensions') {
      responsePort.send({
        'success': true,
        'width': imgWidth,
        'height': imgHeight,
      });
      return;
    }

    if (action == 'ground') {
      // The whole page unless a part of it is named.
      final whole = params.right == 0;
      final left = whole ? 0 : params.left.clamp(0, imgWidth);
      final top = whole ? 0 : params.top.clamp(0, imgHeight);
      final right = whole ? imgWidth : params.right.clamp(left, imgWidth);
      final bottom = whole ? imgHeight : params.bottom.clamp(top, imgHeight);
      // About 200 pixels across: enough to tell the edges by.
      final sample = max(1, (right - left) ~/ 200);
      final width = (right - left) ~/ sample;
      final height = (bottom - top) ~/ sample;
      if (width > 0 && height > 0) {
        final pixels = calloc<Uint8>(width * height * 4);
        try {
          if (nativeDecodeRegion(
            ctx,
            left,
            top,
            right,
            bottom,
            sample,
            pixels,
          )) {
            responsePort.send({
              'success': true,
              'ground': choosePageGround(
                pixels.asTypedList(width * height * 4),
                width,
                height,
              ),
            });
            return;
          }
        } finally {
          calloc.free(pixels);
          // Opened otherwise than the view will: of no use to keep.
          if (message['keep'] == false) pictures.close(key);
        }
      }
      responsePort.send({'success': false, 'error': 'No ground for $key'});
      return;
    }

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
      final bool success = nativeDecodeRegion(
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
      pictures.clear();
    } else if (message == 'dispose') {
      pictures.clear();
      receivePort.close();
    }
  });
}
