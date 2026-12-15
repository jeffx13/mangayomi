// What a host or sync server does with a sync request (`/api/sync/v1`): a
// row is stored when it is newer than the stored one by the uploading
// device's clock, what two devices added apart becomes one row (the response
// tells the device the id to adopt), and deleting a title deletes what
// belongs to it.
//
// The newer row gives way where it only says that a device knew no better:
// a chapter it merely listed, a title it opened without adding it.
//
// Devices page through changes by when the store took them, on the host's
// own clock, never by the uploading device's: an edit made offline and
// uploaded later carries an older time than the other devices' last sync,
// and paging by it, they would never see it.
import 'dart:convert';
import 'dart:math';

import 'store.dart';
import 'validation.dart';

/// Whether nothing was done with a chapter, as a list refresh first stores
/// one: it says nothing about the reader, so it never replaces what another
/// device knows. Marking a chapter unread and taking its bookmark away leave
/// "1" in [lastPageRead], which does count.
bool isChapterUntouched({
  required bool? isRead,
  required bool? isBookmarked,
  required String? lastPageRead,
  required String? position,
  required String? annotations,
}) =>
    isRead != true &&
    isBookmarked != true &&
    [lastPageRead, position, annotations].every((v) => (v ?? '').isEmpty);

class SyncEngine {
  SyncEngine(this._store, {int Function()? clock, this.pageSize = 2000})
    : _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final SyncStore _store;
  final int Function() _clock;

  /// Rows of one entity per response.
  final int pageSize;

  /// How far ahead of the host's clock an `updatedAt` may be. Beyond, it is
  /// taken as now: a row dated years ahead would otherwise win against every
  /// later edit, for good.
  static const maxClockSkew = Duration(days: 1);

  static const _meta = 'meta';
  static const _settings = 'settings';
  static const _children = ['chapters', 'tracks', 'histories', 'updates'];

  /// The kinds of row two devices may add apart, with the response's key for
  /// the ids to take instead of their own.
  static const _remapKeys = {
    'categories': 'categoryClientIdRemap',
    'words': 'wordClientIdRemap',
    'manga': 'mangaClientIdRemap',
    'chapters': 'chapterClientIdRemap',
  };

  /// What the reader did with a chapter, apart from what its source says.
  static const _marks = [
    'isRead',
    'isBookmarked',
    'lastPageRead',
    'position',
    'annotations',
  ];

  late int _lastStamp;

  /// Applies [request], a decoded JSON sync request, and answers with the
  /// response a device expects. Throws [SyncRequestInvalid] for a request to
  /// refuse, before anything is stored.
  Map<String, dynamic> handle(Object? request) {
    final valid = validateSyncRequest(request);
    return _store.transaction(() {
      _lastStamp = _store.get(_meta, 0)?.receivedAt ?? 0;
      final response = _handle(valid);
      _store.put(
        StoredRow(
          entity: _meta,
          clientId: 0,
          receivedAt: _lastStamp,
          updatedAt: 0,
        ),
      );
      return response;
    });
  }

  /// The newest stamp given out: what a device that synced now has seen.
  int get lastStamp => _store.get(_meta, 0)?.receivedAt ?? 0;

  /// A time on the host's clock that no row had before, so paging never
  /// skips or repeats one, even when the clock goes back.
  int _stamp() => _lastStamp = max(_clock(), _lastStamp + 1);

  Map<String, dynamic> _handle(ValidSyncRequest request) {
    final applied = {for (final entity in syncEntities) entity: <int>{}};
    final remaps = {for (final entity in _remapKeys.keys) entity: <int, int>{}};

    for (final row in _knownFirst('categories', request)) {
      final met = _adopt('categories', row, () => _categoryNamed(row), remaps);
      // Sent back to a device that met it here: one that knows no remap for
      // categories takes the id from the row of that name.
      if (_upsert('categories', row) && !met) {
        applied['categories']!.add(row['clientId']);
      }
    }
    for (final row in request.rows['words']!) {
      final key = '${row['word']}\u001f${row['sentence'] ?? ''}';
      _adopt('words', row, () => _byKey('words', key), remaps);
      if (_upsert('words', row, naturalKey: key)) {
        applied['words']!.add(row['clientId']);
      }
    }

    for (final row in _knownFirst('manga', request)) {
      final key = _mangaKey(row);
      final met = _adopt(
        'manga',
        row,
        // A device that knows no local key, or has two titles of it, told a
        // local title by its link.
        () =>
            _byKey('manga', key) ??
            _byKey('manga', _mangaKey({...row, 'localKey': null})),
        remaps,
      );
      if (_upsert('manga', row, naturalKey: key, met: met)) {
        applied['manga']!.add(row['clientId']);
      }
    }

    for (final row in request.rows['chapters']!) {
      final manga = _liveParent(row);
      if (manga == null) continue;
      final key = _chapterKey(manga, row);
      _adopt('chapters', row, () => _byKey('chapters', key), remaps);
      if (_upsert('chapters', row, naturalKey: key, parent: manga)) {
        applied['chapters']!.add(row['clientId']);
      }
    }

    for (final entity in ['tracks', 'updates']) {
      for (final row in request.rows[entity]!) {
        final manga = _liveParent(row);
        if (manga == null) continue;
        if (_upsert(entity, row, parent: manga)) {
          applied[entity]!.add(row['clientId']);
        }
      }
    }

    for (final row in request.rows['histories']!) {
      final manga = _liveParent(row);
      final chapter = _canonical('chapters', row['chapterClientId'] as int);
      if (manga == null || !_live('chapters', chapter)) continue;
      row['chapterClientId'] = chapter;
      if (_upsert('histories', row, parent: manga)) {
        applied['histories']!.add(row['clientId']);
      }
    }

    final settings = request.settings;
    final settingsApplied =
        settings != null &&
        _upsert(_settings, {
          'clientId': 1,
          'updatedAt': settings['updatedAt'],
          'data': settings['data'],
        });

    for (final entity in syncEntities) {
      for (final id in request.deleted[entity] ?? const <int>[]) {
        _delete(entity, _canonical(entity, id));
      }
    }

    return _pull(request, applied, settingsApplied, remaps);
  }

  // ---------------------------------------------------------------------
  // Writing
  // ---------------------------------------------------------------------

  bool _live(String entity, int clientId) =>
      _store.get(entity, clientId)?.deleted == false;

  /// The clientId [clientId] stands for, once it was found to duplicate a
  /// row stored under another.
  int _canonical(String entity, int clientId) =>
      _store.get('alias:$entity', clientId)?.parentClientId ?? clientId;

  /// The canonical manga [row] belongs to, rewritten into it, or null when
  /// the store has no such manga: nothing to attach the row to.
  int? _liveParent(Map<String, dynamic> row) {
    final manga = _canonical('manga', row['mangaClientId'] as int);
    if (!_live('manga', manga)) return null;
    row['mangaClientId'] = manga;
    return manga;
  }

  /// The rows of [entity] in [request], those stored here first: one of them
  /// may just have given up the name or link that a new one now has.
  List<Map<String, dynamic>> _knownFirst(
    String entity,
    ValidSyncRequest request,
  ) {
    final known = <Map<String, dynamic>>[];
    final added = <Map<String, dynamic>>[];
    for (final row in request.rows[entity]!) {
      final id = _canonical(entity, row['clientId'] as int);
      (_store.get(entity, id) == null ? added : known).add(row);
    }
    return [...known, ...added];
  }

  StoredRow? _byKey(String entity, String? naturalKey) =>
      naturalKey == null ? null : _store.liveByNaturalKey(entity, naturalKey);

  /// Gives [row] the clientId it is stored under: that of the row [find]
  /// gives, the same thing from another device, when its own is new here.
  /// [remaps] then tells the device the id to take. True the first time, when
  /// the two were added apart.
  bool _adopt(
    String entity,
    Map<String, dynamic> row,
    StoredRow? Function() find,
    Map<String, Map<int, int>> remaps,
  ) {
    final incoming = row['clientId'] as int;
    var clientId = _canonical(entity, incoming);
    final same = _store.get(entity, clientId) == null ? find() : null;
    if (same != null) {
      clientId = same.clientId;
      _store.put(
        StoredRow(
          entity: 'alias:$entity',
          clientId: incoming,
          receivedAt: 0,
          updatedAt: 0,
          parentClientId: clientId,
        ),
      );
    }
    if (clientId != incoming) remaps[entity]![incoming] = clientId;
    row['clientId'] = clientId;
    return same != null;
  }

  /// The live category with the name and kind of [row]. Read through, not
  /// found by key: there are few, and hosts that did not match them stored
  /// them without one. Those may hold two of a name, of which the devices
  /// settle on the lower id.
  StoredRow? _categoryNamed(Map<String, dynamic> row) {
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

  /// Stores [row] unless the stored version is as new or newer. A newer
  /// version brings a deleted row back, except a manga: its chapters, tracks
  /// and history were deleted with it and cannot come back with it, so a
  /// device that edited the title offline is told to delete it too.
  ///
  /// True when what is stored now is [row] itself, which its device then
  /// needs not be sent.
  bool _upsert(
    String entity,
    Map<String, dynamic> row, {
    String? naturalKey,
    int? parent,
    bool met = false,
  }) {
    final now = _clock();
    var updatedAt = row['updatedAt'] as int;
    if (updatedAt > now + maxClockSkew.inMilliseconds) updatedAt = now;
    row['updatedAt'] = updatedAt;

    final clientId = row['clientId'] as int;
    final stored = _store.get(entity, clientId);
    if (stored?.deleted == true && entity == 'manga') return false;
    final newer = stored == null || updatedAt > stored.updatedAt;
    final merged = stored?.data == null
        ? null
        : _merge(entity, row, stored!, newer: newer, met: met);
    if (merged == null && !newer) return false;
    if (merged != null) {
      // Newer than both, so every device takes it, the uploading one too.
      updatedAt = max(updatedAt, stored!.updatedAt) + 1;
      merged
        ..['clientId'] = clientId
        ..['updatedAt'] = updatedAt;
    }

    _store.put(
      StoredRow(
        entity: entity,
        clientId: clientId,
        updatedAt: updatedAt,
        receivedAt: _stamp(),
        naturalKey: newer ? naturalKey : stored.naturalKey,
        parentClientId: parent,
        data: jsonEncode(merged ?? row),
      ),
    );
    return merged == null;
  }

  /// [row] and the [stored] version made into one where the older of the two
  /// knows something the newer lacks, or null when the newer simply wins:
  /// - a chapter nothing was done with does not undo what was done with it on
  ///   another device;
  /// - of a title two devices added apart and that [met] now, the one in a
  ///   library wins: opening it elsewhere does not take it out.
  static Map<String, dynamic>? _merge(
    String entity,
    Map<String, dynamic> row,
    StoredRow stored, {
    required bool newer,
    required bool met,
  }) {
    // Decided by the incoming row alone where possible: the stored one need
    // not be read then.
    if (entity == 'chapters' ? _untouched(row) != newer : !met) return null;
    final other = jsonDecode(stored.data!) as Map<String, dynamic>;
    final (older, newest) = newer ? (other, row) : (row, other);
    if (entity == 'manga') {
      return older['favorite'] == true && newest['favorite'] != true
          ? {...older}
          : null;
    }
    if (!_untouched(newest) || _untouched(older)) return null;
    return {
      ...newest,
      for (final mark in _marks)
        if (older.containsKey(mark)) mark: older[mark],
      // The length its place is told against, which a source may not give.
      'duration': ?newest['duration'] ?? older['duration'],
    };
  }

  static bool _untouched(Map<String, dynamic> chapter) => isChapterUntouched(
    isRead: chapter['isRead'] as bool?,
    isBookmarked: chapter['isBookmarked'] as bool?,
    lastPageRead: chapter['lastPageRead'] as String?,
    position: chapter['position'] as String?,
    annotations: chapter['annotations'] as String?,
  );

  /// Leaves a tombstone for the devices that still have the row, and for a
  /// manga, for everything that belongs to it.
  void _delete(String entity, int clientId) {
    _tombstone(_store.get(entity, clientId), entity, clientId);
    if (entity != 'manga') return;
    for (final child in _children) {
      for (final row in _store.liveChildren(child, clientId)) {
        _tombstone(row, child, row.clientId);
      }
    }
  }

  void _tombstone(StoredRow? stored, String entity, int clientId) {
    if (stored?.deleted == true) return;
    _store.put(
      StoredRow(
        entity: entity,
        clientId: clientId,
        updatedAt: _clock(),
        receivedAt: _stamp(),
        deleted: true,
        // Kept, so a child deleted with its manga is still found by it.
        parentClientId: stored?.parentClientId,
      ),
    );
  }

  // Fields are joined with the unit separator, not NUL: some stores cut a
  // string at a NUL.
  static String? _mangaKey(Map<String, dynamic> row) {
    final link = row['link'] as String?;
    if (link == null || link.isEmpty) return null;
    final local = row['localKey'] as String? ?? '';
    final where = local.isEmpty ? link : '*/$local';
    return '${row['itemType']}\u001f${row['source'] ?? ''}\u001f$where';
  }

  static String? _chapterKey(int manga, Map<String, dynamic> row) {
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

  // ---------------------------------------------------------------------
  // Reading
  // ---------------------------------------------------------------------

  Map<String, dynamic> _pull(
    ValidSyncRequest request,
    Map<String, Set<int>> applied,
    bool settingsApplied,
    Map<String, Map<int, int>> remaps,
  ) {
    final since = request.since;
    final response = <String, dynamic>{};
    final cursors = <String, String?>{};
    final totalCounts = <String, int>{};
    var hasMore = false;

    // A title is stored with the category ids it came with, some of them
    // another device's for the same category.
    final categoryIds = <int, int>{};
    Map<String, dynamic> wire(String entity, StoredRow row) {
      final json = jsonDecode(row.data!) as Map<String, dynamic>;
      final ids = entity == 'manga' ? json['categoryClientIds'] as List? : null;
      if (ids == null || ids.isEmpty) return json;
      return json
        ..['categoryClientIds'] = {
          for (final id in ids.cast<int>())
            categoryIds[id] ??= _canonical('categories', id),
        }.toList();
    }

    for (final entity in syncEntities) {
      final cursor = int.tryParse(request.cursors[entity] ?? '');
      final rows = _store.changes(
        entity: entity,
        deleted: false,
        after: cursor ?? since,
        limit: pageSize + 1,
      );
      final more = rows.length > pageSize;
      final page = more ? rows.sublist(0, pageSize) : rows;
      hasMore |= more;
      // A finished entity keeps a cursor at the time it finished: the next
      // page asks only for what arrived since, and a null would mean "not
      // started" and send it all again.
      cursors[entity] = more ? '${page.last.receivedAt}' : '${_stamp()}';
      if (cursor == null) {
        totalCounts[entity] = _store.countChanges(
          entity: entity,
          deleted: false,
          after: since,
        );
      }
      // What this same request just stored is the device's own: no need to
      // send it back.
      response[entity] = [
        for (final row in page)
          if (!applied[entity]!.contains(row.clientId)) wire(entity, row),
      ];
    }

    final tombstoneCursor = int.tryParse(request.cursors['tombstones'] ?? '');
    final deleted = _store.changes(
      deleted: true,
      after: tombstoneCursor ?? since,
      limit: pageSize + 1,
    );
    final moreDeleted = deleted.length > pageSize;
    final deletedPage = moreDeleted ? deleted.sublist(0, pageSize) : deleted;
    hasMore |= moreDeleted;
    cursors['tombstones'] = moreDeleted
        ? '${deletedPage.last.receivedAt}'
        : '${_stamp()}';
    if (tombstoneCursor == null) {
      totalCounts['tombstones'] = _store.countChanges(
        deleted: true,
        after: since,
      );
    }
    response['tombstones'] = {
      for (final entity in syncEntities)
        entity: [
          for (final row in deletedPage)
            if (row.entity == entity) row.clientId,
        ],
    };

    final settings = _store.get(_settings, 1);
    response['settings'] =
        settings != null && settings.receivedAt > since && !settingsApplied
        ? {
            'data': (jsonDecode(settings.data!) as Map)['data'],
            'updatedAt': settings.updatedAt,
          }
        : null;

    response['hasMore'] = hasMore;
    // Everything stored up to this stamp has now reached the device, its own
    // uploads included: the next sync starts after it. A fresh stamp rather
    // than the last one, so it also moves with the clock and the device keeps
    // uploading only what it changed since.
    response['syncedAt'] = hasMore ? null : _stamp();
    response['cursors'] = cursors;
    response['totalCounts'] = totalCounts;
    for (final MapEntry(key: entity, value: ids) in remaps.entries) {
      if (ids.isEmpty) continue;
      response[_remapKeys[entity]!] = {
        for (final MapEntry(:key, :value) in ids.entries) '$key': value,
      };
    }
    return response;
  }
}
