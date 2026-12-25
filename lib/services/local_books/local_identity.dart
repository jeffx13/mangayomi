/// How the scan knows titles and files again, whatever their folder is called.
library;

import 'dart:io';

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

/// [path] without iOS's /private, which it spells some paths with.
String withoutPrivate(String path) =>
    path.startsWith('/private/') ? path.substring('/private'.length) : path;

/// What a file's size and modification time (ms) say about its contents.
String fileStamp(int size, int modifiedMs) => '$size:$modifiedMs';

/// The stamp of the file at [path], '' when it can't be read.
Future<String> stampOf(String path) async {
  try {
    final stat = await File(path).stat();
    return fileStamp(stat.size, stat.modified.millisecondsSinceEpoch);
  } catch (_) {
    return '';
  }
}

/// A listed file's stamp ('' when [offDevice]) and time, null when gone. iOS
/// lists a file kept off the device, though only its placeholder is there.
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

/// A stamp of '' (a file iCloud keeps off the device) is never a change and
/// names no file. Rows move only between the only two files with one stamp.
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

/// The one title with [link]'s type and relative key, its folder not set up
/// here or its files [missing]; null when none or several.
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

/// The only [gone] title whose stamps are all among the new one's: a rename in
/// Files keeps size and date. Null when none or several.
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

/// Titles of [reachable] folders with no file found; one in [unsure] (its own
/// folder not listed) is neither missing nor seen.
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

/// The stamp a cover read from a book or audio file carries.
String epubCoverTag(String file, String stamp) => 'epub:$file:$stamp';

/// Only when [folderStamp] changed, and never over a cover chosen in the app
/// (no [coverStamp]).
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

/// The first volume gives the cover whichever was read first: a book replaces
/// its own or a later volume's.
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
