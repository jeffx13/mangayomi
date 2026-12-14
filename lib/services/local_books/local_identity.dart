/// How the scan tells local titles and files apart from one scan to the
/// next, whatever their folder is called. Pure Dart, so the scanner and the
/// tests share it.
library;

import 'package:collection/collection.dart' show compareNatural;
import 'package:mangayomi/models/manga.dart' show ItemType;

/// The first segment of a virtual path: the folder's name.
String folderOf(String virtualPath) {
  final at = virtualPath.indexOf('/');
  return at < 0 ? virtualPath : virtualPath.substring(0, at);
}

/// [virtualPath] without its folder: names a title or file on any device.
String relativeKey(String virtualPath) {
  final at = virtualPath.indexOf('/');
  return at < 0 ? '' : virtualPath.substring(at + 1);
}

/// [path] with its folder [from] replaced by [to]; other paths come back as
/// they were.
String rebaseFolder(String path, String from, String to) {
  if (path == from) return to;
  return path.startsWith('$from/') ? '$to${path.substring(from.length)}' : path;
}

/// What a file's size and modification time (ms) say about its contents.
String fileStamp(int size, int modifiedMs) => '$size:$modifiedMs';

/// What a scan knows of a file it listed: its stamp, '' when iCloud Drive
/// keeps it [offDevice], and its modification time; null when it is gone.
/// iOS lists a file kept off the device by its own name while only its
/// placeholder is there, so it is found without being on disk.
({String stamp, int? modified})? listedFile({
  required bool exists,
  required bool offDevice,
  int size = 0,
  int? modified,
}) {
  if (!exists) return offDevice ? (stamp: '', modified: null) : null;
  return (
    stamp: offDevice || modified == null ? '' : fileStamp(size, modified),
    modified: modified,
  );
}

typedef SeenFile = ({String path, String stamp});
typedef FileRow = ({int id, String path, String stamp});

/// What a title's files, as the scan listed them, ask of its chapter rows.
class TitleFilesPlan {
  const TitleFilesPlan({
    required this.added,
    required this.changed,
    required this.unstamped,
    required this.moved,
    required this.vanished,
  });

  /// Files no row points to.
  final List<SeenFile> added;

  /// Files whose rows carry another stamp: edited or replaced.
  final List<SeenFile> changed;

  /// Stamps to record on the rows of files seen for the first time.
  final Map<String, String> unstamped;

  /// Rows to re-point, by old path: the file was renamed or moved.
  final Map<String, SeenFile> moved;

  /// Paths rows point to that the listing no longer has.
  final List<String> vanished;
}

/// Compares [seen] files, listed in a title's folder, with the [rows] the
/// title already has. A stamp of '' is unknown (a file iCloud keeps off the
/// device): it is never a change and never names a file. A new file takes
/// over the rows of a vanished one only when they are the only two with
/// that stamp.
TitleFilesPlan planTitleFiles(Iterable<SeenFile> seen, Iterable<FileRow> rows) {
  final stored = <String, String>{};
  for (final row in rows) {
    final known = stored[row.path] ?? '';
    stored[row.path] = known.isNotEmpty ? known : row.stamp;
  }
  final seenPaths = {for (final f in seen) f.path};
  final added = <SeenFile>[];
  final changed = <SeenFile>[];
  final unstamped = <String, String>{};
  for (final file in seen) {
    final before = stored[file.path];
    if (before == null) {
      added.add(file);
    } else if (file.stamp.isEmpty) {
      continue;
    } else if (before.isEmpty) {
      unstamped[file.path] = file.stamp;
    } else if (before != file.stamp) {
      changed.add(file);
    }
  }
  final gone = [
    for (final path in stored.keys)
      if (!seenPaths.contains(path)) path,
  ];
  final moved = <String, SeenFile>{};
  for (final path in gone) {
    final stamp = stored[path]!;
    if (stamp.isEmpty) continue;
    final sameGone = gone.where((g) => stored[g] == stamp).length;
    final candidates = added.where((f) => f.stamp == stamp).toList();
    if (sameGone == 1 && candidates.length == 1) {
      moved[path] = candidates.single;
    }
  }
  final taken = {for (final f in moved.values) f.path};
  return TitleFilesPlan(
    added: [
      for (final f in added)
        if (!taken.contains(f.path)) f,
    ],
    changed: changed,
    unstamped: unstamped,
    moved: moved,
    vanished: [
      for (final path in gone)
        if (!moved.containsKey(path)) path,
    ],
  );
}

typedef TitleRef = ({String link, ItemType type});

/// The link of the one title [link] re-attaches to: the same item type and
/// relative key, under a folder that is not configured here (renamed,
/// removed, another device's) or whose files were [missing]. Null when none
/// or several qualify.
String? reattachSource({
  required String link,
  required ItemType type,
  required Iterable<TitleRef> titles,
  required Set<String> configuredFolders,
  required Set<String> missing,
}) {
  final key = relativeKey(link);
  if (key.isEmpty) return null;
  final found = [
    for (final t in titles)
      if (t.link != link &&
          t.type == type &&
          relativeKey(t.link) == key &&
          (!configuredFolders.contains(folderOf(t.link)) ||
              missing.contains(t.link)))
        t.link,
  ];
  return found.length == 1 ? found.single : null;
}

/// A title that is gone from where it was: its [link], type and the
/// stamps of the files its chapters were read from.
typedef GoneTitle = ({String link, ItemType type, Set<String> stamps});

/// The [gone] title a new title of [type] was before a rename or move in
/// Files: the only one whose files' stamps are all among the new title's
/// [stamps] (a rename keeps a file's size and date). Null when none or
/// several match, or nothing is stamped.
String? renamedSource({
  required ItemType type,
  required Set<String> stamps,
  required Iterable<GoneTitle> gone,
}) {
  if (stamps.isEmpty) return null;
  final found = [
    for (final t in gone)
      if (t.type == type && t.stamps.isNotEmpty && stamps.containsAll(t.stamps))
        t.link,
  ];
  return found.length == 1 ? found.single : null;
}

/// The links of [titles] that are missing: in a folder [reachable] in this
/// scan, with none of its files found. A title in [unsure] (its own folder
/// could not be listed) is neither missing nor seen.
Set<String> missingTitles({
  required Iterable<String> titles,
  required Set<String> reachable,
  required Set<String> seen,
  Set<String> unsure = const {},
}) => {
  for (final link in titles)
    if (reachable.contains(folderOf(link)) &&
        !seen.contains(link) &&
        !unsure.contains(link))
      link,
};

/// Counts the scans in a row that missed each title, so a half-listed iCloud
/// folder does not make a title leave.
class ScanMisses {
  final _counts = <String, int>{};

  /// Records a scan and returns the titles missed [times] scans in a row.
  Set<String> record({
    required Iterable<String> missed,
    required Iterable<String> seen,
    int times = 2,
  }) {
    for (final link in seen) {
      _counts.remove(link);
    }
    final gone = <String>{};
    for (final link in missed) {
      final n = (_counts[link] ?? 0) + 1;
      _counts[link] = n;
      if (n >= times) gone.add(link);
    }
    return gone;
  }
}

/// Whether a chapter carries something the reader did: read, a place, a
/// bookmark or notes.
bool chapterHasProgress({
  bool? isRead,
  String? lastPageRead,
  String? position,
  String? annotations,
  bool? isBookmarked,
}) =>
    isRead == true ||
    isBookmarked == true ||
    (double.tryParse(lastPageRead ?? '') ?? 0) > 0 ||
    (position ?? '').isNotEmpty ||
    (annotations ?? '').isNotEmpty && annotations != '[]';

/// The stamp a cover read from a title's folder image carries.
String folderCoverTag(String stamp) => 'folder:$stamp';

/// The stamp a cover read from a book file carries.
String epubCoverTag(String file, String stamp) => 'epub:$file:$stamp';

/// Whether to read the folder's cover image (stamped [folderStamp]): never
/// over a cover chosen in the app (no [coverStamp]), and only when its stamp
/// changed.
bool readFolderCover({
  required bool hasCover,
  required String? coverStamp,
  required String folderStamp,
}) =>
    coverStamp == null ? !hasCover : coverStamp != folderCoverTag(folderStamp);

/// The book a cover tagged by [epubCoverTag] was read from, or null.
String? epubCoverFile(String? coverStamp) {
  if (coverStamp == null || !coverStamp.startsWith('epub:')) return null;
  final rest = coverStamp.substring('epub:'.length);
  // The book's stamp follows it: "size:modified", or nothing.
  if (rest.endsWith(':')) return rest.substring(0, rest.length - 1);
  final last = rest.lastIndexOf(':');
  final cut = last <= 0 ? -1 : rest.lastIndexOf(':', last - 1);
  return cut < 0 ? null : rest.substring(0, cut);
}

/// Whether the cover of the book at [file] may become the title's: when it
/// has none, or the one it has came from this book or a later volume, so
/// the first volume gives it whichever was read first.
bool takeBookCover({
  required bool hasCover,
  required String? coverStamp,
  required String file,
}) {
  if (!hasCover) return true;
  final from = epubCoverFile(coverStamp);
  // By file name: a cover keeps the path its book had before a folder
  // rename.
  String name(String path) => path.substring(path.lastIndexOf('/') + 1);
  return from != null && compareNatural(name(file), name(from)) <= 0;
}
