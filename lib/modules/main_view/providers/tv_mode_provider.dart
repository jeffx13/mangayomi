import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';

// Android TV preferences, stored on the Settings collection. A null field means
// "auto" (follow the default below); a stored bool is an explicit override.

/// Anime only, on by default on a TV; the user can override it, so a wrong
/// detection never hides manga for good.
final animeOnlyTvModeProvider = NotifierProvider<AnimeOnlyTvMode, bool>(
  AnimeOnlyTvMode.new,
);

class AnimeOnlyTvMode extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.tvAnimeOnlyOverride ?? isTv;
  }

  /// Explicitly turns the anime-only layout on/off and persists the choice.
  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.tvAnimeOnlyOverride = value);
  }
}

/// True for the TV player, false for the desktop one.
final tvPlayerStyleProvider = NotifierProvider<TvPlayerStyle, bool>(
  TvPlayerStyle.new,
);

class TvPlayerStyle extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.tvPlayerStyle ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.tvPlayerStyle = value);
  }
}

/// True for the TV home of rows, false for the cover grid.
final tvHomeStyleProvider = NotifierProvider<TvHomeStyle, bool>(
  TvHomeStyle.new,
);

class TvHomeStyle extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.tvHomeStyle ?? isTv;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.tvHomeStyle = value);
  }
}

/// A title can appear in several genre rows, so they can be switched off.
final tvHomeGenreRowsProvider = NotifierProvider<TvHomeGenreRows, bool>(
  TvHomeGenreRows.new,
);

class TvHomeGenreRows extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.tvHomeGenreRows ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.tvHomeGenreRows = value);
  }
}
