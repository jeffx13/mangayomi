// Field for field the sync server's request schema. A row keeps only the fields
// named here, so a device can store nothing else.
import 'dart:convert';

/// Thrown for a request the host refuses outright, answered with 400.
class SyncRequestInvalid implements Exception {
  SyncRequestInvalid(this.message);

  final String message;

  @override
  String toString() => 'SyncRequestInvalid: $message';
}

/// The paged entities, in the order they depend on each other.
const syncEntities = [
  'categories',
  'manga',
  'chapters',
  'tracks',
  'histories',
  'updates',
  // Hosts from before saved words leave the key out of their response, which
  // the device reads as not accepted.
  'words',
  // What was chosen for a title while watching it, one row a title; unknown
  // to older hosts, as words are.
  'picks',
  // As words: a host from before them leaves the key out.
  'readingDays',
];

/// Rows of one entity a request may carry, as on the sync server.
const maxRowsPerEntity = 5000;

const _maxSafeInteger = 9007199254740991;
const _maxCategoriesPerManga = 200;
const _maxGenres = 200;

/// Most the settings a device syncs may take as JSON.
const _maxSettingsLength = 1048576;

/// Far above any address in use: a link is how a source finds the manga again,
/// so it can never be cut.
const _maxLink = 65536;

/// A book reader's exact position in a chapter: a CFI and two numbers.
const _maxPosition = 4096;

/// A title's choices, as JSON.
const _maxPicks = 4096;

/// A chapter's highlights, notes and bookmarks, as JSON.
const _maxAnnotations = 262144;

// Each list is in the order of the app's enum of the same values.
const wireItemTypes = ['MANGA', 'ANIME', 'NOVEL'];
const wireStatuses = [
  'ONGOING',
  'COMPLETED',
  'CANCELED',
  'UNKNOWN',
  'ON_HIATUS',
  'PUBLISHING_FINISHED',
];
const wireTrackStatuses = [
  'READING',
  'COMPLETED',
  'ON_HOLD',
  'DROPPED',
  'PLAN_TO_READ',
  'RE_READING',
  'WATCHING',
  'PLAN_TO_WATCH',
  'RE_WATCHING',
];

enum _Kind {
  clientId,
  integer,
  number,
  boolean,
  text,
  itemType,
  status,
  trackStatus,
  texts,
  clientIds,
  webUrl,
}

/// What [fitSyncRow] does with a value over its field's limit.
enum _Fit {
  /// Nothing: the row cannot be sent. For values that identify something
  /// or hold a state, which a shorter value would change.
  refuse,

  /// Shortens it. For text that is only shown.
  clip,

  /// Leaves it out. For an optional address, such as a cover.
  drop,

  /// Leaves the field out of the row, which a device reads as unknown rather
  /// than empty, keeping its own value. For values that merge.
  omit,
}

class _Field {
  const _Field(
    this.name,
    this.kind, {
    this.required = false,
    this.nullable = true,
    this.max = 0,
    this.fit = _Fit.refuse,
  });

  final String name;
  final _Kind kind;
  final bool required;
  final bool nullable;

  /// Longest text, the longest entry of a list of texts, or most ids in a
  /// list of ids.
  final int max;

  final _Fit fit;

  bool fits(String text) =>
      text.length <= max &&
      (kind != _Kind.webUrl ||
          text.isEmpty ||
          RegExp(r'^https?://').hasMatch(text));
}

const _clientId = _Field(
  'clientId',
  _Kind.clientId,
  required: true,
  nullable: false,
);
const _mangaClientId = _Field(
  'mangaClientId',
  _Kind.clientId,
  required: true,
  nullable: false,
);
const _updatedAt = _Field(
  'updatedAt',
  _Kind.number,
  required: true,
  nullable: false,
);

/// What the device that wrote a place calls itself; older apps send none, and
/// older hosts and servers leave it out.
const _readOn = _Field('readOn', _Kind.text, max: 200, fit: _Fit.omit);
const _itemType = _Field(
  'itemType',
  _Kind.itemType,
  required: true,
  nullable: false,
);

const _fields = <String, List<_Field>>{
  'categories': [
    _clientId,
    _Field(
      'name',
      _Kind.text,
      required: true,
      nullable: false,
      max: 200,
      fit: _Fit.clip,
    ),
    _Field('forItemType', _Kind.itemType, required: true, nullable: false),
    _Field('pos', _Kind.integer),
    _Field('hide', _Kind.boolean, nullable: false),
    _Field('shouldUpdate', _Kind.boolean, nullable: false),
    _updatedAt,
  ],
  'manga': [
    _clientId,
    _Field('source', _Kind.text, max: 200),
    _Field('sourceId', _Kind.integer),
    _Field('link', _Kind.text, max: _maxLink),
    // A local title's path inside its folder, which each device names itself;
    // empty where the device has another title at the same path.
    _Field('localKey', _Kind.text, max: _maxLink, fit: _Fit.omit),
    _itemType,
    _Field('name', _Kind.text, max: 500, fit: _Fit.clip),
    _Field('imageUrl', _Kind.text, max: _maxLink, fit: _Fit.drop),
    _Field('description', _Kind.text, max: 10000, fit: _Fit.clip),
    _Field('author', _Kind.text, max: 500, fit: _Fit.clip),
    _Field('artist', _Kind.text, max: 500, fit: _Fit.clip),
    _Field('status', _Kind.status, nullable: false),
    _Field('genre', _Kind.texts, nullable: false, max: 100, fit: _Fit.clip),
    _Field('lang', _Kind.text, max: 20),
    _Field('lastUpdate', _Kind.number),
    _Field('favorite', _Kind.boolean, nullable: false),
    _Field('dateAdded', _Kind.number),
    _Field('lastRead', _Kind.number),
    _Field('isLocalArchive', _Kind.boolean, nullable: false),
    _Field('customCoverFromTracker', _Kind.text, max: _maxLink, fit: _Fit.drop),
    // Set by hand, and the source's word: older hosts leave them out.
    _Field('releasePlan', _Kind.text, max: 500, fit: _Fit.omit),
    _Field('trackerIds', _Kind.text, max: 500, fit: _Fit.omit),
    _Field('seasons', _Kind.text, max: 8000, fit: _Fit.omit),
    _Field(
      'categoryClientIds',
      _Kind.clientIds,
      nullable: false,
      max: _maxCategoriesPerManga,
      fit: _Fit.clip,
    ),
    _updatedAt,
  ],
  'chapters': [
    _clientId,
    _mangaClientId,
    _Field('name', _Kind.text, max: 500, fit: _Fit.clip),
    _Field('url', _Kind.text, max: _maxLink),
    _Field('scanlator', _Kind.text, max: 200, fit: _Fit.clip),
    _Field('dateUpload', _Kind.number),
    _Field('isFiller', _Kind.boolean, nullable: false),
    _Field('thumbnailUrl', _Kind.text, max: _maxLink, fit: _Fit.drop),
    _Field('description', _Kind.text, max: 5000, fit: _Fit.clip),
    _Field('downloadSize', _Kind.integer),
    _Field('duration', _Kind.integer),
    _Field('isRead', _Kind.boolean, nullable: false),
    _Field('isBookmarked', _Kind.boolean, nullable: false),
    _Field('lastPageRead', _Kind.text, max: 50),
    // Older hosts and servers leave these out, as any field they do not list.
    _Field('position', _Kind.text, max: _maxPosition, fit: _Fit.omit),
    _Field('annotations', _Kind.text, max: _maxAnnotations, fit: _Fit.omit),
    _Field('number', _Kind.number),
    _Field('isExtra', _Kind.boolean, nullable: false),
    // A local book's path, `Folder/Title/File.epub`: a device without the
    // file shows where it is, and another with it tells volumes apart.
    _Field('archivePath', _Kind.text, max: _maxLink, fit: _Fit.omit),
    _readOn,
    _updatedAt,
  ],
  'tracks': [
    _clientId,
    _mangaClientId,
    _Field('syncId', _Kind.integer),
    _Field('mediaId', _Kind.integer),
    _Field('libraryId', _Kind.integer),
    _Field('title', _Kind.text, max: 500, fit: _Fit.clip),
    _Field('lastChapterRead', _Kind.number),
    _Field('totalChapter', _Kind.integer),
    _Field('score', _Kind.number),
    _Field('status', _Kind.trackStatus, nullable: false),
    _Field('startedReadingDate', _Kind.number),
    _Field('finishedReadingDate', _Kind.number),
    _Field('trackingUrl', _Kind.webUrl, max: _maxLink, fit: _Fit.drop),
    _Field('unlisted', _Kind.boolean),
    _Field('season', _Kind.integer),
    _itemType,
    _updatedAt,
  ],
  'histories': [
    _clientId,
    _mangaClientId,
    _Field('chapterClientId', _Kind.clientId, required: true, nullable: false),
    _itemType,
    _Field('date', _Kind.number),
    _Field('readingTimeSeconds', _Kind.integer, nullable: false),
    _Field('offContinue', _Kind.boolean),
    _readOn,
    _updatedAt,
  ],
  'updates': [
    _clientId,
    _mangaClientId,
    _Field('chapterName', _Kind.text, max: 500, fit: _Fit.clip),
    _Field('date', _Kind.number),
    _updatedAt,
  ],
  'words': [
    _clientId,
    _Field(
      'word',
      _Kind.text,
      required: true,
      nullable: false,
      max: 500,
      fit: _Fit.clip,
    ),
    _Field('base', _Kind.text, max: 500, fit: _Fit.clip),
    _Field('lang', _Kind.text, max: 35, fit: _Fit.clip),
    _Field('reading', _Kind.text, max: 500, fit: _Fit.clip),
    _Field('meaning', _Kind.text, max: 4000, fit: _Fit.clip),
    _Field('dictionary', _Kind.text, max: 50, fit: _Fit.drop),
    _Field('note', _Kind.text, max: 4000, fit: _Fit.clip),
    _Field('sentence', _Kind.text, max: 2000, fit: _Fit.clip),
    _Field('bookTitle', _Kind.text, max: 500, fit: _Fit.clip),
    // Where Go to place opens: dropped rather than truncated.
    _Field('source', _Kind.text, max: 200, fit: _Fit.drop),
    _Field('link', _Kind.text, max: _maxLink, fit: _Fit.drop),
    _Field('chapterUrl', _Kind.text, max: _maxLink, fit: _Fit.drop),
    _Field('archivePath', _Kind.text, max: _maxLink, fit: _Fit.drop),
    _Field('cfi', _Kind.text, max: _maxPosition, fit: _Fit.drop),
    _Field('createdAt', _Kind.number),
    // Reviewing in the app, and the card Anki last got.
    _Field('due', _Kind.number),
    _Field('stability', _Kind.number),
    _Field('difficulty', _Kind.number),
    _Field('reviewedAt', _Kind.number),
    _Field('firstReviewedAt', _Kind.number),
    _Field('reviews', _Kind.integer),
    _Field('lapses', _Kind.integer),
    _Field('scheduledAt', _Kind.number),
    _Field('ankiSent', _Kind.text, max: 64, fit: _Fit.drop),
    _Field('ankiNote', _Kind.integer),
    _updatedAt,
  ],
  'picks': [
    _clientId,
    _mangaClientId,
    _Field('data', _Kind.text, required: true, nullable: false, max: _maxPicks),
    _updatedAt,
  ],
  // What one device read of a title on a day. Each row has one writer.
  'readingDays': [
    _clientId,
    _Field('day', _Kind.integer, required: true, nullable: false),
    _itemType,
    _Field('name', _Kind.text, max: 500, fit: _Fit.clip),
    _Field('source', _Kind.text, max: 200, fit: _Fit.drop),
    _Field('link', _Kind.text, max: _maxLink, fit: _Fit.drop),
    _Field('lang', _Kind.text, max: 20, fit: _Fit.drop),
    _Field('audio', _Kind.boolean, nullable: false),
    _Field('seconds', _Kind.integer, nullable: false),
    _Field('characters', _Kind.integer, nullable: false),
    _Field('words', _Kind.integer, nullable: false),
    _Field(
      'episodes',
      _Kind.texts,
      nullable: false,
      max: _maxLink,
      fit: _Fit.clip,
    ),
    _updatedAt,
  ],
};

/// A sync request once checked: only the known fields, every number where
/// a number belongs, and `updatedAt` a whole number of milliseconds.
class ValidSyncRequest {
  ValidSyncRequest({
    required this.since,
    required this.cursors,
    required this.rows,
    required this.deleted,
    required this.settings,
  });

  final int since;
  final Map<String, String?> cursors;

  /// Per entity, in [syncEntities] order.
  final Map<String, List<Map<String, dynamic>>> rows;
  final Map<String, List<int>> deleted;

  /// `{data, updatedAt}`, when the request carries settings.
  final Map<String, dynamic>? settings;
}

ValidSyncRequest validateSyncRequest(Object? raw) {
  final json = _object(raw);
  if (json == null) throw SyncRequestInvalid('the request is not an object');

  final since = json['since'];
  if (since != null && (since is! int || since < 0)) {
    throw SyncRequestInvalid('since');
  }

  final sessionToken = json['sessionToken'];
  if (sessionToken != null &&
      (sessionToken is! String || sessionToken.length > 500)) {
    throw SyncRequestInvalid('sessionToken');
  }

  final cursors = <String, String?>{};
  final rawCursors = json['cursors'];
  if (rawCursors != null) {
    if (rawCursors is! Map) throw SyncRequestInvalid('cursors');
    for (final MapEntry(:key, :value) in rawCursors.entries) {
      if (value != null && value is! String) {
        throw SyncRequestInvalid('cursors.$key');
      }
      cursors[key as String] = value as String?;
    }
  }

  final rows = <String, List<Map<String, dynamic>>>{};
  for (final entity in syncEntities) {
    final list = json[entity];
    if (list == null) {
      rows[entity] = const [];
      continue;
    }
    if (list is! List || list.length > maxRowsPerEntity) {
      throw SyncRequestInvalid(entity);
    }
    rows[entity] = [
      for (var i = 0; i < list.length; i++)
        _row(list[i], _fields[entity]!, '$entity[$i]'),
    ];
  }

  final deleted = <String, List<int>>{};
  final rawDeleted = json['deleted'];
  if (rawDeleted != null) {
    if (rawDeleted is! Map) throw SyncRequestInvalid('deleted');
    for (final entity in syncEntities) {
      final ids = rawDeleted[entity];
      if (ids == null) continue;
      if (ids is! List || ids.length > maxRowsPerEntity) {
        throw SyncRequestInvalid('deleted.$entity');
      }
      deleted[entity] = [
        for (final id in ids) _checkClientId(id, 'deleted.$entity'),
      ];
    }
  }

  Map<String, dynamic>? settings;
  final rawSettings = json['settings'];
  if (rawSettings != null) {
    final data = rawSettings is Map ? _object(rawSettings['data']) : null;
    final updatedAt = rawSettings is Map ? rawSettings['updatedAt'] : null;
    if (data == null ||
        updatedAt is! num ||
        !updatedAt.isFinite ||
        updatedAt.abs() > _maxSafeInteger ||
        jsonEncode(data).length > _maxSettingsLength) {
      throw SyncRequestInvalid('settings');
    }
    settings = {'data': data, 'updatedAt': updatedAt.toInt()};
  }

  return ValidSyncRequest(
    since: (since as int?) ?? 0,
    cursors: cursors,
    rows: rows,
    deleted: deleted,
    settings: settings,
  );
}

int _checkClientId(Object? value, String at) {
  if (value is int && value > 0 && value <= _maxSafeInteger) return value;
  throw SyncRequestInvalid(at);
}

/// [value] as a JSON object, or null when it is not one.
Map<String, dynamic>? _object(Object? value) {
  if (value is! Map || value.keys.any((key) => key is! String)) return null;
  return value is Map<String, dynamic>
      ? value
      : Map<String, dynamic>.from(value);
}

Map<String, dynamic> _row(Object? value, List<_Field> fields, String at) {
  final raw = _object(value);
  if (raw == null) throw SyncRequestInvalid(at);
  final row = <String, dynamic>{};
  for (final field in fields) {
    final where = '$at.${field.name}';
    if (!raw.containsKey(field.name)) {
      if (field.required) throw SyncRequestInvalid(where);
      continue;
    }
    final value = raw[field.name];
    if (value == null) {
      if (!field.nullable) throw SyncRequestInvalid(where);
      row[field.name] = null;
      continue;
    }
    row[field.name] = _value(value, field, where);
  }
  return row;
}

Object _value(Object value, _Field field, String at) {
  final fits = field.fits;
  switch (field.kind) {
    case _Kind.clientId:
      return _checkClientId(value, at);
    case _Kind.integer:
      if (value is int && value.abs() <= _maxSafeInteger) return value;
    case _Kind.number:
      if (value is num && value.isFinite) {
        if (field.name != 'updatedAt') return value;
        // Milliseconds, never fractions of them.
        if (value.abs() <= _maxSafeInteger) return value.toInt();
      }
    case _Kind.boolean:
      if (value is bool) return value;
    case _Kind.text:
      if (value is String && fits(value)) return value;
    case _Kind.webUrl:
      if (value is String && fits(value)) return value;
    case _Kind.itemType:
      if (wireItemTypes.contains(value)) return value;
    case _Kind.status:
      if (wireStatuses.contains(value)) return value;
    case _Kind.trackStatus:
      if (wireTrackStatuses.contains(value)) return value;
    case _Kind.texts:
      if (value is List &&
          value.length <= _maxGenres &&
          value.every((e) => e is String && fits(e))) {
        return List<String>.from(value);
      }
    case _Kind.clientIds:
      if (value is List && value.length <= field.max) {
        return [for (final id in value) _checkClientId(id, at)];
      }
  }
  throw SyncRequestInvalid(at);
}

/// Shown text is shortened, an optional address left out. What can't change (a
/// link) leaves `row` null and names the field in `tooLong`.
({Map<String, dynamic>? row, String? tooLong}) fitSyncRow(
  String entity,
  Map<String, dynamic> row,
) {
  final fields = _fields[entity];
  if (fields == null) throw ArgumentError.value(entity, 'entity');
  Map<String, dynamic>? fitted;
  Map<String, dynamic> edit() => fitted ??= Map.of(row);
  for (final field in fields) {
    final value = row[field.name];
    switch ((field.kind, value)) {
      case (_Kind.text || _Kind.webUrl, final String text)
          when !field.fits(text):
        switch (field.fit) {
          case _Fit.refuse:
            return (row: null, tooLong: field.name);
          case _Fit.clip:
            edit()[field.name] = _clip(text, field.max);
          case _Fit.drop:
            edit()[field.name] = null;
          case _Fit.omit:
            edit().remove(field.name);
        }
      case (_Kind.texts, final List texts)
          when texts.length > _maxGenres ||
              texts.any((e) => e is String && e.length > field.max):
        edit()[field.name] = [
          for (final e in texts.take(_maxGenres))
            e is String ? _clip(e, field.max) : e,
        ];
      case (_Kind.clientIds, final List ids) when ids.length > field.max:
        edit()[field.name] = ids.sublist(0, field.max);
      default:
    }
  }
  return (row: fitted ?? row, tooLong: null);
}

/// [text] cut to [max] code units, never between the two halves of a
/// character outside the basic plane.
String _clip(String text, int max) {
  if (text.length <= max) return text;
  var end = max;
  final last = text.codeUnitAt(end - 1);
  if (last >= 0xD800 && last <= 0xDBFF) end -= 1;
  return text.substring(0, end);
}
