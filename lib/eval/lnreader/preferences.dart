import 'dart:convert';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/http/request_headers.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// A plugin's settings, and what it stores itself.
class LnReaderPreferences {
  final Source source;
  LnReaderPreferences(this.source);

  /// The keys a plugin's `localStorage` and `sessionStorage` are kept under.
  /// They hold sign-ins, so no backup takes them.
  static const webStorage = ['_LocalStorage', '_SessionStorage'];

  /// Keeps what the page at [url] holds for the plugins of its site, whose
  /// `localStorage` that is. [evaluate] runs a script in the page.
  static Future<void> keepWebStorage(
    String url,
    Future<Object?> Function(String script) evaluate,
  ) async {
    try {
      final site = siteOf(url);
      if (site.isEmpty) return;
      final sources = [
        for (final source in sourceRepository.getAddedByLanguage(
          SourceCodeLanguage.lnreader,
        ))
          if (siteOf(source.baseUrl ?? '') == site) source.id!,
      ];
      if (sources.isEmpty) return;
      final answer = await evaluate(
        'JSON.stringify([Object.assign({}, window.localStorage), '
        'Object.assign({}, window.sessionStorage)])',
      );
      final held = jsonDecode(unquoteJsString('$answer')) as List;
      for (final id in sources) {
        for (final (i, key) in webStorage.indexed) {
          final value = jsonEncode(held[i]);
          if (sourcePreferenceRepository.findStringValueByKey(id, key)?.value !=
              value) {
            await sourcePreferenceRepository.saveStringValue(id, key, value);
          }
        }
      }
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'lnreader web storage');
    }
  }

  /// Drops what [keepWebStorage] kept for the sites [matches] names, with the
  /// sign-ins in it.
  static Future<void> forgetWebStorage(
    bool Function(String site) matches,
  ) async {
    for (final source in sourceRepository.getAll()) {
      if (source.sourceCodeLanguage != SourceCodeLanguage.lnreader) continue;
      final site = siteOf(source.baseUrl ?? '');
      if (site.isEmpty || !matches(site)) continue;
      await sourcePreferenceRepository.deleteStringValuesWhere(
        source.id,
        webStorage.contains,
      );
    }
  }

  /// Answers the plugin's `storage` calls.
  void listen(JavascriptRuntime runtime) {
    runtime.onMessage('ln_storage_get', (dynamic args) {
      final key = args[0]?.toString();
      if (key == null) return null;
      return read(key);
    });
    runtime.onMessage('ln_storage_set', (dynamic args) {
      final key = args[0]?.toString();
      if (key == null) return null;
      write(key, args[1], expiresAt: args.length > 2 ? args[2] : null);
      return null;
    });
    runtime.onMessage('ln_storage_delete', (dynamic args) {
      final key = args[0]?.toString();
      if (key == null) return null;
      remove(key);
      return null;
    });
    runtime.onMessage('ln_storage_keys', (dynamic args) => keys());
    runtime.onMessage('ln_storage_clear', (dynamic args) {
      clear();
      return null;
    });
  }

  /// The names of what the plugin stored.
  List<String> keys() {
    final now = DateTime.now().millisecondsSinceEpoch;
    try {
      return [
        for (final kept in sourcePreferenceRepository.getStringValuesOf(
          source.id,
        ))
          if (!webStorage.contains(kept.key) &&
              (kept.expiresAt == null || kept.expiresAt! > now))
            ?kept.key,
      ];
    } catch (_) {
      return const [];
    }
  }

  /// The settings of `pluginSettings`, with what was saved for them.
  List<SourcePreference> fromPluginSettings(Object decoded) {
    final list = <SourcePreference>[];

    if (decoded is Map<String, dynamic>) {
      decoded.forEach((key, val) {
        if (val is! Map<String, dynamic>) return;
        final pref = _preferenceOf(key, val);
        if (pref != null) {
          list.add(pref);
        }
      });
    } else if (decoded is List) {
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final key = item['key']?.toString();
          if (key != null &&
              (item['switchPreferenceCompat'] != null ||
                  item['checkBoxPreference'] != null ||
                  item['listPreference'] != null ||
                  item['multiSelectListPreference'] != null ||
                  item['editTextPreference'] != null)) {
            list.add(SourcePreference.fromJson(item)..sourceId = source.id);
          } else if (key != null) {
            final pref = _preferenceOf(key, item);
            if (pref != null) list.add(pref);
          }
        }
      }
    }
    return list;
  }

  /// The labels and the values of [setting]'s choices.
  static (List<String>, List<String>) _options(Map<String, dynamic> setting) {
    final raw = setting['options'];
    final options = [...(raw is List ? raw : const []).whereType<Map>()];
    return (
      [for (final o in options) o['label']?.toString() ?? ''],
      [for (final o in options) o['value']?.toString() ?? ''],
    );
  }

  SourcePreference? _preferenceOf(String key, Map<String, dynamic> setting) {
    final label = setting['label']?.toString() ?? key;
    final type = setting['type']?.toString();
    final defaultValue = setting['value'];

    SourcePreference? savedPref;
    if (source.id != null) {
      try {
        savedPref = sourcePreferenceRepository.findByKey(source.id, key);
      } catch (_) {}
    }

    // Switch
    if (type == 'Switch' || (type == null && defaultValue is bool)) {
      final currentVal =
          savedPref?.switchPreferenceCompat?.value ??
          savedPref?.checkBoxPreference?.value ??
          (defaultValue is bool ? defaultValue : false);
      return SourcePreference(
        key: key,
        sourceId: source.id,
        switchPreferenceCompat: SwitchPreferenceCompat(
          title: label,
          summary: '',
          value: currentVal,
        ),
      );
    }

    // Select
    if (type == 'Select') {
      final (entries, entryValues) = _options(setting);
      final curVal =
          savedPref?.listPreference?.entryValues != null &&
              savedPref!.listPreference!.valueIndex != null &&
              savedPref.listPreference!.valueIndex! >= 0 &&
              savedPref.listPreference!.valueIndex! <
                  savedPref.listPreference!.entryValues!.length
          ? savedPref.listPreference!.entryValues![savedPref
                .listPreference!
                .valueIndex!]
          : (defaultValue?.toString() ?? '');
      final idx = entryValues.indexOf(curVal);
      return SourcePreference(
        key: key,
        sourceId: source.id,
        listPreference: ListPreference(
          title: label,
          summary: '',
          entries: entries,
          entryValues: entryValues,
          valueIndex: idx >= 0 && idx < entries.length ? idx : 0,
        ),
      );
    }

    // CheckboxGroup
    if (type == 'CheckboxGroup') {
      final (entries, entryValues) = _options(setting);
      final curVals =
          savedPref?.multiSelectListPreference?.values ??
          (defaultValue is List
              ? defaultValue.map((e) => e.toString()).toList()
              : <String>[]);
      return SourcePreference(
        key: key,
        sourceId: source.id,
        multiSelectListPreference: MultiSelectListPreference(
          title: label,
          summary: '',
          entries: entries,
          entryValues: entryValues,
          values: curVals,
        ),
      );
    }

    // Text / Default
    final curVal =
        savedPref?.editTextPreference?.value ??
        (defaultValue?.toString() ?? '');
    return SourcePreference(
      key: key,
      sourceId: source.id,
      editTextPreference: EditTextPreference(
        title: label,
        summary: '',
        value: curVal,
        dialogTitle: label,
      ),
    );
  }

  dynamic read(String key) {
    if (source.id == null) return null;
    try {
      final pref = sourcePreferenceRepository.findByKey(source.id, key);
      if (pref != null) {
        if (pref.switchPreferenceCompat != null) {
          return pref.switchPreferenceCompat!.value;
        }
        if (pref.checkBoxPreference != null) {
          return pref.checkBoxPreference!.value;
        }
        if (pref.editTextPreference != null) {
          return pref.editTextPreference!.value;
        }
        if (pref.listPreference != null) {
          final p = pref.listPreference!;
          if (p.entryValues != null &&
              p.valueIndex != null &&
              p.valueIndex! >= 0 &&
              p.valueIndex! < p.entryValues!.length) {
            return p.entryValues![p.valueIndex!];
          }
          return p.valueIndex;
        }
        if (pref.multiSelectListPreference != null) {
          return pref.multiSelectListPreference!.values;
        }
      }
      final strVal = sourcePreferenceRepository.findStringValueByKey(
        source.id,
        key,
      );
      if (strVal != null && strVal.value != null) {
        final expiresAt = strVal.expiresAt;
        if (expiresAt != null &&
            DateTime.now().millisecondsSinceEpoch > expiresAt) {
          sourcePreferenceRepository.deleteStringValue(strVal);
          return null;
        }
        try {
          return jsonDecode(strVal.value!);
        } catch (_) {
          return strVal.value;
        }
      }
    } catch (_) {}
    return null;
  }

  void write(String key, dynamic val, {num? expiresAt}) {
    if (source.id == null) return;
    try {
      final pref = sourcePreferenceRepository.findByKey(source.id, key);
      if (pref != null) {
        if (pref.switchPreferenceCompat != null && val is bool) {
          pref.switchPreferenceCompat!.value = val;
        } else if (pref.checkBoxPreference != null && val is bool) {
          pref.checkBoxPreference!.value = val;
        } else if (pref.editTextPreference != null) {
          pref.editTextPreference!.value = val.toString();
        } else if (pref.listPreference != null) {
          final p = pref.listPreference!;
          final idx = p.entryValues?.indexOf(val.toString()) ?? -1;
          if (idx != -1) {
            p.valueIndex = idx;
          }
        } else if (pref.multiSelectListPreference != null && val is List) {
          pref.multiSelectListPreference!.values = val
              .map((e) => e.toString())
              .toList();
        }
        sourcePreferenceRepository.save(pref, source, pref);
      } else {
        final str = val is String ? val : jsonEncode(val);
        sourcePreferenceRepository.saveStringValue(
          source.id!,
          key,
          str,
          expiresAt: expiresAt?.toInt(),
        );
      }
    } catch (_) {}
  }

  /// Everything the plugin stored itself; the site's sign-in stays.
  Future<void> clear() async {
    if (source.id == null) return;
    try {
      await sourcePreferenceRepository.deleteStringValuesWhere(
        source.id,
        (key) => !webStorage.contains(key),
      );
    } catch (_) {}
  }

  // Typed plugin settings belong to the user and stay.
  void remove(String key) {
    if (source.id == null) return;
    try {
      final existing = sourcePreferenceRepository.findStringValueByKey(
        source.id,
        key,
      );
      if (existing != null) {
        sourcePreferenceRepository.deleteStringValue(existing);
      }
    } catch (_) {}
  }
}
