import 'dart:async';

import 'package:collection/collection.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/utils/connectivity.dart';

/// Whether the device is on Wi-Fi: a scan only downloads iCloud Drive files
/// on Wi-Fi.
Future<bool> _onWifi() async {
  try {
    final links = await Connectivity().checkConnectivity();
    return isUnmetered(links);
  } catch (_) {
    return false;
  }
}

/// The files a scan found iCloud Drive keeps off the device, downloaded once
/// it is over.
class ScanDownloads {
  final _wanted = <String>{};

  final _downloading = <String>{};

  Timer? _rescan;

  void forget() => _wanted.clear();

  /// Whether [path] is on the device to read. One iCloud Drive keeps off it is
  /// downloaded after the scan, so a slow download holds up no other book.
  bool onDevice(String path) {
    if (!LocalDirectoryAccess.notDownloaded.contains(path)) return true;
    _wanted.add(path);
    return false;
  }

  /// On Wi-Fi, a few at a time, first volumes first; [rescan] reads each that
  /// arrives. One slow for a minute waits for a later scan.
  Future<void> fetch(void Function() rescan) async {
    final queue = _wanted.difference(_downloading).toList()
      ..sort(compareNatural);
    _wanted.clear();
    if (queue.isEmpty || !await _onWifi()) return;
    _downloading.addAll(queue);
    Future<void> next() async {
      while (queue.isNotEmpty) {
        final path = queue.removeAt(0);
        try {
          if (await LocalDirectoryAccess.ensureDownloaded(path)) {
            _scanSoon(rescan);
          }
        } finally {
          _downloading.remove(path);
        }
      }
    }

    await Future.wait([for (var i = 0; i < 3; i++) next()]);
  }

  /// A scan for the files downloads brought in, at most one every few seconds,
  /// so a run of downloads is read by a few scans rather than one each.
  void _scanSoon(void Function() rescan) {
    _rescan ??= Timer(const Duration(seconds: 3), () {
      _rescan = null;
      rescan();
    });
  }
}
