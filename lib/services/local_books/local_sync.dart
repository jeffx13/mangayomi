/// How local titles and their chapters are told apart across devices, in
/// sync and in restores, whatever the folder is called on each. Pure Dart, so
/// the applier, the collector, the restore and the tests share it.
library;

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/open_rules.dart'
    show isOutsideFolders;

/// Whether [manga] is a title of the local folders.
bool isLocalTitle(Manga manga) =>
    manga.isLocalArchive == true && manga.source == 'local';

/// Whether a title row goes into an upload. A local title outside the
/// library does not (the scan makes those on every device); one taken out of
/// it ([updatedAt] stamped) does once, so the others drop it too.
bool sendsTitle({
  required bool isLocal,
  required bool favorite,
  required int updatedAt,
}) => !isLocal || favorite || updatedAt > 0;

/// Whether a local title's chapters, tracks, history and updates go into an
/// upload: only the library's do.
bool sendsTitleRows({required bool isLocal, required bool favorite}) =>
    !isLocal || favorite;

/// The paths inside their folders of those of [titles] that no other of them
/// shares, by id: what a device that names the folder otherwise knows them by.
Map<int, String> localKeys(Iterable<Manga> titles) {
  final byKey = <(ItemType, String), int?>{};
  for (final title in titles) {
    final key = _keyOf(title.link ?? '');
    if (key.isEmpty) continue;
    byKey.update((title.itemType, key), (_) => null, ifAbsent: () => title.id);
  }
  return {for (final MapEntry(:key, :value) in byKey.entries) ?value: key.$2};
}

/// The link of the one of [links] (local titles of one item type) that the
/// title at [link] is: the same link, else the only one with its relative
/// key. Null when none or several.
String? matchLocalTitle(String link, Iterable<String> links) {
  if (link.isEmpty) return null;
  final all = links.toList();
  if (all.contains(link)) return link;
  final key = _keyOf(link);
  if (key.isEmpty) return null;
  final found = [
    for (final l in all)
      if (_keyOf(l) == key) l,
  ];
  return found.length == 1 ? found.single : null;
}

/// Whether the book paths [a] and [b] may name one file: the same inside
/// their folders, or at least one that says nothing (none, or outside them).
bool mayBeOneFile(String a, String b) {
  final (x, y) = (_keyOf(a), _keyOf(b));
  return x.isEmpty || y.isEmpty || x == y;
}

String _keyOf(String path) =>
    isOutsideFolders(path) ? '' : relativeKey(path.replaceAll('\\', '/'));

typedef LocalChapterRow = ({int id, String path, String url, String name});

/// The id of the one of [rows] (a local title's chapters) that the incoming
/// chapter is. A chapter with a book path matches by its path inside the
/// folder and its section, so the volumes of one title never collide; one
/// without (a row synced before the file was here) matches by section and
/// name, or by name alone when it has no section.
int? matchLocalChapter(
  Iterable<LocalChapterRow> rows, {
  required String path,
  required String url,
  required String name,
}) {
  final key = _keyOf(path);
  int? only(Iterable<LocalChapterRow> found) {
    final ids = found.take(2).toList();
    return ids.length == 1 ? ids.single.id : null;
  }

  if (key.isNotEmpty) {
    final byPath = only(
      rows.where((r) => _keyOf(r.path) == key && r.url == url),
    );
    if (byPath != null) return byPath;
    // Rows made before this device knew the file's path.
    return only(
      rows.where((r) => r.path.isEmpty && r.url == url && r.name == name),
    );
  }
  if (name.isEmpty) return null;
  return only(rows.where((r) => r.url == url && r.name == name));
}

/// Whether the scan changed a field of the title [stored] that sync carries:
/// not its cover, folder date or link, which differ per device.
bool titleSyncedFieldsChanged(Manga stored, Manga scanned) =>
    stored.name != scanned.name ||
    stored.author != scanned.author ||
    stored.artist != scanned.artist ||
    stored.description != scanned.description ||
    stored.status != scanned.status ||
    !_sameList(stored.genre, scanned.genre);

/// The same for a chapter: its name and number, not its path or file date.
bool chapterSyncedFieldsChanged(Chapter stored, Chapter scanned) =>
    stored.name != scanned.name || stored.number != scanned.number;

bool _sameList(List<String>? a, List<String>? b) {
  final x = a ?? const <String>[];
  final y = b ?? const <String>[];
  if (x.length != y.length) return false;
  for (var i = 0; i < x.length; i++) {
    if (x[i] != y[i]) return false;
  }
  return true;
}

/// What a backup or a pull holds of local books, for telling the user.
typedef LocalBooksSummary = ({int books, List<String> missingFolders});

/// How many of [links] are local books and which of their folders are not
/// among the [configured] ones on this device.
LocalBooksSummary summarizeLocalBooks(
  Iterable<String> links,
  Set<String> configured,
) {
  var books = 0;
  final missing = <String>[];
  for (final link in links) {
    if (link.isEmpty) continue;
    books++;
    if (isOutsideFolders(link)) continue;
    final folder = folderOf(link.replaceAll('\\', '/'));
    if (!configured.contains(folder) && !missing.contains(folder)) {
      missing.add(folder);
    }
  }
  return (books: books, missingFolders: missing);
}
