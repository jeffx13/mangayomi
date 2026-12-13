import 'dart:async';
import 'dart:convert';

import 'package:mangayomi/eval/aidoku/service.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/get_source_preference.dart';
import 'package:mangayomi/utils/log/logger.dart';

import 'package:mangayomi/eval/aidoku/aidoku_ext_dart.dart' as aidoku;

void setPreferenceSetting(SourcePreference sourcePreference, Source source) {
  final sourcePref = sourcePreferenceRepository.findByKey(
    source.id,
    sourcePreference.key,
  );
  unawaited(
    sourcePreferenceRepository
        .save(sourcePreference, source, sourcePref)
        .catchError(
          (Object e, StackTrace st) => _logSaveFailure(source.id, e, st),
        ),
  );

  if ((source.sourceCodeLanguage == SourceCodeLanguage.aidoku ||
          source.sourceCodeLanguage == SourceCodeLanguage.lnreader) &&
      sourcePreference.key != null) {
    final key = sourcePreference.key!;
    dynamic val;
    if (sourcePreference.listPreference != null) {
      final p = sourcePreference.listPreference!;
      val =
          (p.entryValues != null &&
              p.valueIndex != null &&
              p.valueIndex! < p.entryValues!.length)
          ? p.entryValues![p.valueIndex!]
          : p.valueIndex;
    } else if (sourcePreference.checkBoxPreference != null) {
      val = sourcePreference.checkBoxPreference!.value;
    } else if (sourcePreference.switchPreferenceCompat != null) {
      val = sourcePreference.switchPreferenceCompat!.value;
    } else if (sourcePreference.multiSelectListPreference != null) {
      val = sourcePreference.multiSelectListPreference!.values;
    } else if (sourcePreference.editTextPreference != null) {
      val = sourcePreference.editTextPreference!.value;
    }
    if (val != null) {
      if (source.sourceCodeLanguage == SourceCodeLanguage.aidoku) {
        final sourceKey = AidokuExtensionService.settingsKeyOf(source);
        if (sourceKey != null) {
          aidoku.SettingsStore.shared.setValue('$sourceKey.$key', val);
        }
      } else if (source.sourceCodeLanguage == SourceCodeLanguage.lnreader &&
          source.id != null) {
        final str = val is String ? val : jsonEncode(val);
        unawaited(
          sourcePreferenceRepository
              .saveStringValue(source.id!, key, str)
              .catchError(
                (Object e, StackTrace st) => _logSaveFailure(source.id, e, st),
              ),
        );
      }
    }
  }
}

void _logSaveFailure(int? sourceId, Object error, StackTrace stack) {
  AppLogger.log(
    'saving a preference of source $sourceId failed: $error\n$stack',
    logLevel: LogLevel.error,
  );
}

dynamic getPreferenceValue(int sourceId, String key, {Source? source}) {
  final sourcePreference = getSourcePreferenceEntry(
    key,
    sourceId,
    source: source,
  );

  if (sourcePreference.listPreference != null) {
    return _listValue(sourcePreference.listPreference);
  } else if (sourcePreference.checkBoxPreference != null) {
    return sourcePreference.checkBoxPreference!.value;
  } else if (sourcePreference.switchPreferenceCompat != null) {
    return sourcePreference.switchPreferenceCompat!.value;
  } else if (sourcePreference.editTextPreference != null) {
    return sourcePreference.editTextPreference!.value;
  }
  return sourcePreference.multiSelectListPreference?.values;
}

/// [source], when given, is the source asking for its own setting. Its
/// defaults come from its code, and while it is being installed the stored
/// copy has none yet: a source that read a setting in getHeaders() could
/// never be installed, the button just stopping without a word (#1064).
SourcePreference getSourcePreferenceEntry(
  String key,
  int sourceId, {
  Source? source,
}) {
  SourcePreference? sourcePreference = sourcePreferenceRepository.findByKey(
    sourceId,
    key,
  );
  if (sourcePreference == null) {
    final withCode = (source?.sourceCode?.isNotEmpty ?? false)
        ? source!
        : sourceRepository.getById(sourceId)!;
    sourcePreference = getSourcePreference(source: withCode).firstWhere(
      (element) => element.key == key,
      orElse: () => throw "Error when getting source preference",
    );
    setPreferenceSetting(sourcePreference, withCode);
  }

  return sourcePreference;
}

/// Updates the stored settings of [updated], a JavaScript or Dart extension
/// just updated from [previous], to match its new code. A setting is stored
/// as a copy of the definition it was first read from, so a new default,
/// option or summary never reached an install that had already read it.
Future<void> refreshStoredPreferences(Source previous, Source updated) async {
  if (updated.sourceCodeLanguage != SourceCodeLanguage.dart &&
      updated.sourceCodeLanguage != SourceCodeLanguage.javascript) {
    return;
  }
  final stored = sourcePreferenceRepository.getAllForSource(updated.id);
  if (stored.isEmpty) return;
  try {
    final now = {
      for (final p in getSourcePreference(source: updated)) p.key: p,
    };
    final before = (previous.sourceCode ?? '').isEmpty
        ? const <String?, SourcePreference>{}
        : {for (final p in getSourcePreference(source: previous)) p.key: p};
    for (final saved in stored) {
      final fresh = now[saved.key];
      if (fresh == null) continue;
      final merged = mergePreference(saved, before[saved.key], fresh)
        ..id = saved.id
        ..sourceId = saved.sourceId;
      await sourcePreferenceRepository.save(merged, updated, saved);
    }
  } catch (e, st) {
    // An update never fails because of its settings.
    AppLogger.log(
      'refreshStoredPreferences: ${updated.name}: $e\n$st',
      logLevel: LogLevel.error,
    );
  }
}

/// [fresh], a setting as the new code defines it, with the user's choice
/// from [saved] carried over. A value still at the old definition's default
/// ([before], when known) was never chosen, so it takes the new default; a
/// choice the new options no longer offer is dropped.
SourcePreference mergePreference(
  SourcePreference saved,
  SourcePreference? before,
  SourcePreference fresh,
) {
  final list = fresh.listPreference;
  final chosen = _listValue(saved.listPreference);
  if (list != null &&
      chosen != null &&
      chosen != _listValue(before?.listPreference)) {
    final index = list.entryValues?.indexOf(chosen) ?? -1;
    if (index >= 0) list.valueIndex = index;
  }

  final check = fresh.checkBoxPreference;
  final checked = saved.checkBoxPreference?.value;
  if (check != null &&
      checked != null &&
      checked != before?.checkBoxPreference?.value) {
    check.value = checked;
  }

  final toggle = fresh.switchPreferenceCompat;
  final on = saved.switchPreferenceCompat?.value;
  if (toggle != null &&
      on != null &&
      on != before?.switchPreferenceCompat?.value) {
    toggle.value = on;
  }

  final text = fresh.editTextPreference;
  final typed = saved.editTextPreference?.value;
  if (text != null &&
      typed != null &&
      typed != before?.editTextPreference?.value) {
    text.value = typed;
  }

  final multi = fresh.multiSelectListPreference;
  final picked = saved.multiSelectListPreference?.values;
  final pickedBefore = before?.multiSelectListPreference?.values;
  if (multi != null &&
      picked != null &&
      !(pickedBefore != null &&
          picked.toSet().containsAll(pickedBefore) &&
          pickedBefore.toSet().containsAll(picked))) {
    final offered = multi.entryValues ?? const <String>[];
    multi.values = [
      for (final v in picked)
        if (offered.contains(v)) v,
    ];
  }
  return fresh;
}

String? _listValue(ListPreference? p) {
  final values = p?.entryValues;
  final index = p?.valueIndex;
  return values != null && index != null && index >= 0 && index < values.length
      ? values[index]
      : null;
}

String getSourcePreferenceStringValue(
  int sourceId,
  String key,
  String defaultValue,
) {
  SourcePreferenceStringValue? sourcePreferenceStringValue =
      sourcePreferenceRepository.findStringValueByKey(sourceId, key);
  if (sourcePreferenceStringValue == null) {
    setSourcePreferenceStringValue(sourceId, key, defaultValue);
    return defaultValue;
  }

  return sourcePreferenceStringValue.value ?? "";
}

void setSourcePreferenceStringValue(int sourceId, String key, String value) {
  unawaited(
    sourcePreferenceRepository
        .saveStringValue(sourceId, key, value)
        .catchError(
          (Object e, StackTrace st) => _logSaveFailure(sourceId, e, st),
        ),
  );
}
