import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:mangayomi/eval/aidoku/aidoku_ext_dart.dart' as aidoku;
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';

/// What the engine's settings of [source] hold between starts of the app.
class AidokuDefaults {
  final Source source;
  const AidokuDefaults(this.source);

  /// What the guest stores itself, kept beside its settings.
  void keep(String sourceKey, String key, Object? value) {
    // The guest has it already; this is for the app's own reading of it.
    aidoku.SettingsStore.shared.setValue(key, value);
    final id = source.id;
    if (id == null || !key.startsWith('$sourceKey.')) return;
    final name = key.substring(sourceKey.length + 1);
    unawaited(
      value == null
          ? sourcePreferenceRepository.deleteStringValueByKey(id, name)
          : sourcePreferenceRepository.saveStringValue(
              id,
              name,
              _encodeKept(value),
            ),
    );
  }

  /// A text that reads as JSON is quoted, so that "1" comes back as a text.
  static String _encodeKept(Object value) {
    if (value is Uint8List) return jsonEncode({'bytes': base64Encode(value)});
    if (value is String && _decodeKept(value) == value) return value;
    return jsonEncode(value);
  }

  static Object? _decodeKept(String kept) {
    try {
      return switch (jsonDecode(kept)) {
        {'bytes': final String bytes} => base64Decode(bytes),
        final decoded => decoded,
      };
    } on FormatException {
      return kept;
    }
  }

  /// The settings the person saved, then what the guest stored since: the
  /// engine has to have both before the source starts.
  void restore(String sourceKey) {
    void put(String? key, Object? value) {
      if (key == null || key.isEmpty || value == null) return;
      aidoku.SettingsStore.shared.setValue('$sourceKey.$key', value);
    }

    try {
      for (final pref in sourcePreferenceRepository.getAllForSource(
        source.id,
      )) {
        final list = pref.listPreference;
        put(
          pref.key,
          list != null
              ? (list.entryValues != null &&
                        list.valueIndex != null &&
                        list.valueIndex! < list.entryValues!.length
                    ? list.entryValues![list.valueIndex!]
                    : list.valueIndex)
              : pref.checkBoxPreference?.value ??
                    pref.switchPreferenceCompat?.value ??
                    pref.multiSelectListPreference?.values ??
                    pref.editTextPreference?.value,
        );
      }
      for (final kept in sourcePreferenceRepository.getAllStringValues()) {
        if (kept.sourceId != source.id || kept.value == null) continue;
        put(kept.key, _decodeKept(kept.value!));
      }
    } catch (e, st) {
      aidoku.AidokuLogger.error('AidokuService', 'restoring settings', e, st);
    }
  }
}
