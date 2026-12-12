import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_folders.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:shiori/shiori.dart';
import 'package:url_launcher/url_launcher.dart';

class LocalDirectoryAccess {
  static const _channel = MethodChannel(
    'com.kodjodevf.mangayomi.local_directory_access',
  );

  /// The folder chosen in iOS's folder picker; null when it was closed.
  /// One that cannot be used says why, and so does an install that cannot
  /// pick folders at all.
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

  /// Signed under another app's ID (ios/Runner/AppDelegate.swift, Signing),
  /// the app is refused every folder: says so, and offers its own folder in
  /// Files, which it reads by itself.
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
  /// until [ensureDownloaded] brings them.
  // ponytail: one set for the whole app, as the scanner and readers share it
  static final notDownloaded = <String>{};

  static Future<List<LocalDirectoryEntry>?> listDirectory(String path) async {
    if (!Platform.isIOS) return null;
    final result = await _channel.invokeMethod<List<dynamic>>('listDirectory', {
      'path': path,
    });
    if (result == null) return null;
    final entries = [
      for (final entry in result.whereType<Map>())
        LocalDirectoryEntry(
          path: entry['path'] as String? ?? '',
          type: entry['type'] as String? ?? 'other',
        ),
    ].where((entry) => entry.path.isNotEmpty).toList();
    for (final entry in result.whereType<Map>()) {
      final path = entry['path'] as String? ?? '';
      if (entry['downloaded'] == 'no') {
        notDownloaded.add(path);
      } else {
        notDownloaded.remove(path);
      }
    }
    return entries;
  }

  /// Brings [path] onto the device if iCloud Drive keeps it off, and waits
  /// for it; false when it cannot be read.
  static Future<bool> ensureDownloaded(String path) async {
    if (!Platform.isIOS) return true;
    try {
      final ok =
          await _channel.invokeMethod<bool>('ensureDownloaded', {
            'path': path,
          }) ??
          false;
      if (ok) notDownloaded.remove(path);
      return ok;
    } catch (_) {
      return false;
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
