/// What the last scan of the local folders found, for the screens to show.
library;

enum FolderReach { reachable, cantReach, accessLost }

enum UnreadableReason { notDownloaded, cantRead }

class FolderReport {
  const FolderReport(this.name, this.reach, this.titles);

  final String name;
  final FolderReach reach;

  /// Titles the scan saw in it.
  final int titles;
}

class UnreadableFile {
  const UnreadableFile({
    required this.path,
    required this.title,
    required this.reason,
    this.error,
  });

  /// The file's virtual path.
  final String path;

  /// The virtual path of the title it belongs to.
  final String title;
  final UnreadableReason reason;
  final String? error;
}

class LocalScanReport {
  const LocalScanReport({
    this.folders = const [],
    this.unreadable = const [],
    this.skipped = const [],
    this.missingIds = const {},
    this.unlistedIds = const {},
  });

  final List<FolderReport> folders;
  final List<UnreadableFile> unreadable;

  /// Virtual paths of title folders with no file the app reads.
  final List<String> skipped;

  /// Titles of reachable folders with none of their files found.
  final Set<int> missingIds;

  /// Titles outside the library that two scans in a row missed, and that
  /// have progress, so their rows stay.
  final Set<int> unlistedIds;
}
