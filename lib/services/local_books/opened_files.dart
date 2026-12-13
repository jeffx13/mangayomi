import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// A file opened in Mangayomi from Files or another app: [path] is its copy
/// in the app's temporary folder, or [error] says why it couldn't be read.
typedef OpenedFile = ({String name, String? path, String? error});

/// Files opened in Mangayomi from Files or another app on iOS (EPUB books,
/// CBZ volumes), for the books folder (ios/Runner/AppDelegate.swift,
/// OpenedFiles).
abstract final class OpenedFiles {
  static const _channel = MethodChannel('com.kodjodevf.mangayomi.opened_files');

  /// Calls [onFiles] with the files opened before the app was ready, then
  /// with each one opened later.
  static void listen(void Function(List<OpenedFile> files) onFiles) {
    if (!Platform.isIOS) return;
    Future<void> take() async {
      try {
        final taken =
            await _channel.invokeListMethod<Map>('take') ?? const <Map>[];
        final files = [
          for (final file in taken)
            (
              name: file['name'] as String? ?? '',
              path: file['path'] as String?,
              error: file['error'] as String?,
            ),
        ];
        if (files.isNotEmpty) onFiles(files);
      } catch (e, stack) {
        recordError(e, stack: stack, source: 'open in');
      }
    }

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'opened') await take();
    });
    take();
  }
}
