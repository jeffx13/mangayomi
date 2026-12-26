import 'dart:ffi' show Pointer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/player/providers/state_provider.dart';
import 'package:mangayomi/modules/player/utils/mpv_subtitle_options.dart';
import 'package:mangayomi/modules/player/utils/patient_mpv.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/utils/video_filters.dart';
import 'package:mangayomi/providers/player_audio_state_provider.dart';
import 'package:mangayomi/providers/player_decoder_state_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:media_kit/generated/libmpv/bindings.dart' as generated;
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// Stands in for mpv where a test builds the page.
@visibleForTesting
PlatformPlayer Function()? debugPlatformPlayer;

/// How mpv is set up for one page of the player, by the settings as they are
/// when it opens and by what the series has of its own.
class PlayerSetup {
  PlayerSetup(this._ref, this._picks, this._mpvDirectory);

  final riv.WidgetRef _ref;
  final SeriesPicks _picks;
  final Directory? _mpvDirectory;

  late final useLibass = _ref.read(useLibassStateProvider);
  late final useMpvConfig = _ref.read(useMpvConfigStateProvider);
  late final audioLanguages = _ref.read(audioPreferredLangStateProvider);
  late final int audioDelayMs =
      _picks.audioDelayMs ?? _ref.read(audioDelayStateProvider);
  late final _hardwareAccel = _ref.read(enableHardwareAccelStateProvider);
  late final softwareVideoOutput = isSoftwareVideoOutput(
    isAndroid: isAndroid,
    hardwareAcceleration: _hardwareAccel,
  );

  /// Read once the player starts: dispose() can no longer use ref.
  late final rememberVolume = _ref.read(rememberPlayerVolumeStateProvider);

  Player createPlayer(
    Future<void> Function(Pointer<generated.mpv_event> event) onEvent,
  ) {
    final debanding = _ref.read(debandingStateProvider);
    final yuv420p = _ref.read(useYUV420PStateProvider);
    final pitchCorrection = _ref.read(enableAudioPitchCorrectionStateProvider);
    final channel = _ref.read(audioChannelStateProvider);
    final boostCap = _ref.read(volumeBoostCapStateProvider);
    final volume = rememberVolume
        ? settingsRepository.current.playerVolume
        : null;
    return PlaysOnPlayer(
      platformPlayer: debugPlatformPlayer?.call(),
      configuration: PlayerConfiguration(
        libass: useLibass,
        config: true,
        configDir: useMpvConfig ? _mpvDirectory?.path ?? "" : "",
        options: {
          "vf": ?videoFilterChain(
            cpuDeband: debanding == DebandingType.cpu,
            yuv420p: yuv420p,
          ),
          if (debanding == DebandingType.gpu) "deband": "yes",
          if (audioLanguages.isNotEmpty) "alang": audioLanguages,
          "audio-pitch-correction": pitchCorrection ? "yes" : "no",
          "volume-max": "${boostCap + 100}",
          if (audioDelayMs != 0) "audio-delay": "${audioDelayMs / 1000}",
          if ((_picks.subDelayMs ?? 0) != 0)
            "sub-delay": "${_picks.subDelayMs! / 1000}",
          if ((_picks.subSpeed ?? 1) != 1) "sub-speed": "${_picks.subSpeed}",
          ...videoFilterOptions(_ref.read(videoFiltersStateProvider)),
          // On a desktop the volume is the player's own; a phone's is the
          // system's, which the mobile controls restore.
          if (isDesktop && volume != null) "volume": "${volume.round()}",
          if (channel != AudioChannel.reverseStereo)
            "audio-channels": channel.mpvName,
          if (channel == AudioChannel.reverseStereo) "af": channel.mpvName,
          if (useLibass)
            ...mpvInitialSubtitleOptions(
              _ref.read(subtitleSettingsStateProvider),
            ),
        },
        observeProperties: {
          for (final name in _scriptNodes)
            name: generated.mpv_format.MPV_FORMAT_NODE,
          "user-data/mangayomi/current_chapter":
              generated.mpv_format.MPV_FORMAT_INT64,
        },
        eventHandler: onEvent,
      ),
    );
  }

  VideoController createController(Player player) {
    final gpuNext = _ref.read(useGpuNextStateProvider);
    return VideoController(
      player,
      configuration: VideoControllerConfiguration(
        hwdec: _ref.read(hwdecModeStateProvider()),
        enableHardwareAcceleration: _hardwareAccel,
        vo: isAndroid
            ? gpuNext
                  ? "gpu-next"
                  : "gpu"
            : "libmpv",
      ),
    );
  }
}

/// A player whose Play asks [playOn] first: at the end of a file mpv would
/// start the same one again, from a button, a key or the headphones alike.
class PlaysOnPlayer extends Player {
  PlaysOnPlayer({
    required PlayerConfiguration configuration,
    PlatformPlayer? platformPlayer,
  }) : super(
         platformPlayer:
             platformPlayer ?? PatientMpv(configuration: configuration),
       );

  /// True where it went on to the next file instead.
  bool Function()? playOn;

  @override
  Future<void> play() async {
    if (playOn?.call() ?? false) return;
    await super.play();
  }

  @override
  Future<void> playOrPause() async {
    if (playOn?.call() ?? false) return;
    await super.playOrPause();
  }
}

/// What the player's Lua scripts set for the app to read.
const _scriptNodes = [
  "user-data/aniyomi/show_text",
  "user-data/aniyomi/set_button_title",
  "user-data/aniyomi/reset_button_title",
  "user-data/aniyomi/toggle_button",
  "user-data/aniyomi/switch_episode",
  "user-data/aniyomi/pause",
  "user-data/aniyomi/seek_by",
  "user-data/aniyomi/seek_to",
  "user-data/aniyomi/seek_by_with_text",
  "user-data/aniyomi/seek_to_with_text",
  "user-data/aniyomi/launch_int_picker",
  "user-data/mangayomi/chapter_titles",
  "user-data/mangayomi/selected_shader",
];
