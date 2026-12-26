import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';

/// A book that failed to parse is not parsed again until its size or date
/// changes, or the user asks for a scan.
class UnreadableBooks {
  final _stamps = <String, String>{};

  /// The error each of them failed with.
  final _errors = <String, String>{};

  void forget() {
    _stamps.clear();
    _errors.clear();
  }

  Future<bool> known(String path) async => _stamps[path] == await stampOf(path);

  void failed(String path, String stamp, [Object? error]) {
    _stamps[path] = stamp;
    if (error != null) _errors[path] = '$error';
  }

  void readable(String path) {
    _stamps.remove(path);
    _errors.remove(path);
  }

  UnreadableFile report(String path, String virtualPath, String title) =>
      UnreadableFile(
        path: virtualPath,
        title: title,
        reason: UnreadableReason.cantRead,
        error: _errors[path],
      );
}
