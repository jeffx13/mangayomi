import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

// UpdateError is an @embedded model on the Settings collection; re-export it so
// existing call sites can keep importing it from this provider.
export 'package:mangayomi/models/settings.dart' show UpdateError;

/// [errors] with the entries in [attempted] replaced by this run's [failures]:
/// one that succeeded is dropped, one outside the run keeps its failure.
List<UpdateError> mergeUpdateErrors(
  List<UpdateError> errors,
  Iterable<int> attempted,
  List<UpdateError> failures,
) {
  final tried = attempted.toSet();
  return [...errors.where((e) => !tried.contains(e.mangaId)), ...failures];
}

/// The library updates' failures, persisted on the Settings collection so
/// they can be reviewed on the [UpdateErrorsScreen] rather than only in a
/// transient dialog.
final updateErrorsProvider =
    NotifierProvider<UpdateErrorsNotifier, List<UpdateError>>(
      UpdateErrorsNotifier.new,
    );

class UpdateErrorsNotifier extends Notifier<List<UpdateError>> {
  @override
  List<UpdateError> build() =>
      settingsRepository.current.updateErrorsList ?? const [];

  /// Records an update run's results for the entries it [attempted]; the
  /// failures of the others stay.
  void merge(Iterable<int> attempted, List<UpdateError> failures) {
    state = mergeUpdateErrors(state, attempted, failures);
    _persist();
  }

  /// Drops a single entry (e.g. after the user migrated or handled it).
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
