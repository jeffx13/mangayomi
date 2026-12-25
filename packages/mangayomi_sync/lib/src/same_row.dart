// Which stored row is the same thing as one a device sends under an id of its
// own.
import 'dart:convert';

import 'store.dart';
import 'validation.dart';

class SameRows {
  SameRows(this._store);

  final SyncStore _store;

  StoredRow? byKey(String entity, String? naturalKey) => naturalKey == null
      ? null
      : _store.liveByNaturalKey(entity, naturalKey).firstOrNull;

  /// Same source, link and language: a source of several languages gives each
  /// the same links. Without a language a title is taken for any.
  StoredRow? titleLike(Map<String, dynamic> row) {
    String language(Map row) => row['lang'] as String? ?? '';
    final wanted = language(row);
    // A device that knows no local key, or has two titles of it, told a local
    // title by its link.
    for (final key in [
      mangaKey(row),
      mangaKey({...row, 'localKey': null}),
    ]) {
      if (key == null) continue;
      StoredRow? unsaid;
      for (final stored in _store.liveByNaturalKey('manga', key)) {
        final theirs = language(jsonDecode(stored.data!) as Map);
        if (theirs == wanted) return stored;
        if (wanted.isEmpty || theirs.isEmpty) unsaid ??= stored;
      }
      if (unsaid != null) return unsaid;
    }
    return null;
  }

  /// The link [manga] has with the tracker [syncId] for [season], of which it
  /// has one. Read through, not found by key: links stored before have none.
  StoredRow? linkOf(int manga, Object? syncId, Object? season) {
    if (syncId == null) return null;
    for (final stored in _store.liveChildren('tracks', manga)) {
      final link = jsonDecode(stored.data!) as Map;
      if (link['syncId'] == syncId && link['season'] == season) return stored;
    }
    return null;
  }

  /// Read through: older hosts stored categories without a key, maybe two of a
  /// name, of which the lower id wins.
  StoredRow? categoryNamed(Map<String, dynamic> row) {
    StoredRow? same;
    for (final stored in _store.changes(
      entity: 'categories',
      deleted: false,
      after: 0,
      limit: maxRowsPerEntity,
    )) {
      final other = jsonDecode(stored.data!) as Map<String, dynamic>;
      if (other['name'] == row['name'] &&
          other['forItemType'] == row['forItemType'] &&
          (same == null || stored.clientId < same.clientId)) {
        same = stored;
      }
    }
    return same;
  }

  // Fields are joined with the unit separator, not NUL: some stores cut a
  // string at a NUL.
  static String? mangaKey(Map<String, dynamic> row) {
    final link = row['link'] as String?;
    if (link == null || link.isEmpty) return null;
    final local = row['localKey'] as String? ?? '';
    final where = local.isEmpty ? link : '*/$local';
    return '${row['itemType']}\u001f${row['source'] ?? ''}\u001f$where';
  }

  static String? chapterKey(int manga, Map<String, dynamic> row) {
    final url = row['url'] as String?;
    if (url == null || url.isEmpty) return null;
    // The section ids of a book repeat in the next volume: its file tells
    // them apart.
    final file = row['archivePath'] as String? ?? '';
    return [manga, url, if (file.isNotEmpty) _inFolder(file)].join('\u001f');
  }

  /// A local book's path inside its folder, whose name each device chooses;
  /// one outside the folders (an absolute path) as it is.
  static String _inFolder(String path) =>
      RegExp(r'^([/\\]|[A-Za-z]:)').hasMatch(path)
      ? path
      : path.substring(path.indexOf('/') + 1);
}
