import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';

/// Waits for a scan in progress, which may have listed before a book came.
Future<void> rescanLocalLibrary(WidgetRef ref) =>
    ref.read(localScanProvider)(asked: true);
