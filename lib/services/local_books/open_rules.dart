/// Why a local book can't be opened, decided from what was found. Pure Dart,
/// so the readers and the tests share it.
library;

/// How asking for a file to be downloaded ended.
enum DownloadResult { ready, timedOut, failed }

enum LocalFileProblem {
  /// No configured folder has the name the book's path starts with.
  folderNotSetUp,

  /// The folder is set up, but its access was lost or its drive is gone.
  folderUnreachable,

  /// The folder is there and the file is not.
  missing,

  /// The file is in iCloud Drive and could not be fetched.
  notDownloaded,

  /// iCloud is still fetching it after the wait.
  stillDownloading,
}

/// What keeps the book from opening, or null when it can. [offloaded] is
/// whether iCloud Drive keeps the file off the device; [download] is how
/// fetching it ended, null when none was asked for.
LocalFileProblem? localFileProblem({
  required bool folderSetUp,
  required bool folderReachable,
  required bool fileThere,
  bool offloaded = false,
  DownloadResult? download,
}) {
  if (!folderSetUp) return LocalFileProblem.folderNotSetUp;
  if (!folderReachable) return LocalFileProblem.folderUnreachable;
  if (download == DownloadResult.timedOut) {
    return LocalFileProblem.stillDownloading;
  }
  if (download == DownloadResult.failed) {
    return fileThere || offloaded
        ? LocalFileProblem.notDownloaded
        : LocalFileProblem.missing;
  }
  if (fileThere) return null;
  return offloaded ? LocalFileProblem.notDownloaded : LocalFileProblem.missing;
}

/// Whether the file on disk is not the one the saved rows were read from:
/// both stamps are known and differ.
bool fileChangedSinceScan(String? saved, String current) =>
    (saved ?? '').isNotEmpty && current.isNotEmpty && saved != current;

/// Whether [path] is the way a file outside the local folders is stored (an
/// import kept in the app's own storage), not a virtual `Folder/Title/File`.
bool isOutsideFolders(String path) =>
    path.startsWith('/') ||
    path.startsWith(r'\') ||
    RegExp(r'^[A-Za-z]:[\\/]').hasMatch(path);

/// The name of the book format at [path] when the reader can't be counted on
/// to read it (Kindle, FB2), else null.
String? unsupportedBookFormat(String path) {
  final dot = path.lastIndexOf('.');
  final extension = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
  return const {'mobi', 'azw', 'azw3', 'fb2', 'fbz'}.contains(extension)
      ? extension.toUpperCase()
      : null;
}

/// [names] for a sentence: the first [shown], then how many more.
String summarizeNames(List<String> names, {int shown = 3}) {
  final distinct = names.toSet().toList();
  final head = distinct.take(shown).join(', ');
  final more = distinct.length - shown;
  return more > 0 ? '$head +$more' : head;
}
