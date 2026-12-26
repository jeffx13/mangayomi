import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mangayomi/modules/book_reader/book_curl.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// A call does nothing before the web view is there.
class BookPage {
  InAppWebViewController? web;

  List<Map<String, dynamic>>? held;

  ui.Image? _grabbed;

  Future<void> call(String name, [List<Object?> args = const []]) async {
    final page = web;
    if (page == null) return;
    final list = args.map(jsonEncode).join(',');
    try {
      await page.evaluateJavascript(source: 'globalThis.reader?.$name($list)');
    } catch (e) {
      AppLogger.log('book reader: $name: $e', logLevel: LogLevel.warning);
    }
  }

  Future<dynamic> ask(String name, [List<Object?> args = const []]) async {
    try {
      final result = await web?.callAsyncJavaScript(
        functionBody: 'return await globalThis.reader[name](...args)',
        arguments: {'name': name, 'args': args},
      );
      return result?.value;
    } catch (e) {
      AppLogger.log('book reader: $name: $e', logLevel: LogLevel.warning);
      return null;
    }
  }

  /// At most twice the page's resolution, which is plenty for a page in motion.
  Future<ui.Image?> capture(BuildContext context) async {
    final page = web;
    if (page == null || !context.mounted) return null;
    final width = MediaQuery.sizeOf(context).width;
    final scale = MediaQuery.devicePixelRatioOf(context);
    try {
      final bytes = await page.takeScreenshot(
        screenshotConfiguration: ScreenshotConfiguration(
          compressFormat: CompressFormat.JPEG,
          quality: 90,
          snapshotWidth: width * (scale > 2 ? 2 / scale : 1),
        ),
      );
      if (bytes == null) return null;
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        return (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    } catch (e) {
      AppLogger.log('book reader: capture: $e', logLevel: LogLevel.warning);
      return null;
    }
  }

  Future<bool> grab(BuildContext context) async {
    final image = await capture(context);
    if (!context.mounted) {
      image?.dispose();
      return false;
    }
    _grabbed?.dispose();
    _grabbed = image;
    return image != null;
  }

  /// What a [provisional] turn reports is held until [settle].
  Future<CurlTurn> turnNow(bool forward, {required bool provisional}) async {
    if (provisional) held ??= [];
    try {
      final result = await web?.callAsyncJavaScript(
        functionBody:
            'return await globalThis.reader.turnNow(forward, provisional)',
        arguments: {'forward': forward, 'provisional': provisional},
      );
      return switch (result?.value) {
        true => CurlTurn.turned,
        'later' => CurlTurn.later,
        _ => CurlTurn.none,
      };
    } catch (e) {
      AppLogger.log('book reader: turn: $e', logLevel: LogLevel.warning);
      return CurlTurn.none;
    }
  }

  List<Map<String, dynamic>> settle(bool keep) {
    final reports = held;
    held = null;
    return keep ? reports ?? const [] : const [];
  }

  Future<CurlLook> peek(int step) async {
    Object? seen;
    try {
      final result = await web?.callAsyncJavaScript(
        functionBody: 'return await globalThis.reader.peek(step)',
        arguments: {'step': step},
      );
      seen = result?.value;
    } catch (e) {
      AppLogger.log('book reader: peek: $e', logLevel: LogLevel.warning);
    }
    final image = _grabbed;
    _grabbed = null;
    if (seen == 'ok') return (image: image, none: false);
    image?.dispose();
    return (image: null, none: seen == 'none');
  }

  void dispose() => _grabbed?.dispose();
}
