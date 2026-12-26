import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/local_books/scan_downloads.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:mangayomi/services/local_books/unreadable_books.dart';

/// What one scan of the local folders sees, and what it has to tell once it is
/// over.
class ScanRun {
  ScanRun(
    this.ref, {
    required this.downloads,
    required this.books,
    required this.lastMissing,
  });

  final Ref ref;
  final ScanDownloads downloads;
  final UnreadableBooks books;

  final Set<String> lastMissing;

  /// Names of the folders whose listing succeeded.
  final reachable = <String>{};

  /// What stands at the top of each folder still to be read, by its path: a
  /// title among them has not moved away.
  final ahead = <String?, Set<String>>{};

  /// Links of the titles found, and of those whose own folder could not be
  /// listed.
  final seen = <String>{};
  final unsure = <String>{};
  final titleCounts = <String, int>{};

  /// Folders with titles seen, listed, and not.
  final folders = <FolderReport>[];

  /// Books found not downloaded (iCloud Drive downloads them on Wi-Fi, or when
  /// opened) or that could not be read.
  final unreadable = <UnreadableFile>[];

  /// Configured folders that could not be opened or listed.
  final unreachable = <String>[];

  /// Titles whose details.json could not be read.
  final badDetails = <String>[];

  /// The first error reading a cover from an archive.
  Object? coverError;

  /// Whether a title this scan found new came by sync while it ran.
  bool syncedMeanwhile = false;
}
