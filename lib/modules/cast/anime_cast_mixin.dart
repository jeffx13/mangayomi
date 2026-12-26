import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/cast/cast_button.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/cast_media.dart';
import 'package:mangayomi/modules/cast/cast_screen.dart';
import 'package:mangayomi/modules/cast/cast_sheet.dart';
import 'package:mangayomi/modules/cast/cast_texts.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/widgets/player_title.dart';
import 'package:mangayomi/modules/cast/cast_picture.dart';
import 'package:mangayomi/modules/widgets/sleep_panel.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_bar_title.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// Casting, as the player sees it. The player's own video waits, paused,
/// while the TV plays; the episode, its place and its tracks stay here.
mixin AnimeCastMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T>, AnimeTrackSelectionMixin<T>
    implements CastHost {
  late final cast = CastController(this);

  bool get castIsTorrent;
  bool get castSoundOnly;
  ValueNotifier<Duration> get castPosition;
  ValueNotifier<Duration?> get castDuration;
  bool get castHasPrevious;
  bool get castHasNext;
  void castPrevious();
  void castNext();

  /// Whether Previous or Next stays in the file, by its chapters.
  bool castInChapters({required bool next});
  void castLeave();

  /// The title's page, as its name in the player leads to.
  void openTitle();

  /// The TV's video is at [status]: the place to save.
  void castMoved(CastStatus status);

  /// Changes with what [castSkip] says.
  Listenable get castSkipChanges;

  /// The TV played the episode to its end.
  void castEpisodeOver();

  /// What the lock screen shows may have changed.
  void castUpdateNowPlaying();

  /// An offer over the controls, such as to skip the opening.
  Widget castOffer();

  /// What the player's skip button does, sent to the TV.
  ShioriBarAction? castSkip(BuildContext context);

  /// The sleep timer's panel, set to its last time where none runs.
  Widget castSleepPanel();
  Widget castSpeedPanel();

  /// Opens the list of episodes, or the chapters of a file of sound.
  VoidCallback? castEpisodes(BuildContext context);

  StreamSubscription<bool>? _castPlaying;
  bool _castShown = false;

  void initCast() {
    cast.addListener(_onCast);
    // Whatever starts the video here while the TV has it, stops it again.
    _castPlaying = trackPlayer.stream.playing.listen((playing) {
      if (playing && cast.active) unawaited(trackPlayer.pause());
    });
  }

  void disposeCast() {
    cast.removeListener(_onCast);
    unawaited(_castPlaying?.cancel());
    cast.dispose();
  }

  void _onCast() {
    if (!mounted) return;
    // Picture-in-picture, for one, is off while casting.
    if (cast.active != _castShown) setState(() => _castShown = cast.active);
    castUpdateNowPlaying();
  }

  void _openCastSheet() =>
      unawaited(showCastSheet(context, cast, sound: castSoundOnly));

  Widget castButton() => isTv
      ? const SizedBox.shrink()
      : CastButton(cast: cast, onPressed: _openCastSheet);

  /// Over the player while casting.
  Widget castLayer() => ListenableBuilder(
    listenable: cast,
    builder: (context, _) {
      if (!cast.active) return const SizedBox.shrink();
      // A screen reader must not reach the player's controls underneath.
      return BlockSemantics(
        child: riv.Consumer(
          builder: (context, ref, _) {
            // The skip button's own length, changed by a hold on it.
            ref.watch(defaultSkipIntroLengthStateProvider);
            return ListenableBuilder(
              // What the skip button says and the moon beside it.
              listenable: Listenable.merge([
                castSkipChanges,
                playerSleep.minutes,
              ]),
              builder: (context, _) => CastScreen(
                cast: cast,
                title: PlayerTitle(
                  onTap: openTitle,
                  child: ChapterBarTitle(chapter: trackEpisode, onImage: true),
                ),
                sound: castSoundOnly,
                picture: CastPicture(episode: trackEpisode),
                skipSeconds: ref.watch(
                  defaultDoubleTapToSkipLengthStateProvider,
                ),
                onBack: castLeave,
                onDevices: _openCastSheet,
                onEpisodes: castEpisodes(context),
                skip: castSkip(context),
                sleepGlyph: SleepGlyph(playerSleep),
                sleepPanel: castSleepPanel,
                speedPanel: castSpeedPanel,
                onPrevious: castHasPrevious ? castPrevious : null,
                onNext: castHasNext ? castNext : null,
                previousIsChapter: castInChapters(next: false),
                nextIsChapter: castInChapters(next: true),
                offer: castOffer(),
              ),
            );
          },
        ),
      );
    },
  );

  @override
  Future<CastSource> castSource() async {
    final player = trackPlayer;
    if (player.state.duration <= Duration.zero) {
      try {
        await player.stream.duration
            .firstWhere((d) => d > Duration.zero)
            .timeout(const Duration(seconds: 15));
      } catch (_) {
        // What is known without it has to do.
      }
    }
    initializeDefaultSubtitleAndAudioTracks();
    final native = player.platform;
    Future<String?> property(String name) async {
      if (native is! NativePlayer) return null;
      try {
        final value = await native.getProperty(name);
        return value.isEmpty ? null : value;
      } catch (_) {
        return null;
      }
    }

    final video = selectedVideoPrefs.value!;
    final local = isLocalForTracks;
    final manga = trackEpisode.manga.value!;
    final subtitles = _castSubtitles = [
      for (final track in [...?firstVideoForTracks.subtitles])
        if (track.file?.isNotEmpty ?? false) sourceSubtitle(track),
    ];
    int? shown;
    final current = effectiveSubtitleTrack;
    if (current != null && current.id != 'no' && current.id != 'auto') {
      final at = subtitles.indexWhere(
        (s) =>
            s.id == current.id || s.title != null && s.title == current.title,
      );
      if (at >= 0) {
        shown = at;
      } else if (current.uri || current.data) {
        // One found online.
        shown = subtitles.length;
        subtitles.add(current);
      }
    }
    final picture =
        await property('current-tracks/video/albumart') != 'yes' &&
        await property('current-tracks/video/image') != 'yes';
    return CastSource(
      url: local ? firstVideoForTracks.originalUrl : video.videoTrack!.id,
      headers: local ? const {} : video.headers ?? const {},
      isLocal: local,
      isTorrent: castIsTorrent,
      container: await property('file-format'),
      videoCodec: picture ? await property('video-format') : null,
      pixelFormat:
          await property('video-params/hw-pixelformat') ??
          await property('video-params/pixelformat'),
      audioCodec: await property('audio-codec-name'),
      separateAudio: await property('current-tracks/audio/external') == 'yes',
      subtitles: [
        for (final s in subtitles) (s.title ?? s.language ?? s.id, s.id),
      ],
      subtitle: shown,
      title: manga.name ?? '',
      episode: trackEpisode.name ?? '',
      duration: player.state.duration > Duration.zero
          ? player.state.duration
          : castDuration.value,
      sound: castSoundOnly,
    );
  }

  var _castSubtitles = <SubtitleTrack>[];

  // The player's choice too: the other episodes go by it, and so does this
  // one back on the phone.
  @override
  void castSubtitlePicked(int? index) => unawaited(
    pickSubtitleTrack(
      index == null ? SubtitleTrack.no() : _castSubtitles[index],
    ),
  );

  @override
  Duration get castFrom => castPosition.value;

  @override
  bool get castWasPlaying => trackPlayer.state.playing;

  @override
  Future<void> castPauseHere() => trackPlayer.pause();

  @override
  void castAt(CastStatus status) => castMoved(status);

  @override
  void castFinished() => castEpisodeOver();

  @override
  void castReturned(Duration at, {required bool play}) {
    if (!mounted) return;
    castPosition.value = at;
    unawaited(() async {
      try {
        await trackPlayer.seek(at);
        if (play && mounted) await trackPlayer.play();
      } catch (_) {
        // The player closed.
      }
    }());
  }

  @override
  void castProblem(CastProblem problem) {
    if (!mounted) return;
    botToast(
      castProblemText(context.l10n, problem, sound: castSoundOnly),
      second: 5,
    );
  }
}
