import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/player/utils/video_filters.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'state_provider.g.dart';

/// [v] with every missing value defaulted and every value held in range.
PlayerSubtitleSettings _normalized(PlayerSubtitleSettings? v) {
  final d = PlayerSubtitleSettings();
  int color(int? value, int? fallback) => (value ?? fallback!).clamp(0, 255);
  final size = v?.fontSize;
  return PlayerSubtitleSettings(
    fontSize: size != null && size > 0 ? size.clamp(10, 120) : d.fontSize,
    useBold: v?.useBold ?? d.useBold,
    useItalic: v?.useItalic ?? d.useItalic,
    textColorA: color(v?.textColorA, d.textColorA),
    textColorR: color(v?.textColorR, d.textColorR),
    textColorG: color(v?.textColorG, d.textColorG),
    textColorB: color(v?.textColorB, d.textColorB),
    borderColorA: color(v?.borderColorA, d.borderColorA),
    borderColorR: color(v?.borderColorR, d.borderColorR),
    borderColorG: color(v?.borderColorG, d.borderColorG),
    borderColorB: color(v?.borderColorB, d.borderColorB),
    backgroundColorA: color(v?.backgroundColorA, d.backgroundColorA),
    backgroundColorR: color(v?.backgroundColorR, d.backgroundColorR),
    backgroundColorG: color(v?.backgroundColorG, d.backgroundColorG),
    backgroundColorB: color(v?.backgroundColorB, d.backgroundColorB),
    overrideAssSubtitles: v?.overrideAssSubtitles ?? d.overrideAssSubtitles,
  );
}

@riverpod
class SubtitleSettingsState extends _$SubtitleSettingsState {
  @override
  PlayerSubtitleSettings build() {
    ref.watch(settingsRowProvider);
    final stored = settingsRepository.current.playerSubtitleSettings;
    final fixed = _normalized(stored);
    if (stored == null ||
        jsonEncode(stored.toJson()) != jsonEncode(fixed.toJson())) {
      settingsRepository.update((s) => s.playerSubtitleSettings = fixed);
    }
    return fixed;
  }

  void set(PlayerSubtitleSettings value, bool end) {
    state = _normalized(value);
    if (end) {
      settingsRepository.update((s) => s.playerSubtitleSettings = state);
    }
  }

  void reset() {
    state = PlayerSubtitleSettings(
      overrideAssSubtitles: state.overrideAssSubtitles,
    );
    settingsRepository.update((s) => s.playerSubtitleSettings = state);
  }

  void setOverrideAss(bool value) {
    // On a copy: changing the current settings in place left the listeners'
    // previous value already switched, so none could tell it had changed.
    set(
      PlayerSubtitleSettings.fromJson(state.toJson())
        ..overrideAssSubtitles = value,
      true,
    );
  }
}

final overrideAssSubtitlesStateProvider = Provider<bool>((ref) {
  return ref.watch(
    subtitleSettingsStateProvider.select(
      (s) => s.overrideAssSubtitles ?? false,
    ),
  );
});

/// The player's picture adjustments, kept from one episode to the next.
@riverpod
class VideoFiltersState extends _$VideoFiltersState {
  @override
  Map<VideoFilter, int> build() {
    ref.watch(settingsRowProvider);
    return videoFiltersFrom(settingsRepository.current.playerVideoFilters);
  }

  /// Changes the value on screen; [save] keeps it, once a drag ends.
  void set(VideoFilter filter, int value) => state = {...state, filter: value};

  void reset() {
    state = {for (final filter in VideoFilter.values) filter: 0};
    save();
  }

  void save() => settingsRepository.update(
    (s) => s.playerVideoFilters = [
      for (final filter in VideoFilter.values) state[filter] ?? 0,
    ],
  );
}
