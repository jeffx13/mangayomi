import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'player_state_provider.g.dart';

@riverpod
class DefaultSubtitleLangState extends _$DefaultSubtitleLangState {
  @override
  Locale build() {
    ref.watch(settingsRowProvider);
    return Locale(
      _getLocale()!.languageCode ?? "en",
      _getLocale()!.countryCode ?? "",
    );
  }

  L10nLocale? _getLocale() {
    return settingsRepository.current.defaultSubtitleLang ??
        L10nLocale(languageCode: "en", countryCode: "");
  }

  void setLocale(Locale locale) async {
    settingsRepository.update(
      (s) => s.defaultSubtitleLang = L10nLocale(
        languageCode: locale.languageCode,
        countryCode: locale.countryCode,
      ),
    );
    state = locale;
  }
}

@riverpod
class MarkEpisodeAsSeenTypeState extends _$MarkEpisodeAsSeenTypeState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.markEpisodeAsSeenType ?? 85;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.markEpisodeAsSeenType = value);
  }
}

@riverpod
class DefaultSkipIntroLengthState extends _$DefaultSkipIntroLengthState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.defaultSkipIntroLength ?? 85;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.defaultSkipIntroLength = value);
  }
}

@riverpod
class DefaultDoubleTapToSkipLengthState
    extends _$DefaultDoubleTapToSkipLengthState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.defaultDoubleTapToSkipLength ?? 10;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.defaultDoubleTapToSkipLength = value);
  }
}

@riverpod
class DefaultPlayBackSpeedState extends _$DefaultPlayBackSpeedState {
  @override
  double build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.defaultPlayBackSpeed ?? 1.0;
  }

  void set(double value) {
    state = value;
    settingsRepository.update((s) => s.defaultPlayBackSpeed = value);
  }
}

/// The slider every speed is set with: of a video, an audiobook and the voice.
typedef SpeedScale = ({double step, double slowest, double fastest});

extension SpeedSteps on SpeedScale {
  double _within(double speed) =>
      double.parse(speed.clamp(slowest, fastest).toStringAsFixed(2));

  /// The step nearest to [speed].
  double nearest(double speed) => _within((speed / step).round() * step);

  /// The step after [speed], or before it.
  double next(double speed, {required bool faster}) {
    // A step's own speed is not quite one of them, as sums go.
    const nearly = 0.001;
    final at = speed / step;
    return _within(
      (faster ? (at + nearly).floor() + 1 : (at - nearly).ceil() - 1) * step,
    );
  }
}

@riverpod
class SpeedScaleState extends _$SpeedScaleState {
  @override
  SpeedScale build() {
    ref.watch(settingsRowProvider);
    final now = settingsRepository.current;
    return (
      step: now.speedStep ?? 0.1,
      slowest: now.speedSlowest ?? 0.5,
      fastest: now.speedFastest ?? 3,
    );
  }

  void set(SpeedScale scale) {
    state = scale;
    settingsRepository.update(
      (s) => s
        ..speedStep = scale.step
        ..speedSlowest = scale.slowest
        ..speedFastest = scale.fastest,
    );
  }
}

/// The minutes a sleep timer was last set to, of the player and of the voice.
@riverpod
class SleepMinutesState extends _$SleepMinutesState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.sleepMinutes ?? 30;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.sleepMinutes = value);
  }
}

@riverpod
class FullScreenPlayerState extends _$FullScreenPlayerState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.fullScreenPlayer ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.fullScreenPlayer = value);
  }
}

@riverpod
class EnableAniSkipState extends _$EnableAniSkipState {
  // Never set, it goes with skipping automatically, which is where the times
  // are wanted.
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.enableAniSkip ??
        ref.watch(enableAutoSkipStateProvider);
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.enableAniSkip = value);
  }
}

@riverpod
class WebEpisodeInfoState extends _$WebEpisodeInfoState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.webEpisodeInfo ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.webEpisodeInfo = value);
  }
}

@riverpod
class BlurUnwatchedPicturesState extends _$BlurUnwatchedPicturesState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.blurUnwatchedPictures ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.blurUnwatchedPictures = value);
  }
}

@riverpod
class EnableAutoSkipState extends _$EnableAutoSkipState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.enableAutoSkip ?? false;
  }

  /// Off again, it leaves AniSkip on for the Skip button.
  void set(bool value) {
    state = value;
    settingsRepository.update((s) {
      s.enableAutoSkip = value;
      if (value) s.enableAniSkip ??= true;
    });
  }
}

@riverpod
class AniSkipTimeoutLengthState extends _$AniSkipTimeoutLengthState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.aniSkipTimeoutLength ?? 5;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.aniSkipTimeoutLength = value);
  }
}

@riverpod
class UseLibassState extends _$UseLibassState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.useLibass ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.useLibass = value);
  }
}

@riverpod
class UseMpvConfigState extends _$UseMpvConfigState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.useMpvConfig ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.useMpvConfig = value);
  }
}

@riverpod
class ForceLandscapePlayerState extends _$ForceLandscapePlayerState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.forceLandscapePlayer ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.forceLandscapePlayer = value);
  }
}

@riverpod
class RememberPlayerVolumeState extends _$RememberPlayerVolumeState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.rememberPlayerVolume ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.rememberPlayerVolume = value);
  }
}

@riverpod
class PipOnLeaveState extends _$PipOnLeaveState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.pipOnLeave ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.pipOnLeave = value);
  }
}

@riverpod
class KeepAudioInBackgroundState extends _$KeepAudioInBackgroundState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.keepAudioInBackground ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.keepAudioInBackground = value);
  }
}

@riverpod
class ScrubPicturesState extends _$ScrubPicturesState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.scrubPictures ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.scrubPictures = value);
  }
}

@riverpod
class SkipStreamAdsState extends _$SkipStreamAdsState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.skipStreamAds ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.skipStreamAds = value);
  }
}

@riverpod
class AutoServerState extends _$AutoServerState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.autoServer ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.autoServer = value);
  }
}

@riverpod
class StreamStatsState extends _$StreamStatsState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.streamStats ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.streamStats = value);
  }
}

@riverpod
class MobileDataHeightState extends _$MobileDataHeightState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.mobileDataHeight ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.mobileDataHeight = value);
  }
}

@riverpod
class RememberPlayerBrightnessState extends _$RememberPlayerBrightnessState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.rememberPlayerBrightness ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.rememberPlayerBrightness = value);
  }
}

/// The player's fit, kept from one episode to the next.
@riverpod
class PlayerVideoFitState extends _$PlayerVideoFitState {
  @override
  BoxFit build() {
    ref.watch(settingsRowProvider);
    final name = settingsRepository.current.playerVideoFit;
    return BoxFit.values.firstWhere(
      (fit) => fit.name == name,
      orElse: () => BoxFit.contain,
    );
  }

  void set(BoxFit value) {
    if (value == state) return;
    state = value;
    settingsRepository.update((s) => s.playerVideoFit = value.name);
  }
}

/// Whether a subtitle track is turned on when an episode starts.
@riverpod
class SubtitlesOnByDefaultState extends _$SubtitlesOnByDefaultState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.subtitlesOnByDefault ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.subtitlesOnByDefault = value);
  }
}

@riverpod
class DanmakuOptionsState extends _$DanmakuOptionsState {
  @override
  DanmakuOptions build() {
    ref.watch(settingsRowProvider);
    final saved = settingsRepository.current.danmakuOptions;
    return saved == null
        ? DanmakuOptions()
        : DanmakuOptions.fromJson(jsonDecode(saved));
  }

  void set(void Function(DanmakuOptions options) change) {
    final next = DanmakuOptions.fromJson(state.toJson());
    change(next);
    _save(next);
  }

  /// Resets to the defaults, keeping Show danmaku and the download choice.
  void reset() => _save(
    DanmakuOptions()
      ..enabled = state.enabled
      ..download = state.download,
  );

  void _save(DanmakuOptions options) {
    state = options;
    settingsRepository.update(
      (s) => s.danmakuOptions = jsonEncode(options.toJson()),
    );
  }
}
