import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';

Future<void> _lastRefresh = Future.value();

/// Rescans the local folders now, after any scan in progress, which may
/// have started before a book was added and missed it. A refresh still
/// running is left to finish: invalidating its provider would dispose the
/// Ref the scan is using.
Future<void> rescanLocalLibrary(WidgetRef ref) {
  final refresh = _lastRefresh.then((_) {
    ref.invalidate(refreshLocalLibraryProvider);
    return ref.read(refreshLocalLibraryProvider.future);
  });
  _lastRefresh = refresh.then((_) {}, onError: (_) {});
  return refresh;
}
