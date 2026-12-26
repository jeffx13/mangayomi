// Answers a sync request: the newer row by the device's clock wins, rows made
// apart become one. Devices page by the host's clock, so offline edits arrive.
import 'dart:convert';
import 'dart:math';

import 'merge_rules.dart';
import 'same_row.dart';
import 'store.dart';
import 'validation.dart';

/// Whether a request only asks if the other end is there: answered with `{}`
/// before it reaches the store or counts as a sync.
bool isStatusProbe(Object? request) =>
    request is Map && request['probe'] == true;

class SyncEngine {
  SyncEngine(this._store, {int Function()? clock, this.pageSize = 2000})
    : _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch);

  final SyncStore _store;
  final int Function() _clock;
  late final _same = SameRows(_store);

  /// Rows of one entity per response.
  final int pageSize;

  /// An `updatedAt` further ahead is taken as now, or it would win for good.
  static const maxClockSkew = Duration(days: 1);

  static const _meta = 'meta';
  static const _settings = 'settings';
  static const _children = [
    'chapters',
    'tracks',
    'histories',
    'updates',
    'picks',
  ];

  /// The kinds of row two devices may add apart, with the response's key for
  /// the ids to take instead of their own.
  static const _remapKeys = {
    'categories': 'categoryClientIdRemap',
    'words': 'wordClientIdRemap',
    'manga': 'mangaClientIdRemap',
    'chapters': 'chapterClientIdRemap',
    'tracks': 'trackClientIdRemap',
  };

  late int _lastStamp;

  /// When the asking device last synced: what the store took until then, it
  /// has seen.
  late int _since;

  /// Throws [SyncRequestInvalid] for a request to refuse, before storing.
  Map<String, dynamic> handle(Object? request) {
    final valid = validateSyncRequest(request);
    return _store.transaction(() {
      _lastStamp = _store.get(_meta, 0)?.receivedAt ?? 0;
      _since = valid.since;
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

  /// A time on the host's clock that no row had before, so paging never
  /// skips or repeats one, even when the clock goes back.
  int _stamp() => _lastStamp = max(_clock(), _lastStamp + 1);

  Map<String, dynamic> _handle(ValidSyncRequest request) {
    final applied = {for (final entity in syncEntities) entity: <int>{}};
    final remaps = {for (final entity in _remapKeys.keys) entity: <int, int>{}};

    for (final row in _knownFirst('categories', request)) {
      final met = _adopt(
        'categories',
        row,
        () => _same.categoryNamed(row),
        remaps,
      );
      // Sent back to a device that met it here: one that knows no remap for
      // categories takes the id from the row of that name.
      if (_upsert('categories', row) && !met) {
        applied['categories']!.add(row['clientId']);
      }
    }
    for (final row in request.rows['words']!) {
      final key = '${row['word']}\u001f${row['sentence'] ?? ''}';
      _adopt('words', row, () => _same.byKey('words', key), remaps);
      if (_upsert('words', row, naturalKey: key)) {
        applied['words']!.add(row['clientId']);
      }
    }

    for (final row in request.rows['readingDays']!) {
      if (_upsert('readingDays', row)) {
        applied['readingDays']!.add(row['clientId']);
      }
    }

    for (final row in _knownFirst('manga', request)) {
      final met = _adopt('manga', row, () => _same.titleLike(row), remaps);
      if (_upsert('manga', row, naturalKey: SameRows.mangaKey(row), met: met)) {
        applied['manga']!.add(row['clientId']);
      }
    }

    for (final row in request.rows['chapters']!) {
      final manga = _liveParent(row);
      if (manga == null) continue;
      final key = SameRows.chapterKey(manga, row);
      _adopt('chapters', row, () => _same.byKey('chapters', key), remaps);
      if (_upsert('chapters', row, naturalKey: key, parent: manga)) {
        applied['chapters']!.add(row['clientId']);
      }
    }

    for (final row in request.rows['tracks']!) {
      final manga = _liveParent(row);
      if (manga == null) continue;
      final (syncId, season) = (row['syncId'], row['season']);
      final met = _adopt(
        'tracks',
        row,
        () => _same.linkOf(manga, syncId, season),
        remaps,
      );
      if (_upsert('tracks', row, parent: manga, met: met)) {
        applied['tracks']!.add(row['clientId']);
      }
    }

    for (final row in request.rows['updates']!) {
      final manga = _liveParent(row);
      if (manga == null) continue;
      if (_upsert('updates', row, parent: manga)) {
        applied['updates']!.add(row['clientId']);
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

    // A title has one row of choices, which goes by the title's id, so two
    // devices' never stand beside each other.
    for (final row in request.rows['picks']!) {
      final manga = _liveParent(row);
      if (manga == null) continue;
      row['clientId'] = manga;
      if (_upsert('picks', row, parent: manga)) applied['picks']!.add(manga);
    }

    final settings = request.settings;
    final settingsApplied =
        settings != null &&
        _upsert(_settings, {
          'clientId': 1,
          'updatedAt': settings['updatedAt'],
          'data': _withLookups(settings['data']),
        });

    for (final entity in syncEntities) {
      // What a device deleted and made anew since it last synced has just
      // taken the old one's place.
      final taken = {...?remaps[entity]?.values};
      for (final id in request.deleted[entity] ?? const <int>[]) {
        final clientId = _canonical(entity, id);
        final gone = _store.get(entity, id)?.deleted == true;
        if (!gone && !taken.contains(clientId)) _delete(entity, clientId);
      }
    }

    return _pull(request, applied, settingsApplied, remaps);
  }

  // An app from before the lookup setup travelled sends none: the one held
  // stays for the other devices.
  Object? _withLookups(Object? data) {
    final held = _store.get(_settings, 1)?.data;
    if (data is! Map || data.containsKey('lookupOptions') || held == null) {
      return data;
    }
    final lookups =
        ((jsonDecode(held) as Map)['data'] as Map?)?['lookupOptions'];
    return lookups == null ? data : {...data, 'lookupOptions': lookups};
  }

  bool _live(String entity, int clientId) =>
      _store.get(entity, clientId)?.deleted == false;

  /// The clientId [clientId] stands for, once it was found to be the same as
  /// a row stored under another.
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

  /// Stores [row] under the clientId of the same thing [find] gives, and tells
  /// in [remaps]. True the first time, when the two were made apart.
  bool _adopt(
    String entity,
    Map<String, dynamic> row,
    StoredRow? Function() find,
    Map<String, Map<int, int>> remaps,
  ) {
    final incoming = row['clientId'] as int;
    var clientId = _canonical(entity, incoming);
    final same = _live(entity, clientId) ? null : find();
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

  /// A newer version revives a deleted row; a manga, whose children went with
  /// it, only if it knew of that. True if what is stored now is [row] itself.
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

    final clientId = row['clientId'] as int;
    final stored = _store.get(entity, clientId);
    if (stored != null && stored.deleted) {
      if (stored.receivedAt <= _since) {
        updatedAt = max(updatedAt, stored.updatedAt + 1);
      } else if (entity == 'manga') {
        return false;
      }
    }
    row['updatedAt'] = updatedAt;
    final newer = stored == null || updatedAt > stored.updatedAt;
    final merged = stored?.data == null
        ? null
        : mergeRows(entity, row, stored!, newer: newer, met: met);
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

  /// Leaves a tombstone for the devices that still have the row, and for a
  /// manga, for everything that belongs to it.
  void _delete(String entity, int clientId) {
    final stored = _store.get(entity, clientId);
    _tombstone(stored, entity, clientId);
    if (entity == 'histories') _deleteEarlierPlaces(stored);
    if (entity != 'manga') return;
    for (final child in _children) {
      for (final row in _store.liveChildren(child, clientId)) {
        _tombstone(row, child, row.clientId);
      }
    }
  }

  /// Devices that met later each sent a row for one title, of which an app
  /// keeps the newest: the older ones go with it, or a new device gets them.
  void _deleteEarlierPlaces(StoredRow? removed) {
    final manga = removed?.parentClientId;
    if (manga == null) return;
    for (final row in _store.liveChildren('histories', manga)) {
      if (row.updatedAt < removed!.updatedAt) {
        _tombstone(row, 'histories', row.clientId);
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
      // A finished entity keeps a cursor: null would mean not started.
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
    // The next sync starts after this. A fresh stamp, so it moves with the
    // clock even when nothing was stored.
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
