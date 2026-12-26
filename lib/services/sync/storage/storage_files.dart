// The files of a storage: their names, which alone tell what is new, what is
// in them, and the rows gathered for one.
part of 'storage_sync.dart';

const _changes = 'changes';

/// All its device knows, in place of its older files.
const _all = 'all';

/// The same, holding rows whose own files are gone: every device reads it.
const _kept = 'kept';

/// What the engine wrote of this device's own requests and is in no file yet.
const _note = 'storage:note:';

class _File {
  _File(
    this.name,
    this.device,
    this.number, {
    required this.partial,
    this.size = 0,
    this.modified,
  });

  static final _name = RegExp(
    r'^([0-9a-f]{16})-(\d{8})-(changes|all|kept)\.json\.gz(\.part)?$',
  );

  static String nameOf(String device, int number, String kind) =>
      '$device-${'$number'.padLeft(8, '0')}-$kind.json.gz';

  /// Null for a file that is not one of ours.
  static _File? of(StorageFile file) {
    final match = _name.firstMatch(file.name);
    if (match == null) return null;
    return _File(
      file.name,
      match[1]!,
      int.parse(match[2]!),
      partial: match[4] != null,
      size: file.size,
      modified: file.modified,
    );
  }

  final String name;
  final String device;
  final int number;

  /// Still under the name it is written with.
  final bool partial;
  final int size;
  final DateTime? modified;

  /// Stands for the files its device wrote before it.
  bool get all => routine || name.contains('-$_kept.');

  /// Holds nothing new for a device that read those.
  bool get routine => name.contains('-$_all.');

  bool isBefore(_File other) => switch ((modified, other.modified)) {
    (final a?, final b?) => !a.isAfter(b),
    _ => number <= other.number,
  };
}

/// Gzipped JSON: the writer's name, which files of the others it had read,
/// and sync requests.
class _Content {
  _Content({
    this.name = '',
    this.seen = const {},
    this.requests = const [],
    this.problem,
    this.newer = false,
  });

  static const version = 1;

  static Uint8List encode(
    String name,
    Map<String, int> seen,
    List<Map<String, dynamic>> requests,
  ) => Uint8List.fromList(
    gzip.encode(
      utf8.encode(
        jsonEncode({
          'version': version,
          'device': name,
          'seen': seen,
          'requests': requests,
        }),
      ),
    ),
  );

  factory _Content.decode(Uint8List bytes) {
    try {
      final json =
          jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>;
      final name = json['device'] as String;
      if ((json['version'] as int) > version) {
        return _Content(name: name, problem: 'newer', newer: true);
      }
      return _Content(
        name: name,
        seen: (json['seen'] as Map).cast<String, int>(),
        requests: [
          for (final request in json['requests'] as List)
            (request as Map).cast<String, dynamic>(),
        ],
      );
    } catch (error) {
      return _Content(problem: '$error');
    }
  }

  final String name;
  final Map<String, int> seen;
  final List<Map<String, dynamic>> requests;

  /// Why it can't be read.
  final String? problem;
  final bool newer;
}

/// Notes what the engine writes while [noting], in the same transaction.
class _Noting implements SyncStore {
  _Noting(this._inner);

  final SyncStore _inner;
  var noting = false;

  static const _noted = [...syncEntities, 'settings'];

  @override
  void put(StoredRow row) {
    _inner.put(row);
    if (noting && _noted.contains(row.entity)) {
      _inner.put(
        StoredRow(
          entity: '$_note${row.entity}',
          clientId: row.clientId,
          receivedAt: row.receivedAt,
          updatedAt: 0,
        ),
      );
    }
  }

  /// Entity and clientId of each row noted.
  List<(String, int)> noted() => [
    for (final entity in _noted)
      for (final row in _inner.changes(
        entity: '$_note$entity',
        deleted: false,
        after: 0,
        limit: 1 << 30,
      ))
        (entity, row.clientId),
  ];

  /// Inside a transaction.
  void clear(List<(String, int)> noted) {
    for (final (entity, clientId) in noted) {
      _inner.put(
        StoredRow(
          entity: '$_note$entity',
          clientId: clientId,
          receivedAt: 0,
          updatedAt: 0,
        ),
      );
    }
  }

  @override
  T transaction<T>(T Function() body) => _inner.transaction(body);

  @override
  StoredRow? get(String entity, int clientId) => _inner.get(entity, clientId);

  @override
  List<StoredRow> liveByNaturalKey(String entity, String naturalKey) =>
      _inner.liveByNaturalKey(entity, naturalKey);

  @override
  List<StoredRow> liveChildren(String entity, int parent) =>
      _inner.liveChildren(entity, parent);

  @override
  List<StoredRow> changes({
    String? entity,
    required bool deleted,
    required int after,
    required int limit,
  }) => _inner.changes(
    entity: entity,
    deleted: deleted,
    after: after,
    limit: limit,
  );

  @override
  int countChanges({
    String? entity,
    required bool deleted,
    required int after,
  }) => _inner.countChanges(entity: entity, deleted: deleted, after: after);
}

/// The rows a file is made of, as the engine holds them.
class _Rows {
  _Rows(this._store);

  final SyncStore _store;

  final _rows = {
    for (final entity in syncEntities) entity: <int, Map<String, dynamic>>{},
  };
  final _deleted = {for (final entity in syncEntities) entity: <int>{}};
  Map<String, dynamic>? _settings;

  /// Rows of one kind in a request, well within what an engine takes.
  static const _most = 2000;

  /// The row, and those it hangs on, which a reader may not have.
  void add(String entity, int clientId) {
    final stored = _store.get(entity, clientId);
    if (stored == null) return;
    if (entity == 'settings') {
      final held = jsonDecode(stored.data!) as Map<String, dynamic>;
      _settings = {'data': held['data'], 'updatedAt': stored.updatedAt};
      return;
    }
    if (stored.deleted) {
      _deleted[entity]!.add(clientId);
      return;
    }
    if (_rows[entity]!.containsKey(clientId)) return;
    final row = _rows[entity]![clientId] =
        jsonDecode(stored.data!) as Map<String, dynamic>;
    if (row['categoryClientIds'] case final List ids) {
      final canonical = {for (final id in ids.cast<int>()) _canonical(id)};
      row['categoryClientIds'] = [...canonical];
      for (final id in canonical) {
        add('categories', id);
      }
    }
    if (row['mangaClientId'] case final int title) add('manga', title);
    if (row['chapterClientId'] case final int chapter) {
      add('chapters', chapter);
    }
  }

  int _canonical(int category) =>
      _store.get('alias:categories', category)?.parentClientId ?? category;

  /// What an engine answered, which lists all it holds.
  void addResponse(Map<String, dynamic> response) {
    for (final entity in syncEntities) {
      for (final row in response[entity] as List) {
        final map = row as Map<String, dynamic>;
        _rows[entity]![map['clientId'] as int] = map;
      }
      _deleted[entity]!.addAll(
        ((response['tombstones'] as Map)[entity] as List).cast<int>(),
      );
    }
    if (response['settings'] case final Map settings) {
      _settings = settings.cast<String, dynamic>();
    }
  }

  /// In the order they depend on each other, deletions last.
  List<Map<String, dynamic>> requests() {
    Iterable<List<T>> slices<T>(List<T> all) sync* {
      for (var at = 0; at < all.length; at += _most) {
        yield all.sublist(at, min(at + _most, all.length));
      }
    }

    return [
      if (_settings case final settings?) {'settings': settings},
      for (final entity in syncEntities)
        for (final slice in slices([..._rows[entity]!.values])) {entity: slice},
      for (final entity in syncEntities)
        for (final slice in slices([..._deleted[entity]!]))
          {
            'deleted': {entity: slice},
          },
    ];
  }
}
