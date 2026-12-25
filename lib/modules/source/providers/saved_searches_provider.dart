import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

// SavedSearch is an @embedded model on the Settings collection; re-export it so
// existing call sites can keep importing it from this provider.
export 'package:mangayomi/models/settings.dart' show SavedSearch;

/// Saved searches by source id, kept flat in Settings.
final savedSearchesProvider =
    NotifierProvider<SavedSearchesNotifier, Map<int, List<SavedSearch>>>(
      SavedSearchesNotifier.new,
    );

class SavedSearchesNotifier extends Notifier<Map<int, List<SavedSearch>>> {
  @override
  Map<int, List<SavedSearch>> build() {
    ref.watch(settingsRowProvider);
    final result = <int, List<SavedSearch>>{};
    final list = settingsRepository.current.savedSearchesList ?? const [];
    for (final s in list) {
      final id = s.sourceId;
      if (id == null) continue;
      (result[id] ??= []).add(s);
    }
    return result;
  }

  List<SavedSearch> forSource(int sourceId) => state[sourceId] ?? const [];

  void add(int sourceId, String name, String query) {
    final n = name.trim();
    final q = query.trim();
    if (n.isEmpty || q.isEmpty) return;
    final list = [
      ...forSource(sourceId).where((e) => e.name != n),
      SavedSearch(sourceId: sourceId, name: n, query: q),
    ];
    state = {...state, sourceId: list};
    _persist();
  }

  void remove(int sourceId, String name) {
    state = {
      ...state,
      sourceId: forSource(sourceId).where((e) => e.name != name).toList(),
    };
    _persist();
  }

  void _persist() {
    final flat = [for (final entry in state.values) ...entry];
    settingsRepository.update((s) => s.savedSearchesList = flat);
  }
}
