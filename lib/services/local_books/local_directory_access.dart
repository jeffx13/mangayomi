import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:shiori/shiori.dart';
import 'package:url_launcher/url_launcher.dart';

class LocalDirectoryAccess {
  static const _channel = MethodChannel(
    'com.kodjodevf.mangayomi.local_directory_access',
  );

  /// Picks a folder with iOS's folder picker; null when closed. Explains why
  /// when the folder can't be used, or when this install can't pick folders
  /// at all.
  static Future<String?> pickDirectory(BuildContext context) async {
    if (!Platform.isIOS) return null;
    try {
      return await _channel.invokeMethod<String>('pickDirectory');
    } on PlatformException catch (e, stack) {
      if (e.code == 'signed_as_other_app' && context.mounted) {
        final ids = (e.details as Map?) ?? const {};
        await _explainSigning(context, '${ids['signed']}', '${ids['bundle']}');
        return null;
      }
      toastError(
        e,
        stack: stack,
        source: 'folder picker',
        message: e.message ?? e.code,
      );
      return null;
    }
  }

  /// Explains that an app signed with another App ID
  /// (ios/Runner/AppDelegate.swift, Signing) can't open folders, and offers
  /// its own folder in Files, which it can read.
  static Future<void> _explainSigning(
    BuildContext context,
    String signed,
    String bundle,
  ) async {
    final l10n = context.l10n;
    final show = await showShioriConfirm(
      context,
      title: l10n.folders_unavailable,
      message: l10n.folders_unavailable_why(signed, bundle),
      confirmLabel: l10n.show_in_files,
      cancelLabel: l10n.ok,
    );
    final own = show ? await getLocalLibrary() : null;
    if (own == null) return;
    await own.create(recursive: true);
    await launchUrl(Uri.parse('shareddocuments://${own.path}'));
  }

  /// Files [listDirectory] found that iCloud Drive keeps off the device,
  /// until [ensureDownloaded] downloads them.
  // One set for the whole app, shared by the scanner and the readers.
  static final notDownloaded = <String>{};

  /// Folders neither the native listing nor dart:io could read in the scan
  /// in progress: a lost grant, not an empty folder.
  static final unreachable = <String>{};

  static Future<List<LocalDirectoryEntry>?> listDirectory(String path) async {
    if (!Platform.isIOS) return null;
    final result = await _channel.invokeMethod<List<dynamic>>('listDirectory', {
      'path': path,
    });
    if (result == null) return null;
    // A file iCloud Drive is downloading can be listed twice, as itself and
    // as its placeholder: the file itself is the one.
    final byPath = <String, Map>{};
    for (final entry in result.whereType<Map>()) {
      final file = entry['path'] as String? ?? '';
      final seen = byPath[file];
      if (file.isNotEmpty && (seen == null || seen['downloaded'] == 'no')) {
        byPath[file] = entry;
      }
    }
    refreshNotDownloaded(notDownloaded, path, [
      for (final MapEntry(key: file, value: entry) in byPath.entries)
        if (entry['downloaded'] == 'no') file,
    ]);
    return [
      for (final MapEntry(key: file, value: entry) in byPath.entries)
        LocalDirectoryEntry(
          path: file,
          type: entry['type'] as String? ?? 'other',
        ),
    ];
  }

  /// Where iOS's saved access now places the folder at [path] (a folder
  /// renamed or moved in Files is followed), or null when none covers it.
  static Future<String?> resolvedPath(String path) async {
    if (!Platform.isIOS) return null;
    try {
      return await _channel.invokeMethod<String>('resolvedPath', {
        'path': path,
      });
    } catch (_) {
      return null;
    }
  }

  /// Gives up access to the folder at [path]: its scope and saved bookmark.
  static Future<void> release(String path) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>('releaseDirectory', {'path': path});
    } catch (_) {}
  }

  /// Downloads [path] if iCloud Drive keeps it off the device, and waits for
  /// it a minute: [DownloadResult.timedOut] when iCloud is still fetching it
  /// (it goes on, and the next scan finds the file), [DownloadResult.failed]
  /// when it can't be read.
  static Future<DownloadResult> download(String path) async {
    if (!Platform.isIOS) return DownloadResult.ready;
    try {
      final ok =
          await _channel
              .invokeMethod<bool>('ensureDownloaded', {'path': path})
              .timeout(const Duration(minutes: 1)) ??
          false;
      if (!ok) return DownloadResult.failed;
      notDownloaded.remove(path);
      return DownloadResult.ready;
    } on TimeoutException {
      // The wait itself would go on blocking a thread.
      await cancelDownload(path);
      return DownloadResult.timedOut;
    } catch (_) {
      return DownloadResult.failed;
    }
  }

  static Future<bool> ensureDownloaded(String path) async =>
      await download(path) == DownloadResult.ready;

  /// Stops waiting for the download of [path]; iCloud keeps fetching it.
  static Future<void> cancelDownload(String path) async {
    if (!Platform.isIOS) return;
    try {
      await _channel.invokeMethod<void>('cancelDownload', {'path': path});
    } catch (_) {}
  }

  /// The size in bytes of the file at [path], even one iCloud Drive keeps off
  /// the device; null when iOS doesn't say.
  static Future<int?> fileSize(String path) async {
    if (!Platform.isIOS) return null;
    try {
      return await _channel.invokeMethod<int>('fileSize', {'path': path});
    } catch (_) {
      return null;
    }
  }
}

class LocalDirectoryEntry {
  final String path;
  final String type;

  const LocalDirectoryEntry({required this.path, required this.type});

  bool get isDirectory => type == 'directory';
  bool get isFile => type == 'file';
}
