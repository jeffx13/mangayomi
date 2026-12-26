import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'player_audio_state_provider.g.dart';

@riverpod
class AudioPreferredLangState extends _$AudioPreferredLangState {
  @override
  String build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.audioPreferredLanguages ?? "";
  }

  void set(String value) {
    state = value;
    settingsRepository.update((s) => s.audioPreferredLanguages = value);
  }
}

@riverpod
class EnableAudioPitchCorrectionState
    extends _$EnableAudioPitchCorrectionState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.enableAudioPitchCorrection ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.enableAudioPitchCorrection = value);
  }
}

@riverpod
class AudioChannelState extends _$AudioChannelState {
  @override
  AudioChannel build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.audioChannels;
  }

  void set(AudioChannel value) {
    state = value;
    settingsRepository.update((s) => s.audioChannels = value);
  }
}

@riverpod
class VolumeBoostCapState extends _$VolumeBoostCapState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.volumeBoostCap ?? 30;
  }

  /// [end] saves it; while a slider moves, only the screen follows.
  void set(int value, {bool end = true}) {
    state = value;
    if (end) settingsRepository.update((s) => s.volumeBoostCap = value);
  }
}

@riverpod
class AudioDelayState extends _$AudioDelayState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.audioDelayMs ?? 0;
  }

  /// [end] saves it; while a slider moves, only the screen follows.
  void set(int value, {bool end = true}) {
    state = value;
    if (end) settingsRepository.update((s) => s.audioDelayMs = value);
  }
}
