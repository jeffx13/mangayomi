// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'download.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetDownloadCollection on Isar {
  IsarCollection<Download> get downloads => this.collection();
}

const DownloadSchema = CollectionSchema(
  name: r'Download',
  id: 5905484153212786579,
  properties: {
    r'byItself': PropertySchema(id: 0, name: r'byItself', type: IsarType.bool),
    r'commentsMissing': PropertySchema(
      id: 1,
      name: r'commentsMissing',
      type: IsarType.bool,
    ),
    r'error': PropertySchema(id: 2, name: r'error', type: IsarType.string),
    r'failed': PropertySchema(id: 3, name: r'failed', type: IsarType.long),
    r'isDownload': PropertySchema(
      id: 4,
      name: r'isDownload',
      type: IsarType.bool,
    ),
    r'isStartDownload': PropertySchema(
      id: 5,
      name: r'isStartDownload',
      type: IsarType.bool,
    ),
    r'namedById': PropertySchema(
      id: 6,
      name: r'namedById',
      type: IsarType.bool,
    ),
    r'subtitlesMissing': PropertySchema(
      id: 7,
      name: r'subtitlesMissing',
      type: IsarType.bool,
    ),
    r'succeeded': PropertySchema(
      id: 8,
      name: r'succeeded',
      type: IsarType.long,
    ),
    r'total': PropertySchema(id: 9, name: r'total', type: IsarType.long),
  },

  estimateSize: _downloadEstimateSize,
  serialize: _downloadSerialize,
  deserialize: _downloadDeserialize,
  deserializeProp: _downloadDeserializeProp,
  idName: r'id',
  indexes: {
    r'isDownload': IndexSchema(
      id: 4131428251817365704,
      name: r'isDownload',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'isDownload',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {
    r'chapter': LinkSchema(
      id: -5548652258422470046,
      name: r'chapter',
      target: r'Chapter',
      single: true,
    ),
  },
  embeddedSchemas: {},

  getId: _downloadGetId,
  getLinks: _downloadGetLinks,
  attach: _downloadAttach,
  version: '3.4.1',
);

int _downloadEstimateSize(
  Download object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.error;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _downloadSerialize(
  Download object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.byItself);
  writer.writeBool(offsets[1], object.commentsMissing);
  writer.writeString(offsets[2], object.error);
  writer.writeLong(offsets[3], object.failed);
  writer.writeBool(offsets[4], object.isDownload);
  writer.writeBool(offsets[5], object.isStartDownload);
  writer.writeBool(offsets[6], object.namedById);
  writer.writeBool(offsets[7], object.subtitlesMissing);
  writer.writeLong(offsets[8], object.succeeded);
  writer.writeLong(offsets[9], object.total);
}

Download _downloadDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = Download(
    failed: reader.readLongOrNull(offsets[3]),
    id: id,
    isDownload: reader.readBoolOrNull(offsets[4]),
    isStartDownload: reader.readBoolOrNull(offsets[5]),
    succeeded: reader.readLongOrNull(offsets[8]),
    total: reader.readLongOrNull(offsets[9]),
  );
  object.byItself = reader.readBoolOrNull(offsets[0]);
  object.commentsMissing = reader.readBoolOrNull(offsets[1]);
  object.error = reader.readStringOrNull(offsets[2]);
  object.namedById = reader.readBoolOrNull(offsets[6]);
  object.subtitlesMissing = reader.readBoolOrNull(offsets[7]);
  return object;
}

P _downloadDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBoolOrNull(offset)) as P;
    case 1:
      return (reader.readBoolOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readLongOrNull(offset)) as P;
    case 4:
      return (reader.readBoolOrNull(offset)) as P;
    case 5:
      return (reader.readBoolOrNull(offset)) as P;
    case 6:
      return (reader.readBoolOrNull(offset)) as P;
    case 7:
      return (reader.readBoolOrNull(offset)) as P;
    case 8:
      return (reader.readLongOrNull(offset)) as P;
    case 9:
      return (reader.readLongOrNull(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _downloadGetId(Download object) {
  return object.id ?? Isar.autoIncrement;
}

List<IsarLinkBase<dynamic>> _downloadGetLinks(Download object) {
  return [object.chapter];
}

void _downloadAttach(IsarCollection<dynamic> col, Id id, Download object) {
  object.id = id;
  object.chapter.attach(col, col.isar.collection<Chapter>(), r'chapter', id);
}

extension DownloadQueryWhereSort on QueryBuilder<Download, Download, QWhere> {
  QueryBuilder<Download, Download, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<Download, Download, QAfterWhere> anyIsDownload() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'isDownload'),
      );
    });
  }
}

extension DownloadQueryWhere on QueryBuilder<Download, Download, QWhereClause> {
  QueryBuilder<Download, Download, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<Download, Download, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<Download, Download, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterWhereClause> isDownloadIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'isDownload', value: [null]),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterWhereClause> isDownloadIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'isDownload',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterWhereClause> isDownloadEqualTo(
    bool? isDownload,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'isDownload', value: [isDownload]),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterWhereClause> isDownloadNotEqualTo(
    bool? isDownload,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'isDownload',
                lower: [],
                upper: [isDownload],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'isDownload',
                lower: [isDownload],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'isDownload',
                lower: [isDownload],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'isDownload',
                lower: [],
                upper: [isDownload],
                includeUpper: false,
              ),
            );
      }
    });
  }
}

extension DownloadQueryFilter
    on QueryBuilder<Download, Download, QFilterCondition> {
  QueryBuilder<Download, Download, QAfterFilterCondition> byItselfIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'byItself'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> byItselfIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'byItself'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> byItselfEqualTo(
    bool? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'byItself', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  commentsMissingIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'commentsMissing'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  commentsMissingIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'commentsMissing'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  commentsMissingEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'commentsMissing', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'error'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'error'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'error',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'error',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'error',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'error',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'error',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'error',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'error',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'error',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'error', value: ''),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> errorIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'error', value: ''),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> failedIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'failed'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> failedIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'failed'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> failedEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'failed', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> failedGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'failed',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> failedLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'failed',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> failedBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'failed',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> idIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'id'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> idIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'id'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> idEqualTo(Id? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> idGreaterThan(
    Id? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> idLessThan(
    Id? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> idBetween(
    Id? lower,
    Id? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> isDownloadIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'isDownload'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  isDownloadIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'isDownload'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> isDownloadEqualTo(
    bool? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isDownload', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  isStartDownloadIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'isStartDownload'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  isStartDownloadIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'isStartDownload'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  isStartDownloadEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'isStartDownload', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> namedByIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'namedById'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> namedByIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'namedById'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> namedByIdEqualTo(
    bool? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'namedById', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  subtitlesMissingIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'subtitlesMissing'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  subtitlesMissingIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'subtitlesMissing'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition>
  subtitlesMissingEqualTo(bool? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'subtitlesMissing', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> succeededIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'succeeded'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> succeededIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'succeeded'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> succeededEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'succeeded', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> succeededGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'succeeded',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> succeededLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'succeeded',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> succeededBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'succeeded',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> totalIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'total'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> totalIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'total'),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> totalEqualTo(
    int? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'total', value: value),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> totalGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'total',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> totalLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'total',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> totalBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'total',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension DownloadQueryObject
    on QueryBuilder<Download, Download, QFilterCondition> {}

extension DownloadQueryLinks
    on QueryBuilder<Download, Download, QFilterCondition> {
  QueryBuilder<Download, Download, QAfterFilterCondition> chapter(
    FilterQuery<Chapter> q,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.link(q, r'chapter');
    });
  }

  QueryBuilder<Download, Download, QAfterFilterCondition> chapterIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.linkLength(r'chapter', 0, true, 0, true);
    });
  }
}

extension DownloadQuerySortBy on QueryBuilder<Download, Download, QSortBy> {
  QueryBuilder<Download, Download, QAfterSortBy> sortByByItself() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'byItself', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByByItselfDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'byItself', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByCommentsMissing() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'commentsMissing', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByCommentsMissingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'commentsMissing', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByError() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'error', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByErrorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'error', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByFailed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failed', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByFailedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failed', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByIsDownload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDownload', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByIsDownloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDownload', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByIsStartDownload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isStartDownload', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByIsStartDownloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isStartDownload', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByNamedById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'namedById', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByNamedByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'namedById', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortBySubtitlesMissing() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtitlesMissing', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortBySubtitlesMissingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtitlesMissing', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortBySucceeded() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'succeeded', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortBySucceededDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'succeeded', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> sortByTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total', Sort.desc);
    });
  }
}

extension DownloadQuerySortThenBy
    on QueryBuilder<Download, Download, QSortThenBy> {
  QueryBuilder<Download, Download, QAfterSortBy> thenByByItself() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'byItself', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByByItselfDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'byItself', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByCommentsMissing() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'commentsMissing', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByCommentsMissingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'commentsMissing', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByError() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'error', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByErrorDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'error', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByFailed() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failed', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByFailedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'failed', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByIsDownload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDownload', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByIsDownloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isDownload', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByIsStartDownload() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isStartDownload', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByIsStartDownloadDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isStartDownload', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByNamedById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'namedById', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByNamedByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'namedById', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenBySubtitlesMissing() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtitlesMissing', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenBySubtitlesMissingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtitlesMissing', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenBySucceeded() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'succeeded', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenBySucceededDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'succeeded', Sort.desc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total', Sort.asc);
    });
  }

  QueryBuilder<Download, Download, QAfterSortBy> thenByTotalDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'total', Sort.desc);
    });
  }
}

extension DownloadQueryWhereDistinct
    on QueryBuilder<Download, Download, QDistinct> {
  QueryBuilder<Download, Download, QDistinct> distinctByByItself() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'byItself');
    });
  }

  QueryBuilder<Download, Download, QDistinct> distinctByCommentsMissing() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'commentsMissing');
    });
  }

  QueryBuilder<Download, Download, QDistinct> distinctByError({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'error', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<Download, Download, QDistinct> distinctByFailed() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'failed');
    });
  }

  QueryBuilder<Download, Download, QDistinct> distinctByIsDownload() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isDownload');
    });
  }

  QueryBuilder<Download, Download, QDistinct> distinctByIsStartDownload() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isStartDownload');
    });
  }

  QueryBuilder<Download, Download, QDistinct> distinctByNamedById() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'namedById');
    });
  }

  QueryBuilder<Download, Download, QDistinct> distinctBySubtitlesMissing() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'subtitlesMissing');
    });
  }

  QueryBuilder<Download, Download, QDistinct> distinctBySucceeded() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'succeeded');
    });
  }

  QueryBuilder<Download, Download, QDistinct> distinctByTotal() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'total');
    });
  }
}

extension DownloadQueryProperty
    on QueryBuilder<Download, Download, QQueryProperty> {
  QueryBuilder<Download, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<Download, bool?, QQueryOperations> byItselfProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'byItself');
    });
  }

  QueryBuilder<Download, bool?, QQueryOperations> commentsMissingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'commentsMissing');
    });
  }

  QueryBuilder<Download, String?, QQueryOperations> errorProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'error');
    });
  }

  QueryBuilder<Download, int?, QQueryOperations> failedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'failed');
    });
  }

  QueryBuilder<Download, bool?, QQueryOperations> isDownloadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isDownload');
    });
  }

  QueryBuilder<Download, bool?, QQueryOperations> isStartDownloadProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isStartDownload');
    });
  }

  QueryBuilder<Download, bool?, QQueryOperations> namedByIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'namedById');
    });
  }

  QueryBuilder<Download, bool?, QQueryOperations> subtitlesMissingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'subtitlesMissing');
    });
  }

  QueryBuilder<Download, int?, QQueryOperations> succeededProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'succeeded');
    });
  }

  QueryBuilder<Download, int?, QQueryOperations> totalProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'total');
    });
  }
}
