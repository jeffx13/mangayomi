import 'dart:async';
import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/utils/error_toast.dart';

class SourcePreferenceRepository {
  SourcePreference? findByKey(int? sourceId, String? key) {
    try {
      return isar.sourcePreferences
          .filter()
          .sourceIdEqualTo(sourceId)
          .keyEqualTo(key)
          .findFirstSync();
    } catch (error, stackTrace) {
      recordError(
        error,
        stack: stackTrace,
        source: 'source_preference_repository',
      );
      return null;
    }
  }

  List<SourcePreference> getAll() {
    try {
      return isar.sourcePreferences.filter().idIsNotNull().findAllSync();
    } catch (error, stackTrace) {
      recordError(
        error,
        stack: stackTrace,
        source: 'source_preference_repository',
      );
      return [];
    }
  }

  List<SourcePreference> getAllForSource(int? sourceId) {
    if (sourceId == null) return [];
    try {
      return isar.sourcePreferences
          .filter()
          .sourceIdEqualTo(sourceId)
          .findAllSync();
    } catch (error, stackTrace) {
      recordError(
        error,
        stack: stackTrace,
        source: 'source_preference_repository',
      );
      return [];
    }
  }

  List<SourcePreferenceStringValue> getAllStringValues() {
    try {
      return isar.sourcePreferenceStringValues.where().findAllSync();
    } catch (error, stackTrace) {
      recordError(
        error,
        stack: stackTrace,
        source: 'source_preference_repository',
      );
      return [];
    }
  }

  List<SourcePreferenceStringValue> getStringValuesOf(int? sourceId) => isar
      .sourcePreferenceStringValues
      .filter()
      .sourceIdEqualTo(sourceId)
      .findAllSync();

  SourcePreferenceStringValue? findStringValueByKey(
    int? sourceId,
    String? key,
  ) {
    try {
      return isar.sourcePreferenceStringValues
          .filter()
          .sourceIdEqualTo(sourceId)
          .keyEqualTo(key)
          .findFirstSync();
    } catch (error, stackTrace) {
      recordError(
        error,
        stack: stackTrace,
        source: 'source_preference_repository',
      );
      return null;
    }
  }

  // The source's embedded preferenceList is updated too.
  Future<void> save(
    SourcePreference sourcePreference,
    Source source,
    SourcePreference? existing,
  ) => dbWriteQueue.run(
    () => isar.writeTxn(() async {
      if ((source.sourceCodeLanguage == SourceCodeLanguage.mihon ||
              source.sourceCodeLanguage == SourceCodeLanguage.aidoku) &&
          source.preferenceList != null) {
        final prefs = (jsonDecode(source.preferenceList!) as List)
            .map((e) => SourcePreference.fromJson(e))
            .toList();
        final idx = prefs.indexWhere((e) => e.key == sourcePreference.key);
        if (idx != -1) {
          prefs[idx] = sourcePreference..id = null;
          await isar.sources.put(
            source
              ..preferenceList = jsonEncode(
                prefs.map((e) => e.toJson()).toList(),
              ),
          );
        }
      }
      // Another read may have stored it meanwhile: one row a setting.
      final stored = isar.sourcePreferences
          .filter()
          .sourceIdEqualTo(source.id)
          .keyEqualTo(sourcePreference.key);
      final id = existing?.id ?? (await stored.findFirst())?.id;
      await stored.deleteAll();
      await isar.sourcePreferences.put(
        sourcePreference
          ..id = id ?? Isar.autoIncrement
          ..sourceId = source.id,
      );
    }),
  );

  Future<void> saveStringValue(
    int sourceId,
    String key,
    String value, {
    int? expiresAt,
  }) => dbWriteQueue.run(
    () => isar.writeTxn(() async {
      final existing = await isar.sourcePreferenceStringValues
          .filter()
          .sourceIdEqualTo(sourceId)
          .keyEqualTo(key)
          .findFirst();
      await isar.sourcePreferenceStringValues.put(
        (existing ??
              (SourcePreferenceStringValue()
                ..key = key
                ..sourceId = sourceId))
          ..value = value
          ..expiresAt = expiresAt,
      );
    }),
  );

  Future<void> deleteStringValue(SourcePreferenceStringValue value) =>
      dbWriteQueue.run(
        () => isar.writeTxn(
          () => isar.sourcePreferenceStringValues.delete(value.id),
        ),
      );

  /// By name, in its turn among the writes: one just asked for counts too.
  Future<void> deleteStringValueByKey(int? sourceId, String? key) =>
      dbWriteQueue.run(
        () => isar.writeTxn(
          () => isar.sourcePreferenceStringValues
              .filter()
              .sourceIdEqualTo(sourceId)
              .keyEqualTo(key)
              .deleteAll(),
        ),
      );

  /// Those of a source whose key [drop] picks, in their turn among the writes.
  Future<void> deleteStringValuesWhere(
    int? sourceId,
    bool Function(String? key) drop,
  ) => dbWriteQueue.run(
    () => isar.writeTxn(() async {
      final stored = await isar.sourcePreferenceStringValues
          .filter()
          .sourceIdEqualTo(sourceId)
          .findAll();
      await isar.sourcePreferenceStringValues.deleteAll([
        for (final kept in stored)
          if (drop(kept.key)) kept.id,
      ]);
    }),
  );

  // For callers already inside a write transaction: these don't queue.
  void putAllSync(List<SourcePreference> preferences) =>
      isar.sourcePreferences.putAllSync(preferences);

  void clearSync() => isar.sourcePreferences.clearSync();

  void putAllStringValuesSync(List<SourcePreferenceStringValue> values) =>
      isar.sourcePreferenceStringValues.putAllSync(values);

  void clearStringValuesSync() => isar.sourcePreferenceStringValues.clearSync();
}

final sourcePreferenceRepository = SourcePreferenceRepository();
