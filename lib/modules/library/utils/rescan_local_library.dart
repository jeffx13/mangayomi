import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';

/// Rescans the local folders now, or after the scan in progress, which may
/// have listed them before a book was added; problems are reported.
Future<void> rescanLocalLibrary(WidgetRef ref) =>
    ref.read(localScanProvider)(asked: true);
