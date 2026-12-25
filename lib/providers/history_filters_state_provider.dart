import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/history_filters.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

class HistoryFiltersState extends Notifier<Map<ItemType, HistoryFilters>> {
  @override
  Map<ItemType, HistoryFilters> build() {
    ref.watch(settingsRowProvider);
    return HistoryFilters.decode(settingsRepository.current.historyFilters);
  }

  void set(ItemType type, HistoryFilters filters) {
    state = {...state, type: filters};
    final json = HistoryFilters.encode(state);
    settingsRepository.update((s) => s.historyFilters = json);
  }
}

final historyFiltersProvider =
    NotifierProvider<HistoryFiltersState, Map<ItemType, HistoryFilters>>(
      HistoryFiltersState.new,
    );
