import 'dart:async';
import 'dart:io';

import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:path/path.dart' as path;

class AppLogger {
  static File? _logFile;
  static IOSink? _sink;
  static bool _initialized = false;
  static bool _busy = false;
  static int _written = 0;

  // The log is kept in two files, so the one a session was recorded in
  // survives the next launch and a long session cannot grow it without limit.
  static const _maxBytes = 1024 * 1024;

  // Startup errors are raised before the settings are read, so they are held
  // here until init decides whether to write them. Bounded so a disabled
  // logger cannot grow without limit.
  static const _maxPending = 200;
  static final List<String> _pending = [];

  /// Initialize the logger
  static Future<void> init() async {
    if (_initialized || _busy) return;
    _busy = true;
    try {
      final enabled =
          (await settingsRepository.currentAsync)?.enableLogs ?? false;
      if (!enabled) {
        _pending.clear();
        return;
      }
      final storage = StorageProvider();
      final directory = await storage.getDefaultDirectory();
      _logFile = File(path.join(directory!.path, 'logs.txt'));

      if (await _logFile!.exists() && await _logFile!.length() > _maxBytes) {
        await _logFile!.rename(_oldPath);
      }

      if (!await _logFile!.exists()) {
        await _logFile!.create(recursive: true);
      }

      _written = await _logFile!.length();
      _sink = _logFile!.openWrite(mode: FileMode.append);
      _initialized = true;

      for (final line in _pending) {
        _sink!.writeln(line);
      }
      _pending.clear();

      log('\n\nLogger initialized\n\n');
    } finally {
      _busy = false;
    }
  }

  static void log(String message, {LogLevel logLevel = LogLevel.info}) {
    final now = DateTime.now();
    final timestamp =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year.toString().padLeft(4, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    final logMessage = '[$timestamp][${logLevel.toString()}] $message';
    if (!_initialized || _sink == null) {
      if (_pending.length >= _maxPending) _pending.removeAt(0);
      _pending.add(logMessage);
      return;
    }
    _sink!.writeln(logMessage);
    _written += logMessage.length + 1;
    if (_written > _maxBytes) _rotate();
  }

  static String get _oldPath =>
      path.join(_logFile!.parent.path, 'logs.old.txt');

  // Lines logged while the files change hands wait with the startup ones.
  static void _rotate() {
    final old = _sink!;
    final file = _logFile!;
    final oldPath = _oldPath;
    _sink = null;
    unawaited(() async {
      try {
        await old.flush();
        await old.close();
        await file.rename(oldPath);
      } catch (_) {
        // A file that cannot move is appended to again rather than lost.
      }
      if (!_initialized) return;
      _written = 0;
      _sink = file.openWrite(mode: FileMode.append);
      for (final line in _pending) {
        _sink!.writeln(line);
      }
      _pending.clear();
    }());
  }

  static Future<void> dispose() async {
    if (!_initialized || _busy) return;
    _busy = true;
    try {
      await _sink?.flush();
      await _sink?.close();
      _sink = null;
      _logFile = null;
      _initialized = false;
    } finally {
      _busy = false;
    }
  }
}

enum LogLevel {
  debug,
  info,
  warning,
  error;

  @override
  String toString() {
    switch (this) {
      case LogLevel.debug:
        return 'DEBUG';
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARNING';
      case LogLevel.error:
        return 'ERROR';
    }
  }
}
