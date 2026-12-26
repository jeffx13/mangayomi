import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/modules/reader_common/open_title_page.dart';
import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/cast/anime_cast_mixin.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/downloads/download_ahead.dart';
import 'package:mangayomi/modules/player/anime_stream_page.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_orientation_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_session_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_skip_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_sleep_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_stall_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/providers/auto_play_next_provider.dart';
import 'package:mangayomi/modules/player/utils/episode_end.dart';
import 'package:mangayomi/modules/player/utils/playback_media.dart';
import 'package:mangayomi/modules/player/utils/player_lifecycle.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/modules/player/utils/videos_ahead.dart';
import 'package:mangayomi/modules/player/widgets/up_next_card.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/modules/player/utils/server_choice.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/services/http/hls_proxy.dart';
import 'package:mangayomi/services/opened_videos.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

/// Which episode the player plays: opening its video, following it to its end
/// and going on to the one before or after.
mixin AnimeEpisodeMixin
    on
        riv.ConsumerState<AnimeStreamPage>,
        AnimePlayerSessionMixin,
        AnimeTrackSelectionMixin<AnimeStreamPage>,
        AnimePlaybackFailureMixin<AnimeStreamPage>,
        AnimeStallMixin<AnimeStreamPage>,
        AnimeSkipMixin<AnimeStreamPage>,
        AnimeSleepMixin<AnimeStreamPage>,
        AnimeCastMixin<AnimeStreamPage> {
  void sayOnLockScreen(String? notice);

  /// Looks for the comments and the subtitle of the episode now playing.
  void followSearches({bool again = false});

  /// Where the media being opened starts. One that never played leaves the
  /// player at 0, which is not where its replacement should begin.
  late Duration _start = position.value;

  @override
  Duration get placeInFile => record.reached ? position.value : _start;

  /// Whether it plays from its start on: until then its position is not where
  /// the viewer is, and nothing is skipped by it.
  bool _fromStart = false;

  /// Counts the openings: one overtaken while its stream was looked at is
  /// dropped.
  var _openings = 0;

  /// While that look goes on, the player speaks of the file before: 0 once it
  /// has stopped.
  bool _looking = false;

  /// Whether a stream's ads are looked for. Not beside a source's own sound
  /// files, which would no longer agree with a shortened picture.
  bool _mayHaveAds(String address) =>
      !isLocal &&
      !videos.any((v) => v.audios?.isNotEmpty ?? false) &&
      HlsProxyService.instance.looksForAds(address);

  /// Has the next one's stream looked at before its turn.
  void _lookAhead(VideoList next) {
    final (videos, isLocal, _, _) = next;
    if (isLocal || videos.isEmpty) return;
    final video = videoWithin(
      videos,
      videoOfQuality(
        videos,
        sourcePicks.quality,
        server: sourcePicks.heldServer,
      ),
      widget.heightCap,
    );
    if (HlsProxyService.instance.looksForAds(video.url)) {
      unawaited(HlsProxyService.instance.hasAds(video.url, video.headers));
    }
  }

  /// [replace] is for going on while the app is away: a stop in between would
  /// give up the sound output, which iOS may not give back there.
  Future<void> openMedia(
    VideoPrefs prefs, {
    Duration? from,
    bool play = true,
    bool replace = false,
  }) async {
    final opening = ++_openings;
    final start = _start = from ?? placeInFile;
    record.reached = _fromStart = false;
    var address = prefs.videoTrack!.id;
    openedThrough = null;
    if (_looking = _mayHaveAds(address)) {
      final proxy = HlsProxyService.instance;
      if (await proxy.hasAds(address, prefs.headers)) {
        address = openedThrough = await proxy.createUrl(
          address,
          prefs.headers ?? const {},
        );
      }
      if (!mounted || opening != _openings) return;
      _looking = false;
    }
    resetAudioFallbackState(resetRequestedLanguage: true);
    clearPlaybackFailure(opening: prefs.videoTrack!.id);
    final media = playbackMedia(
      address,
      isLocal: isLocal,
      httpHeaders: prefs.headers,
      // Even 0 is a seek to mpv, which loads a stream's first part again.
      start: start > Duration.zero ? start : null,
    );
    // Casting, it opens to wait here while the TV plays it.
    final mpv = player.platform;
    await (replace && !cast.active && mpv is NativePlayer
        ? mpv.open(media, replace: true)
        : player.open(media, play: play && !cast.active));
    if (cast.active) unawaited(cast.reload(start));
    unawaited(_seekIfAtBeginning(start));
    unawaited(syncActiveAudioTrackFromMpv());
    unawaited(syncActiveSubtitleTrackFromMpv());
  }

  @override
  Future<void> openMediaFromTrackSelection(
    VideoPrefs prefs, {
    bool play = true,
  }) => openMedia(prefs, play: play);

  /// Some media open at their beginning whatever [start] they were given.
  /// Only those are sought: a stream would load the same part twice.
  Future<void> _seekIfAtBeginning(Duration start) async {
    const beginning = Duration(seconds: 5), patience = Duration(seconds: 30);
    if (start <= beginning) return;
    try {
      await player.stream.duration
          .firstWhere((d) => d > Duration.zero)
          .timeout(patience);
      if (player.state.position >= beginning &&
          await player.stream.position.first.timeout(patience) >= beginning) {
        return;
      }
      if (mounted && start == _start) await player.seek(start);
    } catch (_) {
      // It never played, or the player closed.
    }
  }

  /// The seconds left, over the last ones, where the next episode is
  /// announced. Its own value, so the chip is not rebuilt for every frame.
  final endsIn = ValueNotifier<int?>(null);

  void onPlayerPosition(Duration at) {
    if (_looking) return;
    // Where the TV is counts, not the video waiting here.
    if (cast.active) return initializeDefaultSubtitleAndAudioTracks();
    _followPlace(at);
    final left = _followTo(at) - at;
    if (_fromStart &&
        player.state.playing &&
        at - _start >= const Duration(seconds: 1)) {
      notePlayed(at);
    }
    endsIn.value = left > Duration.zero && left <= upNextWindow
        ? (left.inMilliseconds / 1000).ceil()
        : null;
    _askAhead(left);
  }

  /// Follows the skips at [at] and returns where the episode is over.
  Duration _followTo(Duration at) {
    // Some media begin at 0 and are sought to their start from there.
    _fromStart =
        _fromStart ||
        at > Duration.zero && at >= _start - const Duration(seconds: 5);
    // A word's place inside an opening is not skipped before it is played.
    final looking = record.lookingFrom != null && !player.state.playing;
    return _fromStart && !looking
        ? followSkips(at)
        : total.value ?? Duration.zero;
  }

  void _followPlace(Duration at) {
    position.value = at;
    fileChapters.follow(at);
    followSleep();
    record.played(at, streamController);
    initializeDefaultSubtitleAndAudioTracks();
  }

  /// What the end of the episode does, done at the start of its ending.
  @override
  void endEpisode() {
    final length = total.value ?? Duration.zero;
    if (hasNextEpisode && goesOn) {
      position.value = length;
      unawaited(onCompleted(true));
    } else {
      skipSeek(length);
    }
  }

  @override
  void skipSeek(Duration to) =>
      cast.active ? cast.seek(to) : unawaited(player.seek(to));

  bool get hasNextEpisode => streamController.hasNextEpisode;

  /// The viewer chose to stay on this episode from the "up next" chip, so
  /// it does not roll on into the next one when it ends.
  final stayOnEpisode = ValueNotifier(false);

  /// The last episode played to its end: what to watch next is offered.
  final seriesOver = ValueNotifier(false);

  /// Whether the next episode follows this one by itself.
  bool get goesOn =>
      ref.read(autoPlayNextOf(sound: soundOnly)) &&
      !stayOnEpisode.value &&
      !playerSleep.atAnEnd;

  Future<void> onCompleted(bool completed) async {
    if (!mounted) return;
    if (!completed) {
      // Sought back, or another video opened.
      if (_ended) rememberHeard();
      seriesOver.value = _ended = false;
      if (!_offScreen && !cast.active && (!soundOnly || player.state.playing)) {
        record.watched.start();
      }
      return;
    }

    record.watched.stop();
    // Over: a count would stand while the next one is looked for.
    endsIn.value = null;
    final reported = total.value;
    final length = reported != null && reported > Duration.zero
        ? reported
        : player.state.duration;
    var ended = true;
    try {
      ended = await streamController.completeEpisode(
        length,
        reached: position.value,
        elapsedSeconds: record.watched.elapsed.inSeconds,
        soundOnly: soundOnly,
      );
    } catch (_) {}
    record.ended(position.value);
    if (!mounted) return;

    final hasNext = hasNextEpisode;
    final end = episodeEnd(
      ended: ended,
      hasNext: hasNext,
      goesOn: goesOn,
      completed: player.state.completed,
      tv: isTv,
    );
    switch (end) {
      case EpisodeEnd.brokeOff:
        // Once: the seek may land at the end again.
        if (playbackFailure.value == null && !isReloading) {
          // Play on a finished file starts it from 0, a place then saved.
          unawaited(player.seek(position.value));
          reportEarlyEnd(
            soundOnly
                ? context.l10n.file_ended_early
                : context.l10n.video_ended_early,
          );
        }
        return;
      case EpisodeEnd.next:
        return playOn();
      case EpisodeEnd.seriesOver || EpisodeEnd.stays:
        _ended = true;
        // The end of the file is that of its last chapter too.
        if (playerSleep.atAnEnd) playerSleep.fallAsleep();
        seriesOver.value = end == EpisodeEnd.seriesOver;
        if (seriesOver.value) {
          widget.session.forget();
          if (kept) return widget.session.end();
        } else if (hasNext) {
          rememberHeard(next: streamController.getNextEpisode());
        }
    }

    final isFullScreen = ref.read(fullscreenProvider);
    if (!hasNext && isDesktop && isFullScreen) {
      setFullScreen(value: false);
      ref.read(fullscreenProvider.notifier).state = false;
      widget.desktopFullScreenPlayer.call(false);
    }
  }

  /// Notes what is there again after a restart: this file, or [next] once this
  /// one is over.
  void rememberHeard({Chapter? next}) {}

  /// It played to its end and stayed there.
  bool _ended = false;

  /// Play on a file that ended goes on to the next, where there is one; it
  /// starts none over whose next is on its way.
  bool playOnFromEnd() {
    if (!player.state.completed) return false;
    if (fetchingFile.value) return true;
    if (!_ended || !backgroundHasNext) return false;
    _ended = false;
    playOn();
    return true;
  }

  /// Pause while the next file is on its way: Play asks for it again.
  bool stopFetching() {
    if (!fetchingFile.value) return false;
    videosAhead.drop();
    fetchingFile.value = false;
    _ended = player.state.completed;
    return true;
  }

  /// Whether the viewer is not looking at the page: picture-in-picture is on,
  /// the page is closed, or the app is away and builds nothing.
  bool get _offScreen =>
      pip.active || kept || !WidgetsBinding.instance.framesEnabled;

  @override
  bool get stallExpected =>
      _offScreen || cast.active || isLocal || tempPosition.value != null;

  /// The episode the page is to open once it is in sight again, and whether
  /// from its beginning.
  (Chapter, bool)? _episodeWhenBack;

  void playNextEpisode() => _goTo(streamController.getNextEpisode());
  void playPreviousEpisode() => _goTo(streamController.getPrevEpisode());

  /// Goes on by itself, or by Play at the end: from the next one's beginning.
  void playOn() => _goTo(streamController.getNextEpisode(), fromStart: true);

  /// On a page of its own, or in this player: while off screen or casting,
  /// which a new page would end, and from one file of sound to another.
  void _goTo(Chapter next, {bool fromStart = false}) {
    final away = _offScreen || cast.active;
    final book =
        soundOnly && !widget.isTorrent && next.mangaId == episode.mangaId;
    if (!away && !book) {
      unawaited(pushToNewEpisode(context, next, fromStart: fromStart));
    } else if (widget.isTorrent) {
      _episodeWhenBack = (next, fromStart);
    } else {
      cast.changing();
      unawaited(_playHere(next, fromStart: fromStart));
    }
  }

  /// Opens [next], picked by a button, a key or a list.
  void goToEpisode(Chapter next) => _goTo(next);

  // A torrent's other episodes wait for the viewer.
  bool get backgroundHasNext =>
      hasNextEpisode && !(widget.isTorrent && _offScreen);
  bool get backgroundHasPrevious =>
      streamController.hasPreviousEpisode && !(widget.isTorrent && _offScreen);

  void backgroundBackInSight() {
    final waiting = _episodeWhenBack;
    if (waiting == null || kept) return;
    _episodeWhenBack = null;
    final (next, fromStart) = waiting;
    if (mounted && !stayOnEpisode.value) {
      pushToNewEpisode(context, next, fromStart: fromStart);
    }
  }

  Future<void> mpvPushToNewEpisode(BuildContext context, Chapter next) async =>
      _goTo(next);

  late final videosAhead = VideosAhead(ref);

  /// Asks once the episode has little [left], or all of it is here, so that
  /// the next starts at once.
  void _askAhead(Duration left) {
    // Too old for their addresses by now: asked for anew.
    final stale = videosAhead.stale && !fetchingFile.value;
    if (stale) videosAhead.askedForNext = false;
    final length = total.value ?? Duration.zero;
    if (videosAhead.askedForNext ||
        length <= Duration.zero ||
        !player.state.playing ||
        left > const Duration(minutes: 3) &&
            player.state.buffer < length - const Duration(seconds: 2) ||
        widget.isTorrent ||
        !goesOn) {
      return;
    }
    videosAhead.askedForNext = true;
    if (hasNextEpisode && (stale || !videosAhead.waiting)) {
      unawaited(
        videosAhead
            .ask(streamController.getNextEpisode())
            .read()
            .then(_lookAhead, onError: (Object _) {}),
      );
    }
  }

  /// Off screen no page can be built, and another player would close
  /// picture-in-picture; a book goes from file to file in one page.
  Future<void> _playHere(Chapter next, {required bool fromStart}) async {
    final wasInPip = pip.active;
    final ended = player.state.completed;
    // Picked on screen, the one left stops at once.
    if (!_offScreen && !cast.active) unawaited(player.pause());
    playbackFailure.value = null;
    endsIn.value = null;
    fetchingFile.value = true;
    Object? problem;
    final task = beginIosBackgroundTask('Next episode');
    final source = videosAhead.ask(next);
    // False once the viewer left, played the ended one again, or it went on.
    bool wanted() =>
        mounted &&
        !_leaving &&
        videosAhead.holds(next) &&
        player.state.completed == ended;
    try {
      final (videos, isLocal, torrents, _) = await source.read();
      if (!wanted()) return;
      final closed =
          wasInPip && !pip.active && !WidgetsBinding.instance.framesEnabled;
      if (!closed && videos.isNotEmpty && torrents.isEmpty) {
        await _continueWith(
          next,
          videos,
          isLocal: isLocal,
          fromStart: fromStart,
        );
        return;
      }
      if (videos.isEmpty) {
        problem = localizedMessage((l10n) => l10n.video_list_empty);
      }
    } catch (error) {
      problem = error;
    } finally {
      if (mounted && (!videosAhead.waiting || videosAhead.holds(next))) {
        fetchingFile.value = false;
      }
      // Held until it plays: iOS suspends an app that is silent too long.
      unawaited(
        player.stream.position
            .firstWhere((p) => p > Duration.zero)
            .timeout(const Duration(seconds: 25))
            .catchError((_) => Duration.zero)
            .whenComplete(() => task.then(endIosBackgroundTask)),
      );
    }
    if (!wanted()) return;
    final offline = problem != null && await hasNoConnection();
    if (!mounted || !wanted()) return;
    videosAhead.drop();
    cast.unchanged();
    final onScreen = !kept && WidgetsBinding.instance.framesEnabled;
    if (problem != null) {
      AppLogger.log('[player] the next file did not come: $problem');
      final said = offline
          ? localizedMessage((l10n) => l10n.no_internet)
          : failureInWords(problem);
      if (!onScreen) sayOnLockScreen(said);
      // A book, or a video on a TV, stays on the file it has, and says why.
      // Play asks for the next one again instead of starting the one that
      // ended over.
      if (soundOnly || cast.active) {
        // The failure's card lies under the cast screen.
        if (cast.active) botToast(said);
        _ended = ended;
        playbackFailure.value = (
          reason: '$problem',
          said: said,
          retry: _askNextAgain = () => _goTo(next, fromStart: fromStart),
          other: null,
          playOther: null,
        );
        return;
      }
    }
    if (onScreen) {
      pushToNewEpisode(context, next, fromStart: fromStart);
    } else {
      _episodeWhenBack = (next, fromStart);
    }
  }

  /// The way out of the last failure of a next file.
  VoidCallback? _askNextAgain;

  bool get nextFailed =>
      _askNextAgain != null && playbackFailure.value?.retry == _askNextAgain;

  @override
  bool get failedOnline => nextFailed || super.failedOnline;

  @override
  void reopen() => nextFailed ? playbackFailure.value!.retry() : super.reopen();

  /// Goes on to [next] in this player, as a new page would start it.
  Future<void> _continueWith(
    Chapter next,
    List<vid.Video> nextVideos, {
    required bool isLocal,
    required bool fromStart,
  }) async {
    // Paused, the last one reports no position that would be taken for the
    // next one's.
    await player.pause();
    // Gone on already: Next was pressed while its videos were on their way.
    if (!mounted || episode.id == next.id) return;
    saveProgress(history: true);
    streamController.keepAliveLink?.close();
    videosAhead.take();
    _episodeWhenBack = null;

    episode = next;
    videos = nextVideos;
    this.isLocal = isLocal;
    streamController = ref.read(
      animeStreamControllerProvider(episode: next).notifier,
    );
    widget.onEpisodeChanged(next);

    final handed = AnimePlayerSessionMixin.startsAt;
    AnimePlayerSessionMixin.startsAt = null;
    final start = handed?.$1 == next.id
        ? handed!.$2
        : fromStart
        ? Duration.zero
        : streamController.getCurrentPosition();
    cast.changing(to: start);
    position.value = start;
    _ended = false;
    sayOnLockScreen(null);
    total.value = null;
    endsIn.value = null;
    stayOnEpisode.value = false;
    record.restart();
    resetSkips();
    resetStall();
    resetReload();
    scrubPreview.close();
    serverQuality = null;
    fileChapters.clear();
    activeSubtitleTrack = null;
    activeAudioTrack = null;
    initSubtitleAndAudio = true;
    final quality = sourcePicks.quality;
    video.value = firstPrefs;
    sourcePicks.quality = quality;
    setState(() {});
    AppLogger.log('[player] on to another file in the same player');

    await openMedia(video.value!, from: start, replace: true);
    unawaited(PendingDownloadDeletions.flush());
    if (!mounted) return;
    // Now that the player has let go of the last one's length and tracks.
    followSearches(again: true);
    unawaited(lookUpSkips());
    discord?.showChapterDetails(ref, next);
    downloadAhead(ref, next);
  }

  /// Once the page is on its way out, for another episode or for good.
  bool _leaving = false;
  bool videoTextureVisible = true;

  Future<void> pushToNewEpisode(
    BuildContext context,
    Chapter next, {
    bool fromStart = false,
  }) async {
    if (_leaving) return;
    _leaving = true;
    AnimePlayerSessionMixin.startsOver = fromStart ? next.id : null;
    widget.desktopFullScreenPlayer.call(ref.read(fullscreenProvider));
    widget.onEpisodeReplacement();
    // Before the controls go with the video: they hand the brightness on.
    ReaderChapterNavigation.markNavigatingToChapter();
    await _retireVideoTexture();
    if (!context.mounted) return ReaderChapterNavigation.reset();
    pushReplacementMangaReaderView(context: context, chapter: next);
  }

  Future<void> _retireVideoTexture() async {
    if (!videoTextureVisible || !mounted) return;
    await retirePlaybackSurface(
      hideSurface: () {
        if (mounted) setState(() => videoTextureVisible = false);
      },
      waitForFrame: () => WidgetsBinding.instance.endOfFrame,
    );
  }

  /// Whether the sound goes on once the page is closed.
  bool get goesOnWithoutPage;

  /// The page closed, and the player goes on.
  void letGoOfPage() => _leaving = false;

  /// The title's page, left to as by the back button.
  @override
  void openTitle() => unawaited(
    // A file played from Files has no page of its own.
    goBackToDetail(toTitle: !isOpenedVideo(episode.manga.value)),
  );

  Future<void> goBackToDetail({bool toTitle = false}) async {
    if (_leaving) return;
    _leaving = true;
    if (isDesktop && ref.read(fullscreenProvider)) {
      final isFullScreen = await setFullScreen(value: false);
      if (mounted) {
        ref.read(fullscreenProvider.notifier).state = isFullScreen;
        widget.desktopFullScreenPlayer.call(isFullScreen);
      }
    }
    restoreSystemUI();
    // The page of a book that plays on slides away as it is.
    if (!goesOnWithoutPage) await _retireVideoTexture();
    if (!mounted) return;
    forgetPlayerFullscreen();
    if (toTitle) {
      // The title's page may take this one's place, which is no pop.
      widget.session.leave();
      openTitlePage(context, episode.mangaId!);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  bool get castHasPrevious =>
      streamController.hasPreviousEpisode || fileChapters.apply;
  @override
  bool get castHasNext => hasNextEpisode || fileChapters.has(next: true);
  @override
  bool castInChapters({required bool next}) => fileChapters.has(next: next);
  @override
  void castPrevious() {
    if (fileChapters.go(next: false)) return;
    if (streamController.hasPreviousEpisode) playPreviousEpisode();
  }

  @override
  void castNext() {
    if (fileChapters.go(next: true)) return;
    if (hasNextEpisode) playNextEpisode();
  }

  @override
  void castLeave() => unawaited(goBackToDetail());

  @override
  void castMoved(CastStatus status) {
    if (status.duration case final length? when length > Duration.zero) {
      total.value = length;
    }
    // Time watched is counted while the TV plays.
    final paused = record.watched.isRunning && !status.playing;
    status.playing ? record.watched.start() : record.watched.stop();
    _followPlace(status.position);
    if (paused) saveProgressNow();
    _askAhead(_followTo(status.position) - status.position);
  }

  @override
  Future<void> castPauseHere() {
    // The TV starts here, and may report other places on the way.
    _start = position.value;
    _fromStart = false;
    return super.castPauseHere();
  }

  @override
  void castReturned(Duration at, {required bool play}) {
    super.castReturned(at, play: play);
    // Counted again as here: a video for as long as it is on screen.
    (soundOnly ? play : !_offScreen)
        ? record.watched.start()
        : record.watched.stop();
  }

  @override
  void castEpisodeOver() {
    position.value = total.value ?? position.value;
    unawaited(onCompleted(true));
  }

  void disposeEpisodes() {
    stayOnEpisode.dispose();
    seriesOver.dispose();
    endsIn.dispose();
  }
}
