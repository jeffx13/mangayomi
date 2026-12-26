import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/history_filters.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

/// The filters of each kind's list, kept in the settings.
class ActivityFiltersState extends Notifier<Map<ItemType, HistoryFilters>> {
  ActivityFiltersState(this._stored, this._store);

  final String? Function(Settings settings) _stored;
  final void Function(Settings settings, String json) _store;

  @override
  Map<ItemType, HistoryFilters> build() {
    ref.watch(settingsRowProvider);
    return HistoryFilters.decode(_stored(settingsRepository.current));
  }

  void set(ItemType type, HistoryFilters filters) {
    state = {...state, type: filters};
    final json = HistoryFilters.encode(state);
    settingsRepository.update((s) => _store(s, json));
  }
}

final historyFiltersProvider =
    NotifierProvider<ActivityFiltersState, Map<ItemType, HistoryFilters>>(
      () => ActivityFiltersState(
        (s) => s.historyFilters,
        (s, json) => s.historyFilters = json,
      ),
    );

/// Of Updates, where [HistoryFilters.unfinished] stands for unread only.
final updatesFiltersProvider =
    NotifierProvider<ActivityFiltersState, Map<ItemType, HistoryFilters>>(
      () => ActivityFiltersState(
        (s) => s.updatesFilters,
        (s, json) => s.updatesFilters = json,
      ),
    );
