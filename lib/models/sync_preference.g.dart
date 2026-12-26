// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_preference.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetSyncPreferenceCollection on Isar {
  IsarCollection<SyncPreference> get syncPreferences => this.collection();
}

const SyncPreferenceSchema = CollectionSchema(
  name: r'Sync Preference',
  id: 2788277548653279925,
  properties: {
    r'autoSyncFrequency': PropertySchema(
      id: 0,
      name: r'autoSyncFrequency',
      type: IsarType.long,
    ),
    r'backupCopiedAt': PropertySchema(
      id: 1,
      name: r'backupCopiedAt',
      type: IsarType.long,
    ),
    r'backupCopiedSize': PropertySchema(
      id: 2,
      name: r'backupCopiedSize',
      type: IsarType.long,
    ),
    r'backupLimit': PropertySchema(
      id: 3,
      name: r'backupLimit',
      type: IsarType.long,
    ),
    r'booksToo': PropertySchema(id: 4, name: r'booksToo', type: IsarType.bool),
    r'booksWifiOnly': PropertySchema(
      id: 5,
      name: r'booksWifiOnly',
      type: IsarType.bool,
    ),
    r'copiedBackup': PropertySchema(
      id: 6,
      name: r'copiedBackup',
      type: IsarType.string,
    ),
    r'copyBackups': PropertySchema(
      id: 7,
      name: r'copyBackups',
      type: IsarType.bool,
    ),
    r'daysSince': PropertySchema(
      id: 8,
      name: r'daysSince',
      type: IsarType.long,
    ),
    r'failingSince': PropertySchema(
      id: 9,
      name: r'failingSince',
      type: IsarType.long,
    ),
    r'failure': PropertySchema(id: 10, name: r'failure', type: IsarType.string),
    r'hostAddresses': PropertySchema(
      id: 11,
      name: r'hostAddresses',
      type: IsarType.stringList,
    ),
    r'hostEnabled': PropertySchema(
      id: 12,
      name: r'hostEnabled',
      type: IsarType.bool,
    ),
    r'hostFingerprint': PropertySchema(
      id: 13,
      name: r'hostFingerprint',
      type: IsarType.string,
    ),
    r'hostKeepsNoBackups': PropertySchema(
      id: 14,
      name: r'hostKeepsNoBackups',
      type: IsarType.bool,
    ),
    r'hostName': PropertySchema(
      id: 15,
      name: r'hostName',
      type: IsarType.string,
    ),
    r'lastSync': PropertySchema(id: 16, name: r'lastSync', type: IsarType.long),
    r'picksSince': PropertySchema(
      id: 17,
      name: r'picksSince',
      type: IsarType.long,
    ),
    r'restoredAt': PropertySchema(
      id: 18,
      name: r'restoredAt',
      type: IsarType.long,
    ),
    r'rowsSince': PropertySchema(
      id: 19,
      name: r'rowsSince',
      type: IsarType.long,
    ),
    r'server': PropertySchema(id: 20, name: r'server', type: IsarType.string),
    r'since': PropertySchema(id: 21, name: r'since', type: IsarType.long),
    r'storage': PropertySchema(id: 22, name: r'storage', type: IsarType.string),
    r'syncOn': PropertySchema(id: 23, name: r'syncOn', type: IsarType.bool),
    r'uploadedFrom': PropertySchema(
      id: 24,
      name: r'uploadedFrom',
      type: IsarType.long,
    ),
    r'wordsSince': PropertySchema(
      id: 25,
      name: r'wordsSince',
      type: IsarType.long,
    ),
  },

  estimateSize: _syncPreferenceEstimateSize,
  serialize: _syncPreferenceSerialize,
  deserialize: _syncPreferenceDeserialize,
  deserializeProp: _syncPreferenceDeserializeProp,
  idName: r'syncId',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _syncPreferenceGetId,
  getLinks: _syncPreferenceGetLinks,
  attach: _syncPreferenceAttach,
  version: '3.4.1',
);

int _syncPreferenceEstimateSize(
  SyncPreference object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.copiedBackup;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.failure;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final list = object.hostAddresses;
    if (list != null) {
      bytesCount += 3 + list.length * 3;
      {
        for (var i = 0; i < list.length; i++) {
          final value = list[i];
          bytesCount += value.length * 3;
        }
      }
    }
  }
  {
    final value = object.hostFingerprint;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.hostName;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.server;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.storage;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _syncPreferenceSerialize(
  SyncPreference object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.autoSyncFrequency);
  writer.writeLong(offsets[1], object.backupCopiedAt);
  writer.writeLong(offsets[2], object.backupCopiedSize);
  writer.writeLong(offsets[3], object.backupLimit);
  writer.writeBool(offsets[4], object.booksToo);
  writer.writeBool(offsets[5], object.booksWifiOnly);
  writer.writeString(offsets[6], object.copiedBackup);
  writer.writeBool(offsets[7], object.copyBackups);
  writer.writeLong(offsets[8], object.daysSince);
  writer.writeLong(offsets[9], object.failingSince);
  writer.writeString(offsets[10], object.failure);
  writer.writeStringList(offsets[11], object.hostAddresses);
  writer.writeBool(offsets[12], object.hostEnabled);
  writer.writeString(offsets[13], object.hostFingerprint);
  writer.writeBool(offsets[14], object.hostKeepsNoBackups);
  writer.writeString(offsets[15], object.hostName);
  writer.writeLong(offsets[16], object.lastSync);
  writer.writeLong(offsets[17], object.picksSince);
  writer.writeLong(offsets[18], object.restoredAt);
  writer.writeLong(offsets[19], object.rowsSince);
  writer.writeString(offsets[20], object.server);
  writer.writeLong(offsets[21], object.since);
  writer.writeString(offsets[22], object.storage);
  writer.writeBool(offsets[23], object.syncOn);
  writer.writeLong(offsets[24], object.uploadedFrom);
  writer.writeLong(offsets[25], object.wordsSince);
}

SyncPreference _syncPreferenceDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = SyncPreference(
    autoSyncFrequency: reader.readLongOrNull(offsets[0]) ?? 0,
    copyBackups: reader.readBoolOrNull(offsets[7]),
    hostAddresses: reader.readStringList(offsets[11]),
    hostEnabled: reader.readBoolOrNull(offsets[12]) ?? false,
    hostFingerprint: reader.readStringOrNull(offsets[13]),
    hostName: reader.readStringOrNull(offsets[15]),
    lastSync: reader.readLongOrNull(offsets[16]),
    server: reader.readStringOrNull(offsets[20]),
    since: reader.readLongOrNull(offsets[21]),
    storage: reader.readStringOrNull(offsets[22]),
    syncId: id,
    syncOn: reader.readBoolOrNull(offsets[23]) ?? false,
  );
  object.backupCopiedAt = reader.readLongOrNull(offsets[1]);
  object.backupCopiedSize = reader.readLongOrNull(offsets[2]);
  object.backupLimit = reader.readLongOrNull(offsets[3]);
  object.booksToo = reader.readBoolOrNull(offsets[4]);
  object.booksWifiOnly = reader.readBoolOrNull(offsets[5]);
  object.copiedBackup = reader.readStringOrNull(offsets[6]);
  object.daysSince = reader.readLongOrNull(offsets[8]);
  object.failingSince = reader.readLongOrNull(offsets[9]);
  object.failure = reader.readStringOrNull(offsets[10]);
  object.hostKeepsNoBackups = reader.readBoolOrNull(offsets[14]);
  object.picksSince = reader.readLongOrNull(offsets[17]);
  object.restoredAt = reader.readLongOrNull(offsets[18]);
  object.rowsSince = reader.readLongOrNull(offsets[19]);
  object.uploadedFrom = reader.readLongOrNull(offsets[24]);
  object.wordsSince = reader.readLongOrNull(offsets[25]);
  return object;
}

P _syncPreferenceDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 1:
      return (reader.readLongOrNull(offset)) as P;
    case 2:
      return (reader.readLongOrNull(offset)) as P;
    case 3:
      return (reader.readLongOrNull(offset)) as P;
    case 4:
      return (reader.readBoolOrNull(offset)) as P;
    case 5:
      return (reader.readBoolOrNull(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readBoolOrNull(offset)) as P;
    case 8:
      return (reader.readLongOrNull(offset)) as P;
    case 9:
      return (reader.readLongOrNull(offset)) as P;
    case 10:
      return (reader.readStringOrNull(offset)) as P;
    case 11:
      return (reader.readStringList(offset)) as P;
    case 12:
      return (reader.readBoolOrNull(offset) ?? false) as P;
    case 13:
      return (reader.readStringOrNull(offset)) as P;
    case 14:
      return (reader.readBoolOrNull(offset)) as P;
    case 15:
      return (reader.readStringOrNull(offset)) as P;
    case 16:
      return (reader.readLongOrNull(offset)) as P;
    case 17:
      return (reader.readLongOrNull(offset)) as P;
    case 18:
      return (reader.readLongOrNull(offset)) as P;
    case 19:
      return (reader.readLongOrNull(offset)) as P;
    case 20:
      return (reader.readStringOrNull(offset)) as P;
    case 21:
      return (reader.readLongOrNull(offset)) as P;
    case 22:
      return (reader.readStringOrNull(offset)) as P;
    case 23:
      return (reader.readBoolOrNull(offset) ?? false) as P;
    case 24:
      return (reader.readLongOrNull(offset)) as P;
    case 25:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _syncPreferenceGetId(SyncPreference object) {
  return object.syncId ?? Isar.autoIncrement;
}

List<IsarLinkBase<dynamic>> _syncPreferenceGetLinks(SyncPreference object) {
  return [];
}

void _syncPreferenceAttach(
  IsarCollection<dynamic> col,
  Id id,
  SyncPreference object,
) {
  object.syncId = id;
}

extension SyncPreferenceQueryWhereSort
    on QueryBuilder<SyncPreference, SyncPreference, QWhere> {
  QueryBuilder<SyncPreference, SyncPreference, QAfterWhere> anySyncId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension SyncPreferenceQueryWhere
    on QueryBuilder<SyncPreference, SyncPreference, QWhereClause> {
  QueryBuilder<SyncPreference, SyncPreference, QAfterWhereClause> syncIdEqualTo(
    Id syncId,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: syncId, upper: syncId),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterWhereClause>
  syncIdNotEqualTo(Id syncId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: syncId, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: syncId, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: syncId, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: syncId, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterWhereClause>
  syncIdGreaterThan(Id syncId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: syncId, includeLower: include),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterWhereClause>
  syncIdLessThan(Id syncId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: syncId, includeUpper: include),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterWhereClause> syncIdBetween(
    Id lowerSyncId,
    Id upperSyncId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerSyncId,
          includeLower: includeLower,
          upper: upperSyncId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SyncPreferenceQueryFilter
    on QueryBuilder<SyncPreference, SyncPreference, QFilterCondition> {
  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  autoSyncFrequencyEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'autoSyncFrequency', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  autoSyncFrequencyGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'autoSyncFrequency',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  autoSyncFrequencyLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'autoSyncFrequency',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  autoSyncFrequencyBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'autoSyncFrequency',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'backupCopiedAt'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'backupCopiedAt'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedAtEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'backupCopiedAt', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedAtGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'backupCopiedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedAtLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'backupCopiedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedAtBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'backupCopiedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedSizeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'backupCopiedSize'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedSizeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'backupCopiedSize'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedSizeEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'backupCopiedSize', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedSizeGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'backupCopiedSize',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedSizeLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'backupCopiedSize',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupCopiedSizeBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'backupCopiedSize',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupLimitIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'backupLimit'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupLimitIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'backupLimit'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupLimitEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'backupLimit', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupLimitGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'backupLimit',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupLimitLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'backupLimit',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  backupLimitBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'backupLimit',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  booksTooIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'booksToo'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  booksTooIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'booksToo'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  booksTooEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'booksToo', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  booksWifiOnlyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'booksWifiOnly'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  booksWifiOnlyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'booksWifiOnly'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  booksWifiOnlyEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'booksWifiOnly', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'copiedBackup'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'copiedBackup'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'copiedBackup',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'copiedBackup',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'copiedBackup',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'copiedBackup',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'copiedBackup',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'copiedBackup',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'copiedBackup',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'copiedBackup',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'copiedBackup', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copiedBackupIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'copiedBackup', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copyBackupsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'copyBackups'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copyBackupsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'copyBackups'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  copyBackupsEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'copyBackups', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  daysSinceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'daysSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  daysSinceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'daysSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  daysSinceEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'daysSince', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  daysSinceGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'daysSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  daysSinceLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'daysSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  daysSinceBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'daysSince',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failingSinceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'failingSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failingSinceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'failingSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failingSinceEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'failingSince', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failingSinceGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'failingSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failingSinceLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'failingSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failingSinceBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'failingSince',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'failure'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'failure'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'failure',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'failure',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'failure',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'failure',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'failure',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'failure',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'failure',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'failure',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'failure', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  failureIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'failure', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'hostAddresses'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'hostAddresses'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'hostAddresses',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'hostAddresses',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'hostAddresses',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'hostAddresses',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'hostAddresses',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'hostAddresses',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'hostAddresses',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'hostAddresses',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hostAddresses', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'hostAddresses', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'hostAddresses', length, true, length, true);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'hostAddresses', 0, true, 0, true);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'hostAddresses', 0, false, 999999, true);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesLengthLessThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'hostAddresses', 0, true, length, include);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesLengthGreaterThan(int length, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'hostAddresses', length, include, 999999, true);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostAddressesLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(
        r'hostAddresses',
        lower,
        includeLower,
        upper,
        includeUpper,
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hostEnabled', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'hostFingerprint'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'hostFingerprint'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'hostFingerprint',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'hostFingerprint',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'hostFingerprint',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'hostFingerprint',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'hostFingerprint',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'hostFingerprint',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'hostFingerprint',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'hostFingerprint',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hostFingerprint', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostFingerprintIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'hostFingerprint', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostKeepsNoBackupsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'hostKeepsNoBackups'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostKeepsNoBackupsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'hostKeepsNoBackups'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostKeepsNoBackupsEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hostKeepsNoBackups', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'hostName'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'hostName'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'hostName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'hostName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'hostName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'hostName',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'hostName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'hostName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'hostName',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'hostName',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'hostName', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  hostNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'hostName', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  lastSyncIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lastSync'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  lastSyncIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lastSync'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  lastSyncEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lastSync', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  lastSyncGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lastSync',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  lastSyncLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lastSync',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  lastSyncBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastSync',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  picksSinceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'picksSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  picksSinceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'picksSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  picksSinceEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'picksSince', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  picksSinceGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'picksSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  picksSinceLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'picksSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  picksSinceBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'picksSince',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  restoredAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'restoredAt'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  restoredAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'restoredAt'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  restoredAtEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'restoredAt', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  restoredAtGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'restoredAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  restoredAtLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'restoredAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  restoredAtBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'restoredAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  rowsSinceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'rowsSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  rowsSinceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'rowsSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  rowsSinceEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rowsSince', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  rowsSinceGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'rowsSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  rowsSinceLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'rowsSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  rowsSinceBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rowsSince',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'server'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'server'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'server',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'server',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'server',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'server',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'server',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'server',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'server',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'server',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'server', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  serverIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'server', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  sinceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'since'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  sinceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'since'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  sinceEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'since', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  sinceGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'since',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  sinceLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'since',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  sinceBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'since',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'storage'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'storage'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'storage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'storage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'storage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'storage',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'storage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'storage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'storage',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'storage',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'storage', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  storageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'storage', value: ''),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  syncIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'syncId'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  syncIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'syncId'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  syncIdEqualTo(Id? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'syncId', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  syncIdGreaterThan(Id? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'syncId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  syncIdLessThan(Id? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'syncId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  syncIdBetween(
    Id? lower,
    Id? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'syncId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  syncOnEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'syncOn', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  uploadedFromIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'uploadedFrom'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  uploadedFromIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'uploadedFrom'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  uploadedFromEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'uploadedFrom', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  uploadedFromGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'uploadedFrom',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  uploadedFromLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'uploadedFrom',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  uploadedFromBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'uploadedFrom',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  wordsSinceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'wordsSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  wordsSinceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'wordsSince'),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  wordsSinceEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'wordsSince', value: value),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  wordsSinceGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'wordsSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  wordsSinceLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'wordsSince',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterFilterCondition>
  wordsSinceBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'wordsSince',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SyncPreferenceQueryObject
    on QueryBuilder<SyncPreference, SyncPreference, QFilterCondition> {}

extension SyncPreferenceQueryLinks
    on QueryBuilder<SyncPreference, SyncPreference, QFilterCondition> {}

extension SyncPreferenceQuerySortBy
    on QueryBuilder<SyncPreference, SyncPreference, QSortBy> {
  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByAutoSyncFrequency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autoSyncFrequency', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByAutoSyncFrequencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autoSyncFrequency', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByBackupCopiedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupCopiedAt', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByBackupCopiedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupCopiedAt', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByBackupCopiedSize() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupCopiedSize', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByBackupCopiedSizeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupCopiedSize', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByBackupLimit() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupLimit', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByBackupLimitDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupLimit', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortByBooksToo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'booksToo', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByBooksTooDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'booksToo', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByBooksWifiOnly() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'booksWifiOnly', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByBooksWifiOnlyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'booksWifiOnly', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByCopiedBackup() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'copiedBackup', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByCopiedBackupDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'copiedBackup', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByCopyBackups() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'copyBackups', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByCopyBackupsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'copyBackups', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortByDaysSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'daysSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByDaysSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'daysSince', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByFailingSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failingSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByFailingSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failingSince', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortByFailure() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failure', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByFailureDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failure', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByHostEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostEnabled', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByHostEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostEnabled', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByHostFingerprint() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostFingerprint', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByHostFingerprintDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostFingerprint', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByHostKeepsNoBackups() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostKeepsNoBackups', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByHostKeepsNoBackupsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostKeepsNoBackups', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortByHostName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostName', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByHostNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostName', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortByLastSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSync', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByLastSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSync', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByPicksSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'picksSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByPicksSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'picksSince', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByRestoredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restoredAt', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByRestoredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restoredAt', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortByRowsSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowsSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByRowsSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowsSince', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortByServer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'server', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByServerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'server', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortBySince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'since', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortBySinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'since', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortByStorage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storage', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByStorageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storage', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> sortBySyncOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncOn', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortBySyncOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncOn', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByUploadedFrom() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadedFrom', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByUploadedFromDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadedFrom', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByWordsSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wordsSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  sortByWordsSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wordsSince', Sort.desc);
    });
  }
}

extension SyncPreferenceQuerySortThenBy
    on QueryBuilder<SyncPreference, SyncPreference, QSortThenBy> {
  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByAutoSyncFrequency() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autoSyncFrequency', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByAutoSyncFrequencyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'autoSyncFrequency', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByBackupCopiedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupCopiedAt', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByBackupCopiedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupCopiedAt', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByBackupCopiedSize() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupCopiedSize', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByBackupCopiedSizeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupCopiedSize', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByBackupLimit() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupLimit', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByBackupLimitDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'backupLimit', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenByBooksToo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'booksToo', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByBooksTooDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'booksToo', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByBooksWifiOnly() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'booksWifiOnly', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByBooksWifiOnlyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'booksWifiOnly', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByCopiedBackup() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'copiedBackup', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByCopiedBackupDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'copiedBackup', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByCopyBackups() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'copyBackups', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByCopyBackupsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'copyBackups', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenByDaysSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'daysSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByDaysSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'daysSince', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByFailingSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failingSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByFailingSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failingSince', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenByFailure() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failure', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByFailureDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failure', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByHostEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostEnabled', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByHostEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostEnabled', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByHostFingerprint() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostFingerprint', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByHostFingerprintDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostFingerprint', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByHostKeepsNoBackups() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostKeepsNoBackups', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByHostKeepsNoBackupsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostKeepsNoBackups', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenByHostName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostName', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByHostNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'hostName', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenByLastSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSync', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByLastSyncDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastSync', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByPicksSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'picksSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByPicksSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'picksSince', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByRestoredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restoredAt', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByRestoredAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'restoredAt', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenByRowsSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowsSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByRowsSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rowsSince', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenByServer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'server', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByServerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'server', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenBySince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'since', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenBySinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'since', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenByStorage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storage', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByStorageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'storage', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenBySyncId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncId', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenBySyncIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncId', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy> thenBySyncOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncOn', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenBySyncOnDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'syncOn', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByUploadedFrom() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadedFrom', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByUploadedFromDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'uploadedFrom', Sort.desc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByWordsSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wordsSince', Sort.asc);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QAfterSortBy>
  thenByWordsSinceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'wordsSince', Sort.desc);
    });
  }
}

extension SyncPreferenceQueryWhereDistinct
    on QueryBuilder<SyncPreference, SyncPreference, QDistinct> {
  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByAutoSyncFrequency() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'autoSyncFrequency');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByBackupCopiedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'backupCopiedAt');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByBackupCopiedSize() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'backupCopiedSize');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByBackupLimit() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'backupLimit');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct> distinctByBooksToo() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'booksToo');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByBooksWifiOnly() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'booksWifiOnly');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByCopiedBackup({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'copiedBackup', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByCopyBackups() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'copyBackups');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByDaysSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'daysSince');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByFailingSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'failingSince');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct> distinctByFailure({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'failure', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByHostAddresses() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hostAddresses');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByHostEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hostEnabled');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByHostFingerprint({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(
        r'hostFingerprint',
        caseSensitive: caseSensitive,
      );
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByHostKeepsNoBackups() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hostKeepsNoBackups');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct> distinctByHostName({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'hostName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct> distinctByLastSync() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastSync');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByPicksSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'picksSince');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByRestoredAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'restoredAt');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByRowsSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rowsSince');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct> distinctByServer({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'server', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct> distinctBySince() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'since');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct> distinctByStorage({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'storage', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct> distinctBySyncOn() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'syncOn');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByUploadedFrom() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'uploadedFrom');
    });
  }

  QueryBuilder<SyncPreference, SyncPreference, QDistinct>
  distinctByWordsSince() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'wordsSince');
    });
  }
}

extension SyncPreferenceQueryProperty
    on QueryBuilder<SyncPreference, SyncPreference, QQueryProperty> {
  QueryBuilder<SyncPreference, int, QQueryOperations> syncIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncId');
    });
  }

  QueryBuilder<SyncPreference, int, QQueryOperations>
  autoSyncFrequencyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'autoSyncFrequency');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations>
  backupCopiedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'backupCopiedAt');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations>
  backupCopiedSizeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'backupCopiedSize');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> backupLimitProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'backupLimit');
    });
  }

  QueryBuilder<SyncPreference, bool?, QQueryOperations> booksTooProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'booksToo');
    });
  }

  QueryBuilder<SyncPreference, bool?, QQueryOperations>
  booksWifiOnlyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'booksWifiOnly');
    });
  }

  QueryBuilder<SyncPreference, String?, QQueryOperations>
  copiedBackupProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'copiedBackup');
    });
  }

  QueryBuilder<SyncPreference, bool?, QQueryOperations> copyBackupsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'copyBackups');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> daysSinceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'daysSince');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> failingSinceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'failingSince');
    });
  }

  QueryBuilder<SyncPreference, String?, QQueryOperations> failureProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'failure');
    });
  }

  QueryBuilder<SyncPreference, List<String>?, QQueryOperations>
  hostAddressesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hostAddresses');
    });
  }

  QueryBuilder<SyncPreference, bool, QQueryOperations> hostEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hostEnabled');
    });
  }

  QueryBuilder<SyncPreference, String?, QQueryOperations>
  hostFingerprintProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hostFingerprint');
    });
  }

  QueryBuilder<SyncPreference, bool?, QQueryOperations>
  hostKeepsNoBackupsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hostKeepsNoBackups');
    });
  }

  QueryBuilder<SyncPreference, String?, QQueryOperations> hostNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'hostName');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> lastSyncProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastSync');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> picksSinceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'picksSince');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> restoredAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'restoredAt');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> rowsSinceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rowsSince');
    });
  }

  QueryBuilder<SyncPreference, String?, QQueryOperations> serverProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'server');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> sinceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'since');
    });
  }

  QueryBuilder<SyncPreference, String?, QQueryOperations> storageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'storage');
    });
  }

  QueryBuilder<SyncPreference, bool, QQueryOperations> syncOnProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'syncOn');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> uploadedFromProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'uploadedFrom');
    });
  }

  QueryBuilder<SyncPreference, int?, QQueryOperations> wordsSinceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'wordsSince');
    });
  }
}
