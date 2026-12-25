import 'package:mangayomi/eval/aidoku/aidoku_ext_dart.dart' as aidoku;
import 'package:mangayomi/eval/model/source_preference.dart';

/// The app's rows for [settings], filled with what is stored under [sourceKey].
List<SourcePreference> aidokuPreferences(
  List<aidoku.Setting> settings,
  String sourceKey,
  int? sourceId,
) {
  final preferences = <SourcePreference>[];

  void processSetting(aidoku.Setting setting, {String? groupTitle}) {
    final key = setting.key;
    final title = setting.title.isNotEmpty ? setting.title : key;
    final val = setting.value;

    if (val is aidoku.GroupSetting) {
      for (final item in val.items) {
        processSetting(
          item,
          groupTitle: setting.title.isNotEmpty ? setting.title : groupTitle,
        );
      }
      return;
    }

    if (val is aidoku.PageSetting) {
      for (final item in val.items) {
        processSetting(
          item,
          groupTitle: setting.title.isNotEmpty ? setting.title : groupTitle,
        );
      }
      return;
    }

    if (key.isEmpty) return;

    final currentVal = aidoku.SettingsStore.shared.object('$sourceKey.$key');

    if (val is aidoku.ToggleSetting) {
      final bool isChecked = currentVal is bool
          ? currentVal
          : (currentVal?.toString().toLowerCase() == 'true' ||
                val.defaultValue);
      preferences.add(
        SourcePreference(
          key: key,
          sourceId: sourceId,
          switchPreferenceCompat: SwitchPreferenceCompat(
            title: title,
            summary: val.subtitle ?? groupTitle,
            value: isChecked,
          ),
        ),
      );
    } else if (val is aidoku.SelectSetting) {
      final entries = val.titles ?? val.values;
      final entryValues = val.values;
      final selectedVal =
          currentVal?.toString() ??
          val.defaultValue ??
          (entryValues.isNotEmpty ? entryValues.first : '');
      var idx = entryValues.indexOf(selectedVal);
      if (idx < 0) idx = 0;
      preferences.add(
        SourcePreference(
          key: key,
          sourceId: sourceId,
          listPreference: ListPreference(
            title: title,
            summary: groupTitle,
            entries: entries,
            entryValues: entryValues,
            valueIndex: idx,
          ),
        ),
      );
    } else if (val is aidoku.MultiSelectSetting) {
      final entries = val.titles ?? val.values;
      final entryValues = val.values;
      List<String> selectedValues;
      if (currentVal is List) {
        selectedValues = currentVal.map((e) => e.toString()).toList();
      } else if (currentVal is String && currentVal.isNotEmpty) {
        selectedValues = currentVal
            .replaceAll('[', '')
            .replaceAll(']', '')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      } else {
        selectedValues = val.defaultValue ?? entryValues;
      }
      preferences.add(
        SourcePreference(
          key: key,
          sourceId: sourceId,
          multiSelectListPreference: MultiSelectListPreference(
            title: title,
            summary: groupTitle,
            entries: entries,
            entryValues: entryValues,
            values: selectedValues,
          ),
        ),
      );
    } else if (val is aidoku.SegmentSetting) {
      final entries = val.options;
      final entryValues = List.generate(entries.length, (i) => i.toString());
      final selectedIdx = currentVal is int
          ? currentVal
          : (int.tryParse(currentVal?.toString() ?? '') ??
                val.defaultValue ??
                0);
      preferences.add(
        SourcePreference(
          key: key,
          sourceId: sourceId,
          listPreference: ListPreference(
            title: title,
            summary: groupTitle,
            entries: entries,
            entryValues: entryValues,
            valueIndex: selectedIdx.clamp(
              0,
              entries.isNotEmpty ? entries.length - 1 : 0,
            ),
          ),
        ),
      );
    } else if (val is aidoku.TextSetting) {
      final textVal = currentVal?.toString() ?? val.defaultValue ?? '';
      preferences.add(
        SourcePreference(
          key: key,
          sourceId: sourceId,
          editTextPreference: EditTextPreference(
            title: title,
            summary: val.placeholder ?? groupTitle,
            value: textVal,
            dialogTitle: title,
          ),
        ),
      );
    } else if (val is aidoku.EditableListSetting) {
      List<String> currentList;
      if (currentVal is List) {
        currentList = currentVal.map((e) => e.toString()).toList();
      } else if (currentVal is String && currentVal.isNotEmpty) {
        currentList = currentVal
            .replaceAll('[', '')
            .replaceAll(']', '')
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      } else {
        currentList = val.defaultValue ?? [];
      }
      preferences.add(
        SourcePreference(
          key: key,
          sourceId: sourceId,
          multiSelectListPreference: MultiSelectListPreference(
            title: title,
            summary: val.placeholder ?? groupTitle,
            entries: currentList,
            entryValues: currentList,
            values: currentList,
          ),
        ),
      );
    }
  }

  for (final setting in settings) {
    processSetting(setting);
  }

  return preferences;
}
