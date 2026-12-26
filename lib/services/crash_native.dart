import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:path/path.dart' as p;

/// Crashes Dart can't see, such as a SIGSEGV: the Rust library's handler writes
/// a line, and the next launch reports it.
class NativeCrashHandler {
  NativeCrashHandler._();

  static const _fileName = 'native_crash.txt';
  static File? _file;

  /// Does nothing without the symbol: no Rust library, or Windows, which has no
  /// sigaction.
  static Future<void> init(Directory? directory) async {
    if (directory == null) return;
    _file = File(p.join(directory.path, _fileName));

    await _reportPreviousCrash();

    final install = _installFn();
    if (install == null) return;
    final path = _file!.path.toNativeUtf8();
    try {
      if (install(path.cast()) == 0) return;
    } finally {
      malloc.free(path);
    }
    // So that a crash during startup still names a screen.
    setContext('startup');
  }

  /// Tells the handler where the reader is, so a crash says so.
  static void setContext(String context) {
    final set = _contextFn();
    if (set == null) return;
    final native = context.toNativeUtf8();
    try {
      set(native.cast());
    } finally {
      malloc.free(native);
    }
  }

  /// Cleared, or every launch would report it again.
  static Future<void> _reportPreviousCrash() async {
    final file = _file;
    if (file == null) return;
    try {
      if (!await file.exists()) return;
      final contents = (await file.readAsString()).trim();
      await file.delete();
      if (contents.isEmpty) return;

      final lines = contents.split('\n');
      final signal = lines.first.trim();
      final screen = lines.length > 1 ? lines[1].trim() : null;
      CrashReports.record(
        source: 'native',
        error:
            'The app was stopped by the operating system ($signal). '
            'This is a native crash, so there is no Dart stack for it.',
        screen: screen == null || screen.isEmpty ? null : screen,
      );
    } catch (_) {
      // A crash reporter that throws while reporting a crash is worse than one
      // that reports nothing.
    }
  }

  /// Looked up in the process, where iOS has it linked in; null without the
  /// symbol.
  static _InstallDart? _installFn() {
    try {
      return DynamicLibrary.process()
          .lookupFunction<_InstallNative, _InstallDart>(
            'mangayomi_install_crash_handler',
          );
    } catch (_) {
      return null;
    }
  }

  static _ContextDart? _contextFn() {
    try {
      return DynamicLibrary.process()
          .lookupFunction<_ContextNative, _ContextDart>(
            'mangayomi_set_crash_context',
          );
    } catch (_) {
      return null;
    }
  }
}

typedef _InstallNative = Int32 Function(Pointer<Utf8>);
typedef _InstallDart = int Function(Pointer<Utf8>);
typedef _ContextNative = Void Function(Pointer<Utf8>);
typedef _ContextDart = void Function(Pointer<Utf8>);
