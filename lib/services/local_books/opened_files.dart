import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// A file opened in Tabiyomi from Files or another app: [path] is its copy
/// in the app's temporary folder, or [error] says why it couldn't be read.
/// A video stays where it is: [path] is then the file's own, or a `content:`
/// address on Android, and [size] its bytes.
typedef OpenedFile = ({String name, String? path, String? error, int? size});

/// On iOS books, volumes, audio and backups (OpenedFiles.swift), on Android
/// audio, text, videos and backups (OpenedFiles.kt), on macOS videos and backups
/// (MainFlutterWindow.swift).
abstract final class OpenedFiles {
  static const _channel = MethodChannel('com.kodjodevf.mangayomi.opened_files');

  static List<OpenedFile> _files(List<Map>? taken) => [
    for (final file in taken ?? const <Map>[])
      (
        name: file['name'] as String? ?? '',
        path: file['path'] as String?,
        error: file['error'] as String?,
        size: int.tryParse(file['size'] as String? ?? ''),
      ),
  ];

  /// A phone's own picker, of files with one of [extensions]: those with one of
  /// [inPlace] are not copied into the app. Android's offers videos only. Empty
  /// when nothing was picked.
  static Future<List<OpenedFile>> pick(
    List<String> extensions, {
    required List<String> inPlace,
  }) async => _files(
    await _channel.invokeListMethod<Map>('pick', {
      'extensions': extensions,
      'inPlace': inPlace,
    }),
  );

  /// Calls [onFiles] with the files opened before the app was ready, then
  /// with each one opened later.
  static void listen(void Function(List<OpenedFile> files) onFiles) {
    if (!Platform.isIOS && !Platform.isAndroid && !Platform.isMacOS) return;
    Future<void> take() async {
      try {
        final files = _files(await _channel.invokeListMethod<Map>('take'));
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
