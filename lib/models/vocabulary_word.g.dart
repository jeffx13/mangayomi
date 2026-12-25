// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocabulary_word.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetVocabularyWordCollection on Isar {
  IsarCollection<VocabularyWord> get vocabularyWords => this.collection();
}

const VocabularyWordSchema = CollectionSchema(
  name: r'VocabularyWord',
  id: -4579121345718348516,
  properties: {
    r'ankiNote': PropertySchema(id: 0, name: r'ankiNote', type: IsarType.long),
    r'ankiSent': PropertySchema(
      id: 1,
      name: r'ankiSent',
      type: IsarType.string,
    ),
    r'archivePath': PropertySchema(
      id: 2,
      name: r'archivePath',
      type: IsarType.string,
    ),
    r'base': PropertySchema(id: 3, name: r'base', type: IsarType.string),
    r'bookTitle': PropertySchema(
      id: 4,
      name: r'bookTitle',
      type: IsarType.string,
    ),
    r'cfi': PropertySchema(id: 5, name: r'cfi', type: IsarType.string),
    r'chapterUrl': PropertySchema(
      id: 6,
      name: r'chapterUrl',
      type: IsarType.string,
    ),
    r'clientId': PropertySchema(id: 7, name: r'clientId', type: IsarType.long),
    r'createdAt': PropertySchema(
      id: 8,
      name: r'createdAt',
      type: IsarType.long,
    ),
    r'dictionary': PropertySchema(
      id: 9,
      name: r'dictionary',
      type: IsarType.string,
    ),
    r'difficulty': PropertySchema(
      id: 10,
      name: r'difficulty',
      type: IsarType.double,
    ),
    r'due': PropertySchema(id: 11, name: r'due', type: IsarType.long),
    r'firstReviewedAt': PropertySchema(
      id: 12,
      name: r'firstReviewedAt',
      type: IsarType.long,
    ),
    r'lang': PropertySchema(id: 13, name: r'lang', type: IsarType.string),
    r'lapses': PropertySchema(id: 14, name: r'lapses', type: IsarType.long),
    r'link': PropertySchema(id: 15, name: r'link', type: IsarType.string),
    r'meaning': PropertySchema(id: 16, name: r'meaning', type: IsarType.string),
    r'note': PropertySchema(id: 17, name: r'note', type: IsarType.string),
    r'reading': PropertySchema(id: 18, name: r'reading', type: IsarType.string),
    r'reviewedAt': PropertySchema(
      id: 19,
      name: r'reviewedAt',
      type: IsarType.long,
    ),
    r'reviews': PropertySchema(id: 20, name: r'reviews', type: IsarType.long),
    r'scheduledAt': PropertySchema(
      id: 21,
      name: r'scheduledAt',
      type: IsarType.long,
    ),
    r'sentence': PropertySchema(
      id: 22,
      name: r'sentence',
      type: IsarType.string,
    ),
    r'source': PropertySchema(id: 23, name: r'source', type: IsarType.string),
    r'stability': PropertySchema(
      id: 24,
      name: r'stability',
      type: IsarType.double,
    ),
    r'updatedAt': PropertySchema(
      id: 25,
      name: r'updatedAt',
      type: IsarType.long,
    ),
    r'word': PropertySchema(id: 26, name: r'word', type: IsarType.string),
  },

  estimateSize: _vocabularyWordEstimateSize,
  serialize: _vocabularyWordSerialize,
  deserialize: _vocabularyWordDeserialize,
  deserializeProp: _vocabularyWordDeserializeProp,
  idName: r'id',
  indexes: {
    r'clientId': IndexSchema(
      id: 2639372232964765565,
      name: r'clientId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'clientId',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
    r'createdAt': IndexSchema(
      id: -3433535483987302584,
      name: r'createdAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'createdAt',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
    r'updatedAt': IndexSchema(
      id: -6238191080293565125,
      name: r'updatedAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'updatedAt',
          type: IndexType.value,
          caseSensitive: false,
        ),
      ],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _vocabularyWordGetId,
  getLinks: _vocabularyWordGetLinks,
  attach: _vocabularyWordAttach,
  version: '3.4.1',
);

int _vocabularyWordEstimateSize(
  VocabularyWord object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.ankiSent;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.archivePath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.base;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.bookTitle.length * 3;
  {
    final value = object.cfi;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.chapterUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.dictionary;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.lang.length * 3;
  {
    final value = object.link;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.meaning.length * 3;
  {
    final value = object.note;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.reading;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.sentence.length * 3;
  {
    final value = object.source;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.word.length * 3;
  return bytesCount;
}

void _vocabularyWordSerialize(
  VocabularyWord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.ankiNote);
  writer.writeString(offsets[1], object.ankiSent);
  writer.writeString(offsets[2], object.archivePath);
  writer.writeString(offsets[3], object.base);
  writer.writeString(offsets[4], object.bookTitle);
  writer.writeString(offsets[5], object.cfi);
  writer.writeString(offsets[6], object.chapterUrl);
  writer.writeLong(offsets[7], object.clientId);
  writer.writeLong(offsets[8], object.createdAt);
  writer.writeString(offsets[9], object.dictionary);
  writer.writeDouble(offsets[10], object.difficulty);
  writer.writeLong(offsets[11], object.due);
  writer.writeLong(offsets[12], object.firstReviewedAt);
  writer.writeString(offsets[13], object.lang);
  writer.writeLong(offsets[14], object.lapses);
  writer.writeString(offsets[15], object.link);
  writer.writeString(offsets[16], object.meaning);
  writer.writeString(offsets[17], object.note);
  writer.writeString(offsets[18], object.reading);
  writer.writeLong(offsets[19], object.reviewedAt);
  writer.writeLong(offsets[20], object.reviews);
  writer.writeLong(offsets[21], object.scheduledAt);
  writer.writeString(offsets[22], object.sentence);
  writer.writeString(offsets[23], object.source);
  writer.writeDouble(offsets[24], object.stability);
  writer.writeLong(offsets[25], object.updatedAt);
  writer.writeString(offsets[26], object.word);
}

VocabularyWord _vocabularyWordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = VocabularyWord(
    archivePath: reader.readStringOrNull(offsets[2]),
    base: reader.readStringOrNull(offsets[3]),
    bookTitle: reader.readStringOrNull(offsets[4]) ?? '',
    cfi: reader.readStringOrNull(offsets[5]),
    chapterUrl: reader.readStringOrNull(offsets[6]),
    clientId: reader.readLongOrNull(offsets[7]),
    createdAt: reader.readLongOrNull(offsets[8]) ?? 0,
    dictionary: reader.readStringOrNull(offsets[9]),
    id: id,
    lang: reader.readStringOrNull(offsets[13]) ?? '',
    link: reader.readStringOrNull(offsets[15]),
    meaning: reader.readStringOrNull(offsets[16]) ?? '',
    note: reader.readStringOrNull(offsets[17]),
    reading: reader.readStringOrNull(offsets[18]),
    sentence: reader.readStringOrNull(offsets[22]) ?? '',
    source: reader.readStringOrNull(offsets[23]),
    updatedAt: reader.readLongOrNull(offsets[25]),
    word: reader.readString(offsets[26]),
  );
  object.ankiNote = reader.readLongOrNull(offsets[0]);
  object.ankiSent = reader.readStringOrNull(offsets[1]);
  object.difficulty = reader.readDoubleOrNull(offsets[10]);
  object.due = reader.readLongOrNull(offsets[11]);
  object.firstReviewedAt = reader.readLongOrNull(offsets[12]);
  object.lapses = reader.readLongOrNull(offsets[14]);
  object.reviewedAt = reader.readLongOrNull(offsets[19]);
  object.reviews = reader.readLongOrNull(offsets[20]);
  object.scheduledAt = reader.readLongOrNull(offsets[21]);
  object.stability = reader.readDoubleOrNull(offsets[24]);
  return object;
}

P _vocabularyWordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLongOrNull(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readStringOrNull(offset)) as P;
    case 7:
      return (reader.readLongOrNull(offset)) as P;
    case 8:
      return (reader.readLongOrNull(offset) ?? 0) as P;
    case 9:
      return (reader.readStringOrNull(offset)) as P;
    case 10:
      return (reader.readDoubleOrNull(offset)) as P;
    case 11:
      return (reader.readLongOrNull(offset)) as P;
    case 12:
      return (reader.readLongOrNull(offset)) as P;
    case 13:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 14:
      return (reader.readLongOrNull(offset)) as P;
    case 15:
      return (reader.readStringOrNull(offset)) as P;
    case 16:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 17:
      return (reader.readStringOrNull(offset)) as P;
    case 18:
      return (reader.readStringOrNull(offset)) as P;
    case 19:
      return (reader.readLongOrNull(offset)) as P;
    case 20:
      return (reader.readLongOrNull(offset)) as P;
    case 21:
      return (reader.readLongOrNull(offset)) as P;
    case 22:
      return (reader.readStringOrNull(offset) ?? '') as P;
    case 23:
      return (reader.readStringOrNull(offset)) as P;
    case 24:
      return (reader.readDoubleOrNull(offset)) as P;
    case 25:
      return (reader.readLongOrNull(offset)) as P;
    case 26:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _vocabularyWordGetId(VocabularyWord object) {
  return object.id ?? Isar.autoIncrement;
}

List<IsarLinkBase<dynamic>> _vocabularyWordGetLinks(VocabularyWord object) {
  return [];
}

void _vocabularyWordAttach(
  IsarCollection<dynamic> col,
  Id id,
  VocabularyWord object,
) {
  object.id = id;
}

extension VocabularyWordQueryWhereSort
    on QueryBuilder<VocabularyWord, VocabularyWord, QWhere> {
  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhere> anyClientId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'clientId'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhere> anyCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'createdAt'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhere> anyUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'updatedAt'),
      );
    });
  }
}

extension VocabularyWordQueryWhere
    on QueryBuilder<VocabularyWord, VocabularyWord, QWhereClause> {
  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause> idEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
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

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause> idBetween(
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

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  clientIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'clientId', value: [null]),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  clientIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'clientId',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  clientIdEqualTo(int? clientId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'clientId', value: [clientId]),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  clientIdNotEqualTo(int? clientId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'clientId',
                lower: [],
                upper: [clientId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'clientId',
                lower: [clientId],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'clientId',
                lower: [clientId],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'clientId',
                lower: [],
                upper: [clientId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  clientIdGreaterThan(int? clientId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'clientId',
          lower: [clientId],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  clientIdLessThan(int? clientId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'clientId',
          lower: [],
          upper: [clientId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  clientIdBetween(
    int? lowerClientId,
    int? upperClientId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'clientId',
          lower: [lowerClientId],
          includeLower: includeLower,
          upper: [upperClientId],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  createdAtEqualTo(int createdAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'createdAt', value: [createdAt]),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  createdAtNotEqualTo(int createdAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [],
                upper: [createdAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [createdAt],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [createdAt],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'createdAt',
                lower: [],
                upper: [createdAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  createdAtGreaterThan(int createdAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'createdAt',
          lower: [createdAt],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  createdAtLessThan(int createdAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'createdAt',
          lower: [],
          upper: [createdAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  createdAtBetween(
    int lowerCreatedAt,
    int upperCreatedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'createdAt',
          lower: [lowerCreatedAt],
          includeLower: includeLower,
          upper: [upperCreatedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  updatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'updatedAt', value: [null]),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  updatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'updatedAt',
          lower: [null],
          includeLower: false,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  updatedAtEqualTo(int? updatedAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.equalTo(indexName: r'updatedAt', value: [updatedAt]),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  updatedAtNotEqualTo(int? updatedAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'updatedAt',
                lower: [],
                upper: [updatedAt],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'updatedAt',
                lower: [updatedAt],
                includeLower: false,
                upper: [],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'updatedAt',
                lower: [updatedAt],
                includeLower: false,
                upper: [],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'updatedAt',
                lower: [],
                upper: [updatedAt],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  updatedAtGreaterThan(int? updatedAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'updatedAt',
          lower: [updatedAt],
          includeLower: include,
          upper: [],
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  updatedAtLessThan(int? updatedAt, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'updatedAt',
          lower: [],
          upper: [updatedAt],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterWhereClause>
  updatedAtBetween(
    int? lowerUpdatedAt,
    int? upperUpdatedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'updatedAt',
          lower: [lowerUpdatedAt],
          includeLower: includeLower,
          upper: [upperUpdatedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension VocabularyWordQueryFilter
    on QueryBuilder<VocabularyWord, VocabularyWord, QFilterCondition> {
  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiNoteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'ankiNote'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiNoteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'ankiNote'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiNoteEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ankiNote', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiNoteGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ankiNote',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiNoteLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ankiNote',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiNoteBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ankiNote',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'ankiSent'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'ankiSent'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'ankiSent',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'ankiSent',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'ankiSent',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'ankiSent',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'ankiSent',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'ankiSent',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'ankiSent',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'ankiSent',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'ankiSent', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  ankiSentIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'ankiSent', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'archivePath'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'archivePath'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'archivePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'archivePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'archivePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'archivePath',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'archivePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'archivePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'archivePath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'archivePath',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'archivePath', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  archivePathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'archivePath', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'base'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'base'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'base',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'base',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'base',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'base',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'base',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'base',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'base',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'base',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'base', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  baseIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'base', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'bookTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'bookTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'bookTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'bookTitle',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'bookTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'bookTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'bookTitle',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'bookTitle',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'bookTitle', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  bookTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'bookTitle', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'cfi'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'cfi'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'cfi',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'cfi',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'cfi',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cfi',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'cfi',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'cfi',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'cfi',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'cfi',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cfi', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  cfiIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'cfi', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'chapterUrl'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'chapterUrl'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'chapterUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'chapterUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'chapterUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'chapterUrl',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'chapterUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'chapterUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'chapterUrl',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'chapterUrl',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'chapterUrl', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  chapterUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'chapterUrl', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  clientIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'clientId'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  clientIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'clientId'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  clientIdEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'clientId', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  clientIdGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'clientId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  clientIdLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'clientId',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  clientIdBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'clientId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  createdAtEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'createdAt', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  createdAtGreaterThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  createdAtLessThan(int value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'createdAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  createdAtBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'createdAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'dictionary'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'dictionary'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'dictionary',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'dictionary',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'dictionary',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'dictionary',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'dictionary',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'dictionary',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'dictionary',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'dictionary',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'dictionary', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dictionaryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'dictionary', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  difficultyIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'difficulty'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  difficultyIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'difficulty'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  difficultyEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'difficulty',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  difficultyGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'difficulty',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  difficultyLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'difficulty',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  difficultyBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'difficulty',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dueIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'due'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dueIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'due'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dueEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'due', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dueGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'due',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dueLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'due',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  dueBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'due',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  firstReviewedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'firstReviewedAt'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  firstReviewedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'firstReviewedAt'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  firstReviewedAtEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'firstReviewedAt', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  firstReviewedAtGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'firstReviewedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  firstReviewedAtLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'firstReviewedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  firstReviewedAtBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'firstReviewedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  idIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'id'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  idIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'id'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition> idEqualTo(
    Id? value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  idGreaterThan(Id? value, {bool include = false}) {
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

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  idLessThan(Id? value, {bool include = false}) {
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

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition> idBetween(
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

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'lang',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lang',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lang',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lang',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'lang',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'lang',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'lang',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'lang',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lang', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  langIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'lang', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  lapsesIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'lapses'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  lapsesIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'lapses'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  lapsesEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'lapses', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  lapsesGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'lapses',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  lapsesLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'lapses',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  lapsesBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lapses',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'link'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'link'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'link',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'link',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'link',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'link',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'link',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'link',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'link',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'link',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'link', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  linkIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'link', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'meaning',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'meaning',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'meaning',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'meaning',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'meaning',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'meaning',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'meaning',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'meaning',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'meaning', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  meaningIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'meaning', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'note'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'note'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'note',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'note',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'note',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'note', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  noteIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'note', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'reading'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'reading'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'reading',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'reading',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'reading',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'reading',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'reading',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'reading',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'reading',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'reading',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'reading', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  readingIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'reading', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'reviewedAt'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'reviewedAt'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewedAtEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'reviewedAt', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewedAtGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'reviewedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewedAtLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'reviewedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewedAtBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'reviewedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewsIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'reviews'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewsIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'reviews'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewsEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'reviews', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewsGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'reviews',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewsLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'reviews',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  reviewsBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'reviews',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  scheduledAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'scheduledAt'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  scheduledAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'scheduledAt'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  scheduledAtEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'scheduledAt', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  scheduledAtGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'scheduledAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  scheduledAtLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'scheduledAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  scheduledAtBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'scheduledAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'sentence',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'sentence',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'sentence',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'sentence',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'sentence',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'sentence',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'sentence',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'sentence',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'sentence', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sentenceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'sentence', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'source'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'source'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceEqualTo(String? value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'source',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'source',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'source',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'source', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  sourceIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'source', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  stabilityIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'stability'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  stabilityIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'stability'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  stabilityEqualTo(double? value, {double epsilon = Query.epsilon}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'stability',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  stabilityGreaterThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'stability',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  stabilityLessThan(
    double? value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'stability',
          value: value,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  stabilityBetween(
    double? lower,
    double? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'stability',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  updatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNull(property: r'updatedAt'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  updatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        const FilterCondition.isNotNull(property: r'updatedAt'),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  updatedAtEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'updatedAt', value: value),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  updatedAtGreaterThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'updatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  updatedAtLessThan(int? value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'updatedAt',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  updatedAtBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'updatedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordEqualTo(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(
          property: r'word',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'word',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'word',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'word',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordStartsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(
          property: r'word',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordEndsWith(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(
          property: r'word',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(
          property: r'word',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(
          property: r'word',
          wildcard: pattern,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'word', value: ''),
      );
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterFilterCondition>
  wordIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(property: r'word', value: ''),
      );
    });
  }
}

extension VocabularyWordQueryObject
    on QueryBuilder<VocabularyWord, VocabularyWord, QFilterCondition> {}

extension VocabularyWordQueryLinks
    on QueryBuilder<VocabularyWord, VocabularyWord, QFilterCondition> {}

extension VocabularyWordQuerySortBy
    on QueryBuilder<VocabularyWord, VocabularyWord, QSortBy> {
  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByAnkiNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ankiNote', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByAnkiNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ankiNote', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByAnkiSent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ankiSent', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByAnkiSentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ankiSent', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByArchivePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'archivePath', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByArchivePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'archivePath', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByBase() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'base', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByBaseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'base', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByBookTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bookTitle', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByBookTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bookTitle', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByCfi() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cfi', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByCfiDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cfi', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByChapterUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chapterUrl', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByChapterUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chapterUrl', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByClientId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByClientIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByDictionary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dictionary', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByDictionaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dictionary', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByDifficultyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByDue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'due', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByDueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'due', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByFirstReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firstReviewedAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByFirstReviewedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firstReviewedAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByLang() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lang', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByLangDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lang', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByLapses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lapses', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByLapsesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lapses', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByLink() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'link', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByLinkDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'link', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByMeaning() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'meaning', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByMeaningDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'meaning', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByReading() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reading', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByReadingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reading', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviewedAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByReviewedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviewedAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByReviews() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviews', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByReviewsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviews', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByScheduledAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scheduledAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByScheduledAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scheduledAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortBySentence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sentence', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortBySentenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sentence', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortBySource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortBySourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByStability() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stability', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByStabilityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stability', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByWord() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'word', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> sortByWordDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'word', Sort.desc);
    });
  }
}

extension VocabularyWordQuerySortThenBy
    on QueryBuilder<VocabularyWord, VocabularyWord, QSortThenBy> {
  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByAnkiNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ankiNote', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByAnkiNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ankiNote', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByAnkiSent() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ankiSent', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByAnkiSentDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'ankiSent', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByArchivePath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'archivePath', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByArchivePathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'archivePath', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByBase() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'base', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByBaseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'base', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByBookTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bookTitle', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByBookTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bookTitle', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByCfi() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cfi', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByCfiDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cfi', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByChapterUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chapterUrl', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByChapterUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'chapterUrl', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByClientId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByClientIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByDictionary() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dictionary', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByDictionaryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'dictionary', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByDifficultyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByDue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'due', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByDueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'due', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByFirstReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firstReviewedAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByFirstReviewedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'firstReviewedAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByLang() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lang', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByLangDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lang', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByLapses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lapses', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByLapsesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lapses', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByLink() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'link', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByLinkDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'link', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByMeaning() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'meaning', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByMeaningDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'meaning', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByReading() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reading', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByReadingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reading', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviewedAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByReviewedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviewedAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByReviews() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviews', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByReviewsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviews', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByScheduledAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scheduledAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByScheduledAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scheduledAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenBySentence() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sentence', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenBySentenceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sentence', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenBySource() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenBySourceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'source', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByStability() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stability', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByStabilityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stability', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy>
  thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByWord() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'word', Sort.asc);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QAfterSortBy> thenByWordDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'word', Sort.desc);
    });
  }
}

extension VocabularyWordQueryWhereDistinct
    on QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> {
  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByAnkiNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ankiNote');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByAnkiSent({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'ankiSent', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct>
  distinctByArchivePath({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'archivePath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByBase({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'base', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByBookTitle({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bookTitle', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByCfi({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cfi', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByChapterUrl({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'chapterUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByClientId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'clientId');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct>
  distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByDictionary({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'dictionary', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct>
  distinctByDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'difficulty');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByDue() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'due');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct>
  distinctByFirstReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'firstReviewedAt');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByLang({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lang', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByLapses() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lapses');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByLink({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'link', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByMeaning({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'meaning', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByNote({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'note', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByReading({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reading', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct>
  distinctByReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reviewedAt');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByReviews() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reviews');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct>
  distinctByScheduledAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'scheduledAt');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctBySentence({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sentence', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctBySource({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'source', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct>
  distinctByStability() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stability');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct>
  distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }

  QueryBuilder<VocabularyWord, VocabularyWord, QDistinct> distinctByWord({
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'word', caseSensitive: caseSensitive);
    });
  }
}

extension VocabularyWordQueryProperty
    on QueryBuilder<VocabularyWord, VocabularyWord, QQueryProperty> {
  QueryBuilder<VocabularyWord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<VocabularyWord, int?, QQueryOperations> ankiNoteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ankiNote');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations> ankiSentProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'ankiSent');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations>
  archivePathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'archivePath');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations> baseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'base');
    });
  }

  QueryBuilder<VocabularyWord, String, QQueryOperations> bookTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bookTitle');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations> cfiProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cfi');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations> chapterUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'chapterUrl');
    });
  }

  QueryBuilder<VocabularyWord, int?, QQueryOperations> clientIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'clientId');
    });
  }

  QueryBuilder<VocabularyWord, int, QQueryOperations> createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations> dictionaryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'dictionary');
    });
  }

  QueryBuilder<VocabularyWord, double?, QQueryOperations> difficultyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'difficulty');
    });
  }

  QueryBuilder<VocabularyWord, int?, QQueryOperations> dueProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'due');
    });
  }

  QueryBuilder<VocabularyWord, int?, QQueryOperations>
  firstReviewedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'firstReviewedAt');
    });
  }

  QueryBuilder<VocabularyWord, String, QQueryOperations> langProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lang');
    });
  }

  QueryBuilder<VocabularyWord, int?, QQueryOperations> lapsesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lapses');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations> linkProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'link');
    });
  }

  QueryBuilder<VocabularyWord, String, QQueryOperations> meaningProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'meaning');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations> noteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'note');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations> readingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reading');
    });
  }

  QueryBuilder<VocabularyWord, int?, QQueryOperations> reviewedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reviewedAt');
    });
  }

  QueryBuilder<VocabularyWord, int?, QQueryOperations> reviewsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reviews');
    });
  }

  QueryBuilder<VocabularyWord, int?, QQueryOperations> scheduledAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'scheduledAt');
    });
  }

  QueryBuilder<VocabularyWord, String, QQueryOperations> sentenceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sentence');
    });
  }

  QueryBuilder<VocabularyWord, String?, QQueryOperations> sourceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'source');
    });
  }

  QueryBuilder<VocabularyWord, double?, QQueryOperations> stabilityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stability');
    });
  }

  QueryBuilder<VocabularyWord, int?, QQueryOperations> updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }

  QueryBuilder<VocabularyWord, String, QQueryOperations> wordProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'word');
    });
  }
}
