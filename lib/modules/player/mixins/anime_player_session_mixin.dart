import 'dart:async';
import 'dart:ffi' show Pointer;

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/modules/player/utils/server_choice.dart';
import 'package:mangayomi/modules/player/anime_stream_page.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_background_mixin.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/utils/playback_media.dart';
import 'package:mangayomi/modules/player/utils/player_labels.dart';
import 'package:mangayomi/modules/player/utils/player_lock.dart';
import 'package:mangayomi/modules/player/utils/player_pip.dart';
import 'package:mangayomi/modules/player/utils/player_setup.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/scrub_preview.dart';
import 'package:mangayomi/modules/player/utils/seek_clamp.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/modules/player/utils/watch_record.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/generated/libmpv/bindings.dart' as generated;
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:shiori/shiori.dart';

/// What one page of the player holds: mpv, the episode in it, its videos and
/// the place in it. The page's other parts read all of that from here.
mixin AnimePlayerSessionMixin on riv.ConsumerState<AnimeStreamPage> {
  late final seriesPicks = SeriesPicks.of(widget.episode.mangaId);
  late final sourcePicks = SeriesPicks.ofSource(widget.episode.mangaId);
  late final setup = PlayerSetup(ref, seriesPicks, widget.mpvDirectory);
  late final Player player = setup.createPlayer(handleMpvEvents);
  late final VideoController videoController;
  GlobalKey<VideoState> videoKey = GlobalKey<VideoState>();
  Future<void> handleMpvEvents(Pointer<generated.mpv_event> event);

  /// The episode in the player: the page's, or the one it went on to while
  /// off screen.
  late Chapter episode = widget.episode;
  late List<vid.Video> videos = widget.videos;
  late bool isLocal = widget.isLocal;
  late AnimeStreamController streamController = ref.read(
    animeStreamControllerProvider(episode: episode).notifier,
  );
  final record = WatchRecord();

  /// Whether a book plays on with its page closed.
  bool get kept => widget.session.isKept;

  /// Discord is told by the page: a reader may be open over a kept book.
  DiscordRPC? get discord => kept ? null : discordRpc;

  /// Whether the file has sound and no picture, as an audiobook's, until mpv
  /// has told its tracks by what is known before. Null where nothing says.
  late bool? sound = saidToBeSound(
    widget.episode,
    address: isLocal ? firstVideo.originalUrl : firstVideo.url,
    isLocal: isLocal,
  );

  /// Its cover shows in place of a picture.
  bool get soundOnly => sound ?? false;

  /// The quality of a video gone on to by another way than a pick.
  String? get serverQuality;

  int get heightCap => widget.heightCap;

  /// The video the episode starts with; Retry's fresh links replace it.
  vid.Video get firstVideo {
    if (isLocal) return videos.first;
    final chosen = videoOfQuality(
      videos,
      serverQuality ?? sourcePicks.quality,
      server: sourcePicks.heldServer,
    );
    // One switched to was the viewer's choice.
    return serverQuality == null
        ? videoWithin(videos, chosen, widget.heightCap)
        : chosen;
  }

  VideoPrefs get firstPrefs => VideoPrefs(
    videoTrack: VideoTrack(
      isLocal ? firstVideo.originalUrl : firstVideo.url,
      firstVideo.quality,
      firstVideo.quality,
    ),
    headers: firstVideo.headers,
  );
  late final ValueNotifier<VideoPrefs?> video = ValueNotifier(firstPrefs);

  /// The file gone on to by itself, whose new page starts it at its
  /// beginning; one picked opens at its place.
  static int? startsOver;

  /// The file that is to start where another source's copy of it stood.
  static (int, Duration)? startsAt;
  late final Duration? _handedPlace = () {
    final handed = tappedPlace ?? startsAt;
    tappedPlace = startsAt = null;
    return handed?.$1 == widget.episode.id ? handed?.$2 : null;
  }();
  late final bool startsAfresh = () {
    final afresh = startsOver == widget.episode.id;
    startsOver = null;
    return afresh;
  }();

  /// A saved word's time, which the episode opens at, paused.
  late final lookedAt = timeOfPlace(takePendingPlace(widget.episode.id));
  late final position = ValueNotifier(
    startsAfresh
        ? Duration.zero
        : lookedAt ?? _handedPlace ?? streamController.getCurrentPosition(),
  );

  /// The subtitle lines the app works with itself.
  late final lines = PlayerLines(
    player: player,
    picks: seriesPicks,
    useLibass: setup.useLibass,
    learning: () => ref.read(learningProvider),
    mpv: ref.read(linesMpvProvider)(player),
  );
  final total = ValueNotifier<Duration?>(null);

  /// Where a finger or a seek is taking it, while it has not got there.
  final tempPosition = ValueNotifier<Duration?>(null);
  final playbackSpeed = ValueNotifier(1.0);
  late final fit = ValueNotifier(ref.read(playerVideoFitStateProvider));
  final chapterMarks = ValueNotifier<List<(String, int)>>([]);
  final currentChapterMark = ValueNotifier<int?>(null);
  late final fileChapters = ChapterSteps(
    marks: chapterMarks,
    current: currentChapterMark,
    soundOnly: () => soundOnly,
    player: player,
    remote: () => backgroundRemote,
    onRanOut: () {
      if (playerSleep.value?.end == SleepEnd.chapter) playerSleep.fallAsleep();
    },
  );

  /// What mpv found inside a file of sound, for the title's page.
  void keepFileChapters() {
    final found = fileChapters.chapters;
    if (found.length > 1 && isLocal && episode.mangaId != null) {
      BookVoice.instance.keepMarks({episode: found});
    }
  }

  final selectedShader = ValueNotifier("");
  final customButton = ValueNotifier<ActiveCustomButton?>(null);
  final customButtons = ValueNotifier<List<CustomButton>?>(null);

  /// The autoplay switch in the settings, mirroring its provider.
  final autoplayNext = ValueNotifier(true);
  late final subDelayController = TextEditingController(
    text: '${seriesPicks.subDelayMs ?? 0}',
  );
  late final subSpeedController = TextEditingController(
    text: (seriesPicks.subSpeed ?? 1).toStringAsFixed(2),
  );
  late final audioDelayController = TextEditingController(
    text: "${setup.audioDelayMs}",
  );

  /// Another file is being asked for, to be opened in this player.
  final fetchingFile = ValueNotifier(false);

  /// Bumped on each d-pad key so the controls reveal themselves on a remote.
  final revealControls = ValueNotifier(0);

  /// Whether the player's buttons show.
  final controlsShown = ValueNotifier(false);
  final pip = PlayerPip();

  /// Where the stream playing is read from, when not from its own address.
  String? openedThrough;
  late final scrubPreview = ScrubPreview(_scrubSource);

  /// The video the pictures under a dragging finger are taken from, or null
  /// where there are none: switched off, a torrent, sound only, or live.
  (Media, double)? _scrubSource() {
    final track = video.value?.videoTrack;
    if (track == null ||
        widget.isTorrent ||
        soundOnly ||
        !ref.read(scrubPicturesStateProvider) ||
        player.state.duration <= Duration.zero) {
      return null;
    }
    // A local file's qualities are tracks within the one file.
    final media = isLocal
        ? playbackMedia(videos.first.originalUrl, isLocal: true)
        : playbackMedia(
            openedThrough ?? track.id,
            isLocal: false,
            httpHeaders: video.value!.headers,
          );
    return (media, player.state.videoParams.aspect ?? 16 / 9);
  }

  /// Where the viewer is in the file, also while it opens.
  Duration get placeInFile;

  void idleOnDiscord() {
    discordRpc?.showIdleText();
    discordRpc?.showOriginalTimestamp();
  }

  void saveProgress({bool history = false}) => record.save(
    streamController,
    placeInFile,
    total.value,
    soundOnly: soundOnly,
    history: history,
  );

  Future<void> seekTo(int absoluteSeconds) async {
    tempPosition.value = Duration(seconds: absoluteSeconds);
    await player.seek(Duration(seconds: absoluteSeconds));
    tempPosition.value = null;
  }

  Future<void> seekBy(int deltaSeconds) async {
    final target = clampedSeekTarget(
      position.value,
      Duration(seconds: deltaSeconds),
      player.state.duration,
    );
    await seekTo(target.inSeconds);
  }

  Future<void> setPlaybackSpeed(double speed) async {
    await player.setRate(speed);
    playbackSpeed.value = speed;
  }

  void changeFit() {
    final PlayerState(:width, :height) = player.state;
    final next = nextFit(
      fit.value,
      Size((width ?? 16).toDouble(), (height ?? 9).toDouble()),
      MediaQuery.sizeOf(context),
    );
    showFit(next);
  }

  /// Fits the picture so, says it by name, and keeps it.
  void showFit(BoxFit next) {
    fit.value = next;
    videoKey.currentState?.update(fit: next);
    final label = fitLabel(context.l10n, next);
    BotToast.showCustomText(
      onlyOne: true,
      align: const Alignment(0, 0.90),
      duration: const Duration(seconds: 1),
      toastBuilder: (_) => ShioriOverlayLabel(label),
    );
  }

  BoxFit? _lastFit;

  /// Hands the video widget a fit it has not been given yet.
  Future<void> applyFit(BoxFit fit) async {
    if (fit == _lastFit) return;
    _lastFit = fit;
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) {
      videoKey.currentState?.update(
        fit: fit,
        width: context.width(1),
        height: context.height(1),
      );
    }
  }

  void disposeSession() {
    lines.dispose();
    fetchingFile.dispose();
    revealControls.dispose();
    controlsShown.dispose();
    scrubPreview.dispose();
    position.dispose();
    total.dispose();
    video.dispose();
    playbackSpeed.dispose();
    tempPosition.dispose();
    fit.dispose();
    pip.dispose();
    autoplayNext.dispose();
    subDelayController.dispose();
    audioDelayController.dispose();
    subSpeedController.dispose();
  }

  // What each part asks for by its own name.
  Player get mpvBridgePlayer => player;
  bool get mpvUseLibass => setup.useLibass;
  bool get mpvUseMpvConfig => setup.useMpvConfig;
  AnimeStreamController get mpvStreamController => streamController;
  ValueNotifier<ActiveCustomButton?> get mpvCustomButton => customButton;
  ValueNotifier<List<CustomButton>?> get mpvCustomButtons => customButtons;
  ValueNotifier<List<(String, int)>> get mpvChapterMarks => chapterMarks;
  ValueNotifier<int?> get mpvCurrentChapterMark => currentChapterMark;
  ValueNotifier<String> get mpvSelectedShader => selectedShader;
  TextEditingController get mpvSubDelayController => subDelayController;
  TextEditingController get mpvAudioDelayController => audioDelayController;
  TextEditingController get mpvSubSpeedController => subSpeedController;
  Future<void> mpvSeekTo(int absoluteSeconds) => seekTo(absoluteSeconds);
  Future<void> mpvSeekBy(int deltaSeconds) => seekBy(deltaSeconds);

  Player get trackPlayer => player;
  PlayerLines get settingsLines => lines;
  Chapter get trackEpisode => episode;
  List<vid.Video> get trackVideos => videos;
  set trackVideos(List<vid.Video> value) => videos = value;
  vid.Video get firstVideoForTracks => firstVideo;
  bool get isLocalForTracks => isLocal;
  String get defaultSubtitleLanguage => widget.defaultSubtitle;
  bool get subtitlesOnByDefault => ref.read(subtitlesOnByDefaultStateProvider);
  String get preferredAudioLanguagesCsv => setup.audioLanguages;
  ValueNotifier<VideoPrefs?> get selectedVideoPrefs => video;

  ValueNotifier<Duration> get skipPosition => position;
  ValueNotifier<Duration?> get skipTotal => total;

  /// Sound has no show to ask AniSkip about.
  bool get skipsNothing =>
      soundOnly || isLocal && isAudioFile(videos.first.url);
  bool get stallIsTorrent => widget.isTorrent;

  Chapter get settingsEpisode => episode;
  GlobalKey<VideoState> get settingsVideoStateKey => videoKey;
  ValueNotifier<double> get settingsPlaybackSpeed => playbackSpeed;
  ValueNotifier<BoxFit> get settingsFit => fit;
  ValueNotifier<bool> get settingsAutoplayNext => autoplayNext;
  bool get settingsSoftwareVideoOutput => setup.softwareVideoOutput;
  Future<void> settingsSetPlaybackSpeed(double speed) {
    seriesPicks.speed = speed == ref.read(defaultPlayBackSpeedStateProvider)
        ? null
        : speed;
    return setPlaybackSpeed(speed);
  }

  bool get controlsHasPicture => !soundOnly;
  VideoController get controlsVideoController => videoController;
  ValueNotifier<Duration?> get controlsTempPosition => tempPosition;
  ValueNotifier<bool> get controlsIsLocked => playerLocked;
  ValueNotifier<bool> get orientationLocked => playerLocked;
  ValueNotifier<int> get controlsReveal => revealControls;

  Player get backgroundPlayer => player;
  Chapter get backgroundEpisode => episode;
  bool get backgroundSoundOnly => soundOnly;
  bool get backgroundInPip => pip.active;
  Stopwatch get backgroundWatchStopwatch => record.watched;
  void saveProgressNow({bool history = false}) =>
      saveProgress(history: history);

  RemotePlayback? get backgroundRemote;

  bool get castIsTorrent => widget.isTorrent;
  double get castSpeed => playbackSpeed.value;
  bool get castSoundOnly => soundOnly;
  ValueNotifier<Duration> get castPosition => position;
  ValueNotifier<Duration?> get castDuration => total;
}
