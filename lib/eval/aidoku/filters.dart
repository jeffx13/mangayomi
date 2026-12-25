import 'package:mangayomi/eval/aidoku/aidoku_ext_dart.dart' as aidoku;
import 'package:mangayomi/eval/model/filter.dart' as m_filter;

/// The app's filters for the source's own.
m_filter.FilterList appFiltersOf(List<aidoku.Filter> filters) {
  final list = <dynamic>[];

  for (final f in filters) {
    final config = f.config;
    final filterId = f.id;
    final filterTitle = f.title?.isNotEmpty == true ? f.title! : filterId;

    if (config is aidoku.FilterTypeSelect) {
      final options = config.filter.options;
      final ids = config.filter.ids;
      final defVal = config.filter.defaultValue;
      int defIndex = 0;
      if (defVal != null) {
        if (ids != null && ids.contains(defVal)) {
          defIndex = ids.indexOf(defVal);
        } else if (options.contains(defVal)) {
          defIndex = options.indexOf(defVal);
        } else if (int.tryParse(defVal) != null) {
          defIndex = int.parse(defVal);
        }
      }
      final optionItems = <m_filter.SelectFilterOption>[];
      for (int i = 0; i < options.length; i++) {
        final optName = options[i];
        final optVal = (ids != null && i < ids.length) ? ids[i] : optName;
        optionItems.add(
          m_filter.SelectFilterOption(optName, optVal, 'SelectOption'),
        );
      }
      list.add(
        m_filter.SelectFilter(
          filterId,
          filterTitle,
          defIndex.clamp(
            0,
            optionItems.isNotEmpty ? optionItems.length - 1 : 0,
          ),
          optionItems,
          'SelectFilter',
        ),
      );
    } else if (config is aidoku.FilterTypeMultiSelect) {
      final options = config.filter.options;
      final ids = config.filter.ids;
      final defaultIncluded = config.filter.defaultIncluded ?? [];
      final defaultExcluded = config.filter.defaultExcluded ?? [];
      final canExclude = config.filter.canExclude;

      final groupItems = <dynamic>[];
      for (int i = 0; i < options.length; i++) {
        final optName = options[i];
        final optVal = (ids != null && i < ids.length) ? ids[i] : optName;
        if (canExclude) {
          int state = 0;
          if (defaultIncluded.contains(optVal) ||
              defaultIncluded.contains(optName)) {
            state = 1;
          } else if (defaultExcluded.contains(optVal) ||
              defaultExcluded.contains(optName)) {
            state = 2;
          }
          groupItems.add(
            m_filter.TriStateFilter(
              filterId,
              optName,
              optVal,
              'TriState',
              state: state,
            ),
          );
        } else {
          final isChecked =
              defaultIncluded.contains(optVal) ||
              defaultIncluded.contains(optName);
          groupItems.add(
            m_filter.CheckBoxFilter(
              filterId,
              optName,
              optVal,
              'CheckBox',
              state: isChecked,
            ),
          );
        }
      }
      list.add(
        m_filter.GroupFilter(filterId, filterTitle, groupItems, 'GroupFilter'),
      );
    } else if (config is aidoku.FilterTypeCheck) {
      final canExclude = config.canExclude;
      if (canExclude) {
        list.add(
          m_filter.TriStateFilter(
            filterId,
            filterTitle,
            filterId,
            'TriState',
            state: config.defaultValue == true ? 1 : 0,
          ),
        );
      } else {
        list.add(
          m_filter.CheckBoxFilter(
            filterId,
            filterTitle,
            filterId,
            'CheckBoxFilter',
            state: config.defaultValue ?? false,
          ),
        );
      }
    } else if (config is aidoku.FilterTypeSort) {
      final options = config.options;
      final optionItems = options
          .map((opt) => m_filter.SelectFilterOption(opt, opt, 'SelectOption'))
          .toList();
      list.add(
        m_filter.SortFilter(
          filterId,
          filterTitle,
          m_filter.SortState(
            config.defaultValue?.index ?? 0,
            config.defaultValue?.ascending ?? false,
            'SortState',
          ),
          optionItems,
          'SortFilter',
        ),
      );
    } else if (config is aidoku.FilterTypeText) {
      list.add(
        m_filter.TextFilter(filterId, filterTitle, 'TextFilter', state: ''),
      );
    } else if (config is aidoku.FilterTypeNote) {
      list.add(
        m_filter.HeaderFilter(config.text, 'HeaderFilter', type: filterId),
      );
    }
  }

  return m_filter.FilterList(list);
}

String _filterId(dynamic f, List<aidoku.Filter>? declared) {
  final type = f.type as String?;
  final name = (f.name as String?) ?? '';
  const ignoredTypes = {
    'TextFilter',
    'SelectFilter',
    'GroupFilter',
    'CheckBox',
    'CheckBoxFilter',
    'TriState',
    'SortFilter',
    'HeaderFilter',
    'SeparatorFilter',
    'SelectOption',
  };
  if (type != null && type.isNotEmpty && !ignoredTypes.contains(type)) {
    return type;
  }
  if (declared != null) {
    for (final cf in declared) {
      if (cf.title == name ||
          cf.id == name ||
          cf.title?.toLowerCase() == name.toLowerCase() ||
          cf.id.toLowerCase() == name.toLowerCase()) {
        return cf.id;
      }
    }
  }
  final lower = name.toLowerCase();
  if (lower == 'author/artist' || lower == 'author') return 'author';
  if (lower == 'artist') return 'artist';
  if (lower == 'sort') return 'sort';
  return lower;
}

/// The source's values for the app's [filters]; [declared] are its own filters.
List<aidoku.FilterValue> aidokuValuesOf(
  List<dynamic> filters,
  List<aidoku.Filter>? declared,
) {
  final result = <aidoku.FilterValue>[];
  for (final f in filters) {
    if (f is m_filter.SelectFilter) {
      final filterId = _filterId(f, declared);
      String val = '';
      if (f.state >= 0 && f.state < f.values.length) {
        final opt = f.values[f.state];
        if (opt is m_filter.SelectFilterOption) {
          val = opt.value;
        } else if (opt is Map) {
          val = opt['value']?.toString() ?? opt['name']?.toString() ?? '';
        } else {
          val = opt.toString();
        }
      }
      if (val.isNotEmpty) {
        result.add(aidoku.FilterValueSelect(id: filterId, value: val));
      }
    } else if (f is m_filter.GroupFilter) {
      final filterId = _filterId(f, declared);
      final included = <String>[];
      final excluded = <String>[];
      for (final item in f.state) {
        if (item is m_filter.TriStateFilter) {
          if (item.state == 1) {
            included.add(item.value);
          } else if (item.state == 2) {
            excluded.add(item.value);
          }
        } else if (item is m_filter.CheckBoxFilter) {
          if (item.state == true) {
            included.add(item.value);
          }
        } else if (item is Map) {
          final typeName = item['type_name'];
          final state = item['state'];
          final value = item['value']?.toString() ?? '';
          if (typeName == 'TriState') {
            if (state == 1) included.add(value);
            if (state == 2) excluded.add(value);
          } else if (typeName == 'CheckBox' && state == true) {
            included.add(value);
          }
        }
      }
      if (included.isNotEmpty || excluded.isNotEmpty) {
        result.add(
          aidoku.FilterValueMultiSelect(
            id: filterId,
            included: included,
            excluded: excluded,
          ),
        );
      }
    } else if (f is m_filter.CheckBoxFilter) {
      final filterId = _filterId(f, declared);
      result.add(aidoku.FilterValueCheck(id: filterId, value: f.state ? 1 : 0));
    } else if (f is m_filter.TriStateFilter) {
      final filterId = _filterId(f, declared);
      if (f.state != 0) {
        result.add(
          aidoku.FilterValueCheck(id: filterId, value: f.state == 1 ? 1 : -1),
        );
      }
    } else if (f is m_filter.SortFilter) {
      final filterId = _filterId(f, declared);
      result.add(
        aidoku.FilterValueSort(
          aidoku.SortFilterValue(
            id: filterId,
            index: f.state.index,
            ascending: f.state.ascending,
          ),
        ),
      );
    } else if (f is m_filter.TextFilter) {
      final filterId = _filterId(f, declared);
      if (f.state.trim().isNotEmpty) {
        result.add(aidoku.FilterValueText(id: filterId, value: f.state.trim()));
      }
    }
  }
  return result;
}
