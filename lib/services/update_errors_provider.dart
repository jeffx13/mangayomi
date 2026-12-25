import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

// Exported for the callers that import it from here.
export 'package:mangayomi/models/settings.dart' show UpdateError;

/// One that succeeded is dropped; one outside the run stays.
List<UpdateError> mergeUpdateErrors(
  List<UpdateError> errors,
  Iterable<int> attempted,
  List<UpdateError> failures,
) {
  final tried = attempted.toSet();
  return [...errors.where((e) => !tried.contains(e.mangaId)), ...failures];
}

/// Stored in the settings, so that they outlast the dialog.
final updateErrorsProvider =
    NotifierProvider<UpdateErrorsNotifier, List<UpdateError>>(
      UpdateErrorsNotifier.new,
    );

class UpdateErrorsNotifier extends Notifier<List<UpdateError>> {
  @override
  List<UpdateError> build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.updateErrorsList ?? const [];
  }

  void merge(Iterable<int> attempted, List<UpdateError> failures) {
    state = mergeUpdateErrors(state, attempted, failures);
    _persist();
  }

  void remove(int mangaId) {
    if (!state.any((e) => e.mangaId == mangaId)) return;
    state = state.where((e) => e.mangaId != mangaId).toList();
    _persist();
  }

  /// Drops the entries of titles no longer in the library.
  void prune() {
    final inLibrary = {
      for (final manga in mangaRepository.getAllByIds([
        for (final e in state) e.mangaId,
      ]).nonNulls)
        if (manga.favorite ?? false) manga.id,
    };
    if (state.every((e) => inLibrary.contains(e.mangaId))) return;
    state = [
      for (final e in state)
        if (inLibrary.contains(e.mangaId)) e,
    ];
    _persist();
  }

  void clear() {
    state = [];
    _persist();
  }

  void _persist() {
    settingsRepository.update((s) => s.updateErrorsList = [...state]);
  }
}
