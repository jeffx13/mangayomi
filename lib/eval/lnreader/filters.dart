import 'package:mangayomi/eval/model/filter.dart';

/// The filters an LNReader plugin declares, `{key: {type, label, value,
/// options}}`, as the app's filter widgets. Each widget's `type` holds the key.
List<dynamic> lnReaderFilterWidgets(Map<String, dynamic> declared) {
  final widgets = <dynamic>[];
  declared.forEach((key, raw) {
    if (raw is! Map) return;
    final label = raw['label']?.toString() ?? key;
    final value = raw['value'];
    final options = _options(raw);
    switch (raw['type']) {
      case 'Picker':
        widgets.add(
          SelectFilter(
            key,
            label,
            options
                .indexWhere((o) => o.$2 == value?.toString())
                .clamp(0, options.length),
            [
              for (final o in options)
                SelectFilterOption(o.$1, o.$2, 'SelectOption'),
            ],
            'SelectFilter',
          ),
        );
      case 'CheckboxGroup':
        final on = _strings(value);
        widgets.add(
          GroupFilter(key, label, [
            for (final o in options)
              CheckBoxFilter(
                key,
                o.$1,
                o.$2,
                'CheckBox',
                state: on.contains(o.$2),
              ),
          ], 'GroupFilter'),
        );
      case 'ExcludableCheckboxGroup':
        final on = _strings(value is Map ? value['include'] : null);
        final off = _strings(value is Map ? value['exclude'] : null);
        widgets.add(
          GroupFilter(key, label, [
            for (final o in options)
              TriStateFilter(
                key,
                o.$1,
                o.$2,
                'TriState',
                state: on.contains(o.$2) ? 1 : (off.contains(o.$2) ? 2 : 0),
              ),
          ], 'GroupFilter'),
        );
      case 'Switch':
        widgets.add(
          CheckBoxFilter(key, label, '', 'CheckBox', state: value == true),
        );
      case 'TextInput':
        widgets.add(
          TextFilter(key, label, 'TextFilter', state: value?.toString() ?? ''),
        );
    }
  });
  return widgets;
}

/// [declared] with each value replaced by what the user chose in [widgets].
Map<String, dynamic> lnReaderFilterValues(
  Map<String, dynamic> declared,
  List<dynamic> widgets,
) {
  final out = {
    for (final e in declared.entries)
      e.key: e.value is Map ? Map<String, dynamic>.of(e.value) : e.value,
  };
  void put(String? key, Object? value) {
    final entry = out[key];
    if (entry is Map<String, dynamic>) entry['value'] = value;
  }

  for (final w in widgets) {
    switch (w) {
      case SelectFilter():
        if (w.state >= 0 && w.state < w.values.length) {
          put(w.type, (w.values[w.state] as SelectFilterOption).value);
        }
      case GroupFilter():
        final boxes = w.state.whereType<CheckBoxFilter>();
        final tris = w.state.whereType<TriStateFilter>();
        if (tris.isNotEmpty) {
          put(w.type, {
            'include': [
              for (final t in tris)
                if (t.state == 1) t.value,
            ],
            'exclude': [
              for (final t in tris)
                if (t.state == 2) t.value,
            ],
          });
        } else {
          put(w.type, [
            for (final c in boxes)
              if (c.state) c.value,
          ]);
        }
      case CheckBoxFilter():
        put(w.type, w.state);
      case TextFilter():
        put(w.type, w.state);
    }
  }
  return out;
}

List<(String, String)> _options(Map raw) => [
  for (final o in raw['options'] is List ? raw['options'] as List : const [])
    if (o is Map) (o['label']?.toString() ?? '', o['value']?.toString() ?? ''),
];

Set<String> _strings(Object? list) => {
  if (list is List)
    for (final e in list) e.toString(),
};
