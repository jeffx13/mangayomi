import 'dart:io';

import 'package:flutter/services.dart';

/// Files opened in Mangayomi from Files or another app on iOS (EPUB books,
/// CBZ volumes), as copies in the app's temporary folder, for the books
/// folder (ios/Runner/AppDelegate.swift, OpenedFiles).
abstract final class OpenedFiles {
  static const _channel = MethodChannel('com.kodjodevf.mangayomi.opened_files');

  /// Calls [onFiles] with the files opened before the app was ready, then
  /// with each one opened later.
  static void listen(void Function(List<String> paths) onFiles) {
    if (!Platform.isIOS) return;
    Future<void> take() async {
      try {
        final paths =
            await _channel.invokeListMethod<String>('take') ?? const <String>[];
        if (paths.isNotEmpty) onFiles(paths);
      } catch (_) {}
    }

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'opened') await take();
    });
    take();
  }
}
