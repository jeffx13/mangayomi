import 'dart:async';
import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/anime/mixins/anime_mpv_bridge_mixin.dart';
import 'package:mangayomi/modules/anime/mixins/anime_player_controls_mixin.dart';
import 'package:mangayomi/modules/anime/mixins/anime_player_background_mixin.dart';
import 'package:mangayomi/modules/anime/mixins/anime_player_orientation_mixin.dart';
import 'package:mangayomi/modules/anime/mixins/anime_player_settings_mixin.dart';
import 'package:mangayomi/modules/anime/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/anime/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/anime/providers/auto_play_next_provider.dart';
import 'package:mangayomi/modules/anime/utils/playback_media.dart';
import 'package:mangayomi/modules/anime/utils/player_labels.dart';
import 'package:mangayomi/modules/anime/utils/player_sleep.dart';
import 'package:mangayomi/modules/anime/utils/seek_clamp.dart';
import 'package:mangayomi/modules/anime/utils/video_filters.dart';
import 'package:mangayomi/modules/anime/utils/video_prefs.dart';
import 'package:mangayomi/modules/anime/providers/state_provider.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';
import 'package:mangayomi/modules/anime/utils/player_lifecycle.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/anime/widgets/anime_screenshot_sheet.dart';
import 'package:mangayomi/modules/anime/widgets/aniskip_countdown_btn.dart';
import 'package:mangayomi/modules/anime/widgets/gesture_hint_overlay.dart';
import 'package:mangayomi/modules/anime/widgets/playback_failure_card.dart';
import 'package:mangayomi/modules/anime/widgets/up_next_chip.dart';
import 'package:mangayomi/modules/anime/widgets/tv_player_settings_panel.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/more/download_queue/download_ahead.dart';
import 'package:mangayomi/modules/anime/widgets/desktop.dart';
import 'package:mangayomi/modules/anime/widgets/mobile.dart';
import 'package:mangayomi/modules/anime/widgets/subtitle_view.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/providers/player_audio_state_provider.dart';
import 'package:mangayomi/providers/player_decoder_state_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_bar_title.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart'
    show buildWebViewData;
import 'package:mangayomi/modules/widgets/progress_center.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/aniskip.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/services/torrent_server.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit/generated/libmpv/bindings.dart' as generated;
import 'package:media_kit_video/media_kit_video.dart';
import 'package:mangayomi/modules/anime/utils/always_on_top.dart';
import 'package:mangayomi/modules/anime/utils/mpv_subtitle_options.dart';
import 'package:mangayomi/modules/anime/widgets/danmaku_layer.dart';
import 'package:mangayomi/modules/anime/widgets/video_filters_section.dart';

class AnimePlayerView extends riv.ConsumerStatefulWidget {
  final int episodeId;
  const AnimePlayerView({super.key, required this.episodeId});

  @override
  riv.ConsumerState<AnimePlayerView> createState() => _AnimePlayerViewState();
}

/// The next episode, whose videos the open player asked for, and when. Its
/// page takes this very object, as they are kept under it.
(Chapter, DateTime)? _askedFor;

class _AnimePlayerViewState extends riv.ConsumerState<AnimePlayerView> {
  late Chapter episode = switch (_askedFor) {
    // Links may expire.
    (final next, final at)
        when next.id == widget.episodeId &&
            DateTime.now().difference(at) < const Duration(minutes: 10) =>
      next,
    _ => chapterRepository.getById(widget.episodeId),
  };
  List<String> _infoHashList = [];
  bool desktopFullScreenPlayer = false;
  bool _episodeReplacementInProgress = false;

  /// Opened by Next, autoplay or the episode list to replace another
  /// episode's player, which is only disposed once this one has started.
  bool _continuing = false;
  bool _playerBuilt = false;

  @override
  void initState() {
    super.initState();
    _continuing = ReaderChapterNavigation.isNavigatingToChapter;
  }

  @override
  void dispose() {
    // Replaced by another episode's player, which keeps the screen as it is.
    final switching =
        ReaderChapterNavigation.consume() || _episodeReplacementInProgress;
    if (shouldExitDesktopFullscreenOnDispose(
      isDesktop: isDesktop,
      isFullscreen: desktopFullScreenPlayer,
      isEpisodeReplacement: switching,
    )) {
      unawaited(setFullScreen(value: false));
    }
    if (switching) {
      MTorrentServer.handOver(_infoHashList);
    } else {
      for (var infoHash in _infoHashList) {
        MTorrentServer().removeTorrent(infoHash);
      }
    }
    if (!switching) {
      restoreSystemUI();
      playerSleep.set(null);
    }
    if (_continuing && !_playerBuilt && !switching && !isDesktop) {
      releaseHandedOverOrientation();
      releaseHandedOverBrightness();
      NowPlaying.endVideo();
    }
    super.dispose();
  }

  Widget _buildLoading() =>
      _stateScaffold(const ProgressCenter(), onImage: true);

  /// The loading, failure and no-video states, under a bar that says which
  /// episode is being opened, as the player's own top bar does. The bodies
  /// hold nothing to focus first, so the back button takes the remote's
  /// focus on TV (an IconButton, as only it takes autofocus); it also gives
  /// the system bars back.
  Widget _stateScaffold(Widget body, {bool onImage = false}) {
    return Scaffold(
      backgroundColor: onImage ? Colors.black : context.shiori.color.ink0,
      extendBodyBehindAppBar: onImage,
      appBar: AppBar(
        backgroundColor: onImage ? Colors.transparent : null,
        titleSpacing: 0,
        centerTitle: false,
        title: ChapterBarTitle(chapter: episode, onImage: onImage),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          color: onImage ? Colors.white : null,
          autofocus: isTv,
          icon: const BackButtonIcon(),
          onPressed: () {
            restoreSystemUI();
            Navigator.pop(context);
          },
        ),
      ),
      body: body,
    );
  }

  /// The source's own page for the episode, where a viewer can see why it
  /// gives no video; local files have none.
  VoidCallback? get _openWebView {
    if (episode.manga.value?.isLocalArchive ?? true) return null;
    final data = buildWebViewData(episode);
    if (data == null) return null;
    return () => context.push("/mangawebview", extra: data);
  }

  @override
  Widget build(BuildContext context) {
    final defaultSubtitleLang = ref.watch(defaultSubtitleLangStateProvider);
    ref.listen(getVideoListProvider(episode: episode), (previous, next) {
      if (next is riv.AsyncData) {
        final infoHashes = next.value?.$3 ?? [];
        _infoHashList = infoHashes;
        MTorrentServer().settleHandOver(infoHashes);
        if (!mounted) {
          for (var infoHash in infoHashes) {
            MTorrentServer().removeTorrent(infoHash);
          }
        }
      }
    });
    final serversData = ref.watch(getVideoListProvider(episode: episode));
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    return serversData.when(
      data: (data) {
        final (videos, isLocal, infoHashList, mpvDirectory) = data;
        _infoHashList = infoHashList;
        MTorrentServer().settleHandOver(infoHashList);
        if (videos.isEmpty) {
          if (serversData.isLoading) return _buildLoading();
          // No video is a failure like another: say so, and offer to try
          // again or to look at the source's page.
          final openWebView = _openWebView;
          return _stateScaffold(
            ErrorState(
              message: context.l10n.video_list_empty,
              autofocusRetry: false,
              onRetry: () =>
                  ref.invalidate(getVideoListProvider(episode: episode)),
              secondaryLabel: openWebView == null ? null : context.l10n.webview,
              secondaryIcon: Symbols.public_rounded,
              onSecondary: openWebView,
            ),
          );
        }

        _playerBuilt = true;
        return AnimeStreamPage(
          defaultSubtitle: completeLanguageNameEnglish(
            defaultSubtitleLang.toLanguageTag(),
          ),
          episode: episode,
          videos: videos,
          isLocal: isLocal,
          isTorrent: infoHashList.isNotEmpty,
          infoHashList: infoHashList,
          desktopFullScreenPlayer: (value) {
            desktopFullScreenPlayer = value;
          },
          onEpisodeReplacement: () {
            _episodeReplacementInProgress = true;
          },
          onEpisodeChanged: (next) => setState(() => episode = next),
          continuing: _continuing,
          mpvDirectory: mpvDirectory,
        );
      },
      error: (error, stackTrace) {
        if (serversData.isRefreshing || serversData.isReloading) {
          return _buildLoading();
        }
        final openWebView = _openWebView;
        // The back button above already claims TV focus, so the retry must
        // not also ask for it; it stays reachable with the d-pad.
        return _stateScaffold(
          ErrorState(
            autofocusRetry: false,
            detail: error.toString(),
            onRetry: () =>
                ref.invalidate(getVideoListProvider(episode: episode)),
            secondaryLabel: openWebView == null ? null : context.l10n.webview,
            secondaryIcon: Symbols.public_rounded,
            onSecondary: openWebView,
          ),
        );
      },
      loading: () {
        return _buildLoading();
      },
    );
  }
}

class AnimeStreamPage extends riv.ConsumerStatefulWidget {
  final List<vid.Video> videos;
  final Chapter episode;
  final String defaultSubtitle;
  final bool isLocal;
  final bool isTorrent;
  final List<String> infoHashList;
  final Directory? mpvDirectory;
  final void Function(bool) desktopFullScreenPlayer;
  final VoidCallback onEpisodeReplacement;

  /// Told the episode the player went on to while the page was off screen.
  final void Function(Chapter episode) onEpisodeChanged;

  /// Opened in place of the previous or next episode's player.
  final bool continuing;
  const AnimeStreamPage({
    super.key,
    required this.defaultSubtitle,
    required this.isLocal,
    required this.videos,
    required this.episode,
    required this.isTorrent,
    this.infoHashList = const [],
    required this.desktopFullScreenPlayer,
    required this.onEpisodeReplacement,
    required this.onEpisodeChanged,
    this.continuing = false,
    required this.mpvDirectory,
  });

  @override
  riv.ConsumerState<AnimeStreamPage> createState() => _AnimeStreamPageState();
}

enum _AniSkipPhase { none, opening, ending, recap }

typedef _VideoList = (List<vid.Video>, bool, List<String>, Directory?);

/// When the user first opens a video (on Desktop).
/// Only used for fullscreen/windowed behavior.
bool _firstTime = true;

class _AnimeStreamPageState extends riv.ConsumerState<AnimeStreamPage>
    with
        AlwaysOnTopStateMixin,
        TickerProviderStateMixin,
        WidgetsBindingObserver,
        AnimeMpvBridgeMixin,
        AnimeTrackSelectionMixin,
        AnimePlayerSettingsMixin,
        AnimePlayerControlsMixin,
        AnimePlayerOrientationMixin,
        AnimePlayerBackgroundMixin {
  @override
  ValueNotifier<bool> get orientationLocked => _isLocked;
  @override
  Player get backgroundPlayer => _player;
  @override
  Chapter get backgroundEpisode => _episode;
  @override
  bool get backgroundHasNext =>
      hasNextEpisode && !(widget.isTorrent && _offScreen);
  @override
  bool get backgroundInPip => _inPip;
  @override
  Stopwatch get backgroundWatchStopwatch => _watchStopwatch;
  @override
  void playNextEpisode() {
    if (!_offScreen) {
      pushToNewEpisode(context, _streamController.getNextEpisode());
    } else if (widget.isTorrent) {
      _nextEpisodeWhenBack = true;
    } else {
      unawaited(_playNextHere());
    }
  }

  @override
  void saveProgressNow({bool history = false}) =>
      _setCurrentPosition(history: history);
  @override
  VideoController get controlsVideoController => _controller;
  @override
  ValueNotifier<Duration?> get controlsTempPosition => _tempPosition;
  @override
  ValueNotifier<bool> get controlsIsLocked => _isLocked;
  @override
  ValueNotifier<int> get controlsReveal => _revealControls;
  @override
  FocusNode get controlsTvPanelFocus => _tvPanelFocus;
  @override
  VoidCallback get controlsGoBackToDetail => _goBackToDetail;
  @override
  VoidCallback get controlsChangeFit => _changeFit;
  @override
  Future<void> Function(bool isFullscreen) get controlsToggleFullscreen =>
      _toggleFullscreen;
  @override
  VoidCallback get controlsOpenTvSettingsPanel =>
      () => setState(() => _tvSettingsOpen = true);
  @override
  Player get mpvBridgePlayer => _player;
  @override
  bool get mpvUseLibass => useLibass;
  @override
  bool get settingsSoftwareVideoOutput => softwareVideoOutput;
  @override
  bool get mpvUseMpvConfig => useMpvConfig;
  @override
  AnimeStreamController get mpvStreamController => _streamController;
  @override
  ValueNotifier<ActiveCustomButton?> get mpvCustomButton => _customButton;
  @override
  ValueNotifier<List<CustomButton>?> get mpvCustomButtons => _customButtons;
  @override
  ValueNotifier<List<(String, int)>> get mpvChapterMarks => _chapterMarks;
  @override
  ValueNotifier<int?> get mpvCurrentChapterMark => _currentChapterMark;
  @override
  ValueNotifier<String> get mpvSelectedShader => _selectedShader;
  @override
  TextEditingController get mpvSubDelayController => _subDelayController;
  @override
  TextEditingController get mpvAudioDelayController => _audioDelayController;
  @override
  TextEditingController get mpvSubSpeedController => _subSpeedController;
  @override
  Future<void> mpvSeekTo(int absoluteSeconds) => _seekTo(absoluteSeconds);
  @override
  Future<void> mpvSeekBy(int deltaSeconds) => _seekBy(deltaSeconds);
  @override
  Future<void> mpvPushToNewEpisode(BuildContext context, Chapter episode) =>
      pushToNewEpisode(context, episode);

  @override
  Player get trackPlayer => _player;
  @override
  List<vid.Video> get trackVideos => _videos;
  @override
  vid.Video get firstVideoForTracks => _firstVid;
  @override
  bool get isLocalForTracks => _isLocal;
  @override
  String get defaultSubtitleLanguage => widget.defaultSubtitle;

  @override
  bool get subtitlesOnByDefault => ref.read(subtitlesOnByDefaultStateProvider);
  @override
  String get preferredAudioLanguagesCsv => audioPreferredLang;
  @override
  ValueNotifier<VideoPrefs?> get selectedVideoPrefs => _video;
  @override
  Future<void> openMediaFromTrackSelection(
    VideoPrefs prefs, {
    bool play = true,
  }) => _openMedia(prefs, play: play);

  @override
  Chapter get settingsEpisode => _episode;
  @override
  Chapter get trackEpisode => _episode;
  @override
  GlobalKey<VideoState> get settingsVideoStateKey => _key;
  @override
  ValueNotifier<double> get settingsPlaybackSpeed => _playbackSpeed;
  @override
  ValueNotifier<BoxFit> get settingsFit => _fit;
  @override
  ValueNotifier<bool> get settingsAutoplayNext => _autoplayNext;
  @override
  Future<void> settingsSetPlaybackSpeed(double speed) {
    _picks.speed = speed;
    return _setPlaybackSpeed(speed);
  }

  @override
  SeriesPicks get seriesPicks => _picks;
  late final _picks = SeriesPicks.of(widget.episode.mangaId);
  @override
  Future<void> settingsShareScreenshot(
    BuildContext sheetContext,
    Chapter episode,
  ) => _showShareScreenshotActions(sheetContext, episode);

  bool _routeExitInProgress = false;
  bool _videoTextureVisible = true;

  /// The gesture guide, over the first video on a phone only: a desktop
  /// has a pointer and a TV a remote, neither of which swipes.
  late bool _showGestureHint = !isDesktop && !isTv && shouldShowGestureHint();
  late final GlobalKey<VideoState> _key = GlobalKey<VideoState>();
  late final useLibass = ref.read(useLibassStateProvider);
  late final useMpvConfig = ref.read(useMpvConfigStateProvider);
  late final useGpuNext = ref.read(useGpuNextStateProvider);
  late final debandingType = ref.read(debandingStateProvider);
  late final useYUV420P = ref.read(useYUV420PStateProvider);
  late final audioPreferredLang = ref.read(audioPreferredLangStateProvider);
  late final enableAudioPitchCorrection = ref.read(
    enableAudioPitchCorrectionStateProvider,
  );
  riv.ProviderSubscription<PlayerSubtitleSettings>? _subSettingsSub;

  late final audioChannel = ref.read(audioChannelStateProvider);
  late final volumeBoostCap = ref.read(volumeBoostCapStateProvider);
  late final audioDelayMs = ref.read(audioDelayStateProvider);

  /// Read once the player starts: dispose() can no longer use ref.
  late final bool _rememberVolume;
  late final double? rememberedVolume = _rememberVolume
      ? settingsRepository.current.playerVolume
      : null;
  late final Player _player = Player(
    configuration: PlayerConfiguration(
      libass: useLibass,
      config: true,
      configDir: useMpvConfig ? widget.mpvDirectory?.path ?? "" : "",
      options: {
        "vf": ?videoFilterChain(
          cpuDeband: debandingType == DebandingType.cpu,
          yuv420p: useYUV420P,
        ),
        if (debandingType == DebandingType.gpu) "deband": "yes",
        if (audioPreferredLang.isNotEmpty) "alang": audioPreferredLang,
        "audio-pitch-correction": enableAudioPitchCorrection ? "yes" : "no",
        "volume-max": "${volumeBoostCap + 100}",
        if (audioDelayMs != 0) "audio-delay": "${audioDelayMs / 1000}",
        if ((_picks.subDelayMs ?? 0) != 0)
          "sub-delay": "${_picks.subDelayMs! / 1000}",
        if ((_picks.subSpeed ?? 1) != 1) "sub-speed": "${_picks.subSpeed}",
        ...videoFilterOptions(ref.read(videoFiltersStateProvider)),
        // On a desktop the volume is the player's own; a phone's is the
        // system's, which the mobile controls restore.
        if (isDesktop && rememberedVolume != null)
          "volume": "${rememberedVolume!.round()}",
        if (audioChannel != AudioChannel.reverseStereo)
          "audio-channels": audioChannel.mpvName,
        if (audioChannel == AudioChannel.reverseStereo)
          "af": audioChannel.mpvName,
        if (useLibass)
          ...mpvInitialSubtitleOptions(ref.read(subtitleSettingsStateProvider)),
      },
      observeProperties: {
        "user-data/aniyomi/show_text": generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/toggle_ui": generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/show_panel": generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/software_keyboard":
            generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/set_button_title":
            generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/reset_button_title":
            generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/toggle_button": generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/switch_episode":
            generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/pause": generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/seek_by": generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/seek_to": generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/seek_by_with_text":
            generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/seek_to_with_text":
            generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/aniyomi/launch_int_picker":
            generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/mangayomi/chapter_titles":
            generated.mpv_format.MPV_FORMAT_NODE,
        "user-data/mangayomi/current_chapter":
            generated.mpv_format.MPV_FORMAT_INT64,
        "user-data/mangayomi/selected_shader":
            generated.mpv_format.MPV_FORMAT_NODE,
      },
      eventHandler: handleMpvEvents,
    ),
  );
  late final hwdecMode = ref.read(hwdecModeStateProvider());
  late final enableHardwareAccel = ref.read(enableHardwareAccelStateProvider);
  late final softwareVideoOutput = isSoftwareVideoOutput(
    isAndroid: Platform.isAndroid,
    hardwareAcceleration: enableHardwareAccel,
  );
  late final VideoController _controller;

  /// The episode in the player: the page's, or the one it went on to while
  /// off screen.
  late Chapter _episode = widget.episode;
  late List<vid.Video> _videos = widget.videos;
  late bool _isLocal = widget.isLocal;
  late AnimeStreamController _streamController = ref.read(
    animeStreamControllerProvider(episode: _episode).notifier,
  );
  final Stopwatch _watchStopwatch = Stopwatch();

  /// The video the episode starts with; Retry's fresh links replace it.
  vid.Video get _firstVid =>
      _isLocal ? _videos.first : videoOfQuality(_videos, _picks.quality);
  VideoPrefs get _firstPrefs => VideoPrefs(
    videoTrack: VideoTrack(
      _isLocal ? _firstVid.originalUrl : _firstVid.url,
      _firstVid.quality,
      _firstVid.quality,
    ),
    headers: _firstVid.headers,
  );
  late final ValueNotifier<VideoPrefs?> _video = ValueNotifier(_firstPrefs);

  final ValueNotifier<double> _playbackSpeed = ValueNotifier(1.0);
  final ValueNotifier<bool> _isDoubleSpeed = ValueNotifier(false);
  late final ValueNotifier<Duration> _currentPosition = ValueNotifier(
    _streamController.getCurrentPosition(),
  );
  final ValueNotifier<Duration?> _currentTotalDuration = ValueNotifier(null);

  /// The seconds left, over the last ones, where the next episode is
  /// announced. Its own value, so the chip is not rebuilt for every frame.
  final ValueNotifier<int?> _endsIn = ValueNotifier(null);

  /// Whether the current media has played past its start. Until then,
  /// position 0 comes from a reload (a quality switch, Retry) or a failed
  /// open, not from the viewer, and doesn't overwrite the saved position.
  bool _reachedPosition = false;

  /// The title's last-read time and History row are written when playback
  /// starts and when the viewer leaves, not on every periodic save.
  bool _historyStamped = false;
  final ValueNotifier<Duration?> _tempPosition = ValueNotifier(null);
  late final ValueNotifier<BoxFit> _fit = ValueNotifier(
    ref.read(playerVideoFitStateProvider),
  );
  final ValueNotifier<List<(String, int)>> _chapterMarks = ValueNotifier([]);
  final ValueNotifier<int?> _currentChapterMark = ValueNotifier(null);
  final ValueNotifier<String> _selectedShader = ValueNotifier("");
  final ValueNotifier<ActiveCustomButton?> _customButton = ValueNotifier(null);
  final ValueNotifier<List<CustomButton>?> _customButtons = ValueNotifier(null);
  final ValueNotifier<bool> _isLocked = ValueNotifier(false);
  late final ValueNotifier<_AniSkipPhase> _skipPhase = ValueNotifier(
    _AniSkipPhase.none,
  );

  /// The episode's opening, ending and recap, from AniSkip.
  Map<_AniSkipPhase, Results> _skips = const {};

  /// The autoplay switch in the settings, mirroring its provider.
  final ValueNotifier<bool> _autoplayNext = ValueNotifier(true);

  /// The opening, ending and recap, in milliseconds, for the timeline to mark.
  final ValueNotifier<List<(int, int)>> _skipRanges = ValueNotifier(const []);
  bool _includeSubtitles = false;
  late final _subDelayController = TextEditingController(
    text: '${_picks.subDelayMs ?? 0}',
  );
  late final _subSpeedController = TextEditingController(
    text: (_picks.subSpeed ?? 1).toStringAsFixed(2),
  );
  late final _audioDelayController = TextEditingController(
    text: "${ref.read(audioDelayStateProvider)}",
  );
  int lastRpcTimestampUpdate = DateTime.now().millisecondsSinceEpoch;

  late final StreamSubscription<Duration> _currentPositionSub;
  late final StreamSubscription<String> _playerErrorSub;
  StreamSubscription<Tracks>? _tracksSub;
  StreamSubscription<Track>? _trackSub;

  late final StreamSubscription<Duration> _currentTotalDurationSub;

  bool get hasNextEpisode => _streamController.hasNextEpisode;

  /// The viewer chose to stay on this episode from the "up next" chip, so
  /// it does not roll on into the next one when it ends.
  final ValueNotifier<bool> _stayOnEpisode = ValueNotifier(false);

  /// Whether the next episode follows this one by itself.
  bool get _goesOn =>
      ref.read(autoPlayNextEpisodeProvider) &&
      !_stayOnEpisode.value &&
      playerSleep.value != PlayerSleep.endOfEpisode;

  bool _nextEpisodeWhenBack = false;

  late final StreamSubscription<bool> _completed;

  Future<void> _handlePlaybackCompleted(bool completed) async {
    if (!completed || !mounted) return;

    _watchStopwatch.stop();
    final reportedDuration = _currentTotalDuration.value;
    final totalDuration =
        reportedDuration != null && reportedDuration > Duration.zero
        ? reportedDuration
        : _player.state.duration;
    var ended = true;
    try {
      ended = await _streamController.completeEpisode(
        totalDuration,
        reached: _currentPosition.value,
        elapsedSeconds: _watchStopwatch.elapsed.inSeconds,
      );
    } catch (_) {}
    _watchStopwatch.reset();
    if (!mounted) return;

    final hasNext = hasNextEpisode;
    // A stream that ends early shouldn't move on to the next episode.
    if (ended && hasNext && _goesOn) {
      playNextEpisode();
      return;
    }
    if (ended && playerSleep.value == PlayerSleep.endOfEpisode) {
      playerSleep.set(null);
    }

    // If the last episode of an Anime has ended, exit fullscreen mode.
    final isFullScreen = ref.read(fullscreenProvider);
    if (!hasNext && isDesktop && isFullScreen) {
      setFullScreen(value: false);
      ref.read(fullscreenProvider.notifier).state = false;
      widget.desktopFullScreenPlayer.call(false);
    }
  }

  /// Whether the viewer is not looking at the page: picture-in-picture is on,
  /// or the app is away and builds nothing.
  bool get _offScreen => _inPip || !WidgetsBinding.instance.framesEnabled;

  /// The next episode and its videos, asked for before this one ends.
  (Chapter, riv.ProviderSubscription<Future<_VideoList>>)? _ahead;
  bool _askedAhead = false;

  /// Keeps the videos of an episode gone on to until the page asks for them.
  riv.ProviderSubscription<Future<_VideoList>>? _videosHere;

  (Chapter, riv.ProviderSubscription<Future<_VideoList>>) _askForNext() {
    if (_ahead case final asked?) return asked;
    final next = _streamController.getNextEpisode();
    final videos = ref.listenManual(
      getVideoListProvider(episode: next).future,
      (_, _) {},
    );
    _askedFor = (next, DateTime.now());
    // Asked again by its own page.
    videos.read().then((_) {}, onError: (_) => _forgetAsked(next));
    return _ahead = (next, videos);
  }

  void _forgetAsked(Chapter? next) {
    if (_askedFor?.$1 == next) _askedFor = null;
  }

  /// Asks once the credits are near, so that the next episode starts at once.
  void _askAhead(Duration position) {
    final total = _currentTotalDuration.value ?? Duration.zero;
    if (_askedAhead ||
        total <= Duration.zero ||
        total - position > const Duration(minutes: 3) ||
        widget.isTorrent ||
        !_goesOn) {
      return;
    }
    _askedAhead = true;
    if (hasNextEpisode) _askForNext();
  }

  /// Plays the next episode in this player: off screen no page can be built
  /// for it, and another player would close picture-in-picture.
  Future<void> _playNextHere() async {
    final wasInPip = _inPip;
    final ended = _player.state.completed;
    final task = beginIosBackgroundTask('Next episode');
    final (next, source) = _askForNext();
    // False once the viewer left, played the ended one again, or it went on.
    bool wanted() =>
        mounted &&
        !_routeExitInProgress &&
        _ahead?.$1 == next &&
        _player.state.completed == ended;
    try {
      final (videos, isLocal, torrents, _) = await source.read();
      if (!wanted()) return;
      final closed =
          wasInPip && !_inPip && !WidgetsBinding.instance.framesEnabled;
      if (!closed && videos.isNotEmpty && torrents.isEmpty) {
        await _continueWith(next, videos, isLocal: isLocal);
        return;
      }
    } catch (_) {
      // The page opened below says what went wrong.
    } finally {
      // Held until it plays: iOS suspends an app that is silent too long.
      unawaited(
        _player.stream.position
            .firstWhere((p) => p > Duration.zero)
            .timeout(const Duration(seconds: 25))
            .catchError((_) => Duration.zero)
            .whenComplete(() => task.then(endIosBackgroundTask)),
      );
    }
    if (!wanted()) return;
    source.close();
    _ahead = null;
    _forgetAsked(next);
    if (WidgetsBinding.instance.framesEnabled) {
      pushToNewEpisode(context, next);
    } else {
      _nextEpisodeWhenBack = true;
    }
  }

  /// Goes on to [next] in this player, as a new page would start it.
  Future<void> _continueWith(
    Chapter next,
    List<vid.Video> videos, {
    required bool isLocal,
  }) async {
    // Paused, the last one reports no position that would be taken for the
    // next one's.
    await _player.pause();
    // Gone on already: Next was pressed while its videos were on their way.
    if (!mounted || _episode.id == next.id) return;
    _setCurrentPosition(history: true, saveWatchTime: true);
    _streamController.keepAliveLink?.close();
    _videosHere?.close();
    _videosHere = _ahead?.$2;
    _ahead = null;
    _askedAhead = false;
    _askedFor = null;

    _episode = next;
    _videos = videos;
    _isLocal = isLocal;
    _streamController = ref.read(
      animeStreamControllerProvider(episode: next).notifier,
    );
    widget.onEpisodeChanged(next);

    final start = _streamController.getCurrentPosition();
    _currentPosition.value = start;
    _currentTotalDuration.value = null;
    _endsIn.value = null;
    _historyStamped = false;
    _stayOnEpisode.value = false;
    _watchStopwatch
      ..reset()
      ..start();
    _skips = const {};
    _skipRanges.value = const [];
    _skipPhase.value = _AniSkipPhase.none;
    _chapterMarks.value = const [];
    _currentChapterMark.value = null;
    activeSubtitleTrack = null;
    activeAudioTrack = null;
    initSubtitleAndAudio = true;
    final quality = _picks.quality;
    _video.value = _firstPrefs;
    _picks.quality = quality;
    setState(() {});
    AppLogger.log('[player] off screen: on to the next episode');

    await _openMedia(_video.value!, position: start, replace: true);
    unawaited(PendingDownloadDeletions.flush());
    if (!mounted) return;
    if (ref.read(enableAniSkipStateProvider)) _initAniSkip();
    discordRpc?.showChapterDetails(ref, next);
    downloadAhead(ref, next);
  }

  Future<void> _seekTo(int absoluteSeconds) async {
    _tempPosition.value = Duration(seconds: absoluteSeconds);
    await _player.seek(Duration(seconds: absoluteSeconds));
    _tempPosition.value = null;
  }

  Future<void> _seekBy(int deltaSeconds) async {
    final target = clampedSeekTarget(
      _currentPosition.value,
      Duration(seconds: deltaSeconds),
      _player.state.duration,
    );
    await _seekTo(target.inSeconds);
  }

  Future<void> pushToNewEpisode(BuildContext context, Chapter episode) async {
    if (_routeExitInProgress) return;
    _routeExitInProgress = true;
    widget.desktopFullScreenPlayer.call(ref.read(fullscreenProvider));
    widget.onEpisodeReplacement();
    // Before the controls go with the video: they hand the brightness on.
    ReaderChapterNavigation.markNavigatingToChapter();
    await _retireVideoTexture();
    if (!context.mounted) return ReaderChapterNavigation.reset();
    pushReplacementMangaReaderView(context: context, chapter: episode);
  }

  Future<void> _retireVideoTexture() async {
    if (!_videoTextureVisible || !mounted) return;
    await retirePlaybackSurface(
      hideSurface: () {
        if (mounted) setState(() => _videoTextureVisible = false);
      },
      waitForFrame: () => WidgetsBinding.instance.endOfFrame,
    );
  }

  Future<void> _exitDesktopFullScreen() async {
    final isFullScreen = await setFullScreen(value: false);
    if (!mounted) return;
    ref.read(fullscreenProvider.notifier).state = isFullScreen;
    widget.desktopFullScreenPlayer.call(isFullScreen);
  }

  Future<void> _goBackToDetail() async {
    if (_routeExitInProgress) return;
    _routeExitInProgress = true;
    if (isDesktop && ref.read(fullscreenProvider)) {
      await _exitDesktopFullScreen();
    }
    restoreSystemUI();
    await _retireVideoTexture();
    if (!mounted) return;
    _firstTime = true;
    Navigator.pop(context);
  }

  void _unifiedPositionHandler(Duration position) {
    final currentSecs = position.inSeconds;
    _setCurrentAudSub(position);
    _setSkipPhase(currentSecs);
    final left = (_currentTotalDuration.value ?? Duration.zero) - position;
    _endsIn.value = left > Duration.zero && left <= upNextWindow
        ? left.inSeconds
        : null;
    _askAhead(position);
  }

  void _setCurrentAudSub(Duration position) {
    _currentPosition.value = position;
    if (position > Duration.zero) {
      _reachedPosition = true;
      if (!_historyStamped) {
        _historyStamped = true;
        _streamController.setHistoryUpdate();
      }
    }
    initializeDefaultSubtitleAndAudioTracks();
  }

  void _setSkipPhase(int secs) {
    var newPhase = _AniSkipPhase.none;
    for (final MapEntry(key: phase, value: skip) in _skips.entries) {
      final start = skip.interval?.startTime;
      final end = skip.interval?.endTime;
      if (start != null &&
          end != null &&
          secs >= start.ceil() &&
          secs < end.toInt()) {
        newPhase = phase;
        break;
      }
    }
    if (_skipPhase.value != newPhase) _skipPhase.value = newPhase;
  }

  void _updateRpcTimestamp() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (lastRpcTimestampUpdate + 5000 < now) {
      if (_currentTotalDuration.value != null) {
        discordRpc?.updateChapterTimestamp(
          _currentPosition.value,
          _currentTotalDuration.value!,
        );
      }
      lastRpcTimestampUpdate = now;
    }
  }

  @override
  void initState() {
    super.initState();
    _rememberVolume = ref.read(rememberPlayerVolumeStateProvider);
    // Kept for the next episode, whichever control changed it.
    _fit.addListener(
      () => ref.read(playerVideoFitStateProvider.notifier).set(_fit.value),
    );
    // Only the viewer's pick changes it; the series' next episodes start with
    // it.
    _video.addListener(() {
      if (!_isLocal) _picks.quality = _video.value?.videoTrack?.title;
    });
    _watchStopwatch.start();
    _controller = VideoController(
      _player,
      configuration: VideoControllerConfiguration(
        hwdec: hwdecMode,
        enableHardwareAcceleration: enableHardwareAccel,
        vo: Platform.isAndroid
            ? useGpuNext
                  ? "gpu-next"
                  : "gpu"
            : "libmpv",
      ),
    );
    // If player is being launched the first time,
    // use global "Use Fullscreen" setting.
    // Else (if user already watches an episode and just changes it),
    // stay in the same mode, the user left it in.
    try {
      final defaultSkipIntroLength = ref.read(
        defaultSkipIntroLengthStateProvider,
      );
      unawaited(
        setMpvInt(
          _player.platform as NativePlayer,
          introLengthProperty,
          _picks.introLength ?? defaultSkipIntroLength,
        ),
      );
    } catch (_) {}
    if (isDesktop) {
      if (_firstTime) {
        final globalFullscreen =
            ref.read(fullScreenPlayerStateProvider) &&
            mayEnterFullScreenOnItsOwn;
        // Delay fullscreen until after the first frame so the window is ready.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          setFullScreen(value: globalFullscreen);
          ref.read(fullscreenProvider.notifier).state = globalFullscreen;
          widget.desktopFullScreenPlayer.call(globalFullscreen);
        });
        _firstTime = false;
      } else {
        widget.desktopFullScreenPlayer.call(ref.read(fullscreenProvider));
      }
    }
    if (!isDesktop) {
      // Fullscreen on a phone is landscape only, which iOS's portrait lock
      // can't undo. Next and autoplay keep the last episode's mode (its player
      // leaves the orientation alone when replaced); an episode opened from its
      // page starts in the phone's current orientation, unless Force landscape
      // or Use fullscreen asks for landscape.
      final landscape =
          ref.read(forceLandscapePlayerStateProvider) ||
          (widget.continuing
              ? ref.read(fullscreenProvider)
              : ref.read(fullScreenPlayerStateProvider) ||
                    (screenIsLandscape && !onIpad));
      startOrientation(landscape);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(fullscreenProvider.notifier).state = landscape;
      });
    }
    _currentPositionSub = _player.stream.position.listen(
      _unifiedPositionHandler,
    );
    _playerErrorSub = _player.stream.error.listen(reportPlaybackError);
    startBackground();
    _tracksSub = _player.stream.tracks.listen((_) {
      syncActiveAudioTrackFromMpv();
      syncActiveSubtitleTrackFromMpv();
    });
    _trackSub = _player.stream.track.listen((_) {
      syncActiveAudioTrackFromMpv();
      syncActiveSubtitleTrackFromMpv();
    });
    _completed = _player.stream.completed.listen(_handlePlaybackCompleted);
    _currentTotalDurationSub = _player.stream.duration.listen((duration) {
      _currentTotalDuration.value = duration;
      discordRpc?.updateChapterTimestamp(_currentPosition.value, duration);
    });
    loadAndroidFont().then((_) {
      if (!mounted) return;
      _openMedia(
        _video.value!,
        position: _streamController.getCurrentPosition(),
      );
      if (widget.isTorrent) {
        Future.delayed(const Duration(seconds: 10)).then((_) {
          if (mounted) {
            _openMedia(
              _video.value!,
              position: _streamController.getCurrentPosition(),
            );
          }
        });
      }
      _setPlaybackSpeed(
        _picks.speed ?? ref.read(defaultPlayBackSpeedStateProvider),
      );
      if (ref.read(enableAniSkipStateProvider)) _initAniSkip();
    });
    initCustomButton();
    discordRpc?.showChapterDetails(ref, _episode);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) downloadAhead(ref, _episode);
    });
    _currentPosition.addListener(_updateRpcTimestamp);
    _subDelayController.addListener(onSubDelayChanged);
    _subSpeedController.addListener(onSubSpeedChanged);
    _audioDelayController.addListener(onAudioDelayChanged);
    if (useLibass) {
      _subSettingsSub = ref.listenManual(subtitleSettingsStateProvider, (
        previous,
        next,
      ) {
        unawaited(applySubtitleSettingsToMpv(next));
      });
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(AnimeStreamPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _episode = widget.episode;
    _videos = widget.videos;
    _isLocal = widget.isLocal;
  }

  /// Whether picture-in-picture is showing or about to.
  bool _inPip = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    handleAppLifecycle(state);
    if (state == AppLifecycleState.resumed && _nextEpisodeWhenBack) {
      _nextEpisodeWhenBack = false;
      if (mounted && !_stayOnEpisode.value) {
        pushToNewEpisode(context, _streamController.getNextEpisode());
      }
    }
  }

  // The Video widget handles play, pause and seek for the window's buttons,
  // and pauses when it's closed.
  void _onPipEvent(PipEvent event) {
    AppLogger.log('[pip] $event');
    switch (event) {
      case PipWillStart() || PipDidStart():
        _inPip = true;
      case PipClosed():
        _inPip = false;
        // Closed from outside the app: the viewer stopped watching.
        if (WidgetsBinding.instance.lifecycleState !=
            AppLifecycleState.resumed) {
          _watchStopwatch.stop();
          _setCurrentPosition(history: true);
        }
      case PipDidStop() || PipFailed():
        _inPip = false;
      default:
    }
  }

  /// Where the media being opened starts. One that never played leaves the
  /// player at 0, which is not where its replacement should begin.
  Duration _start = Duration.zero;

  /// [replace] is for going on while the app is away: a stop in between would
  /// give up the sound output, which iOS may not give back there.
  Future<void> _openMedia(
    VideoPrefs prefs, {
    Duration? position,
    bool play = true,
    bool replace = false,
  }) async {
    final start = _start =
        position ?? (_reachedPosition ? _currentPosition.value : _start);
    _reachedPosition = false;
    resetAudioFallbackState(resetRequestedLanguage: true);
    clearPlaybackFailure(opening: prefs.videoTrack!.id);
    final media = playbackMedia(
      prefs.videoTrack!.id,
      isLocal: _isLocal,
      httpHeaders: prefs.headers,
      // Even 0 is a seek to mpv, which loads a stream's first part again.
      start: start > Duration.zero ? start : null,
    );
    await (replace
        ? (_player.platform as NativePlayer).open(media, replace: true)
        : _player.open(media, play: play));
    unawaited(_seekIfAtBeginning(start));
    unawaited(syncActiveAudioTrackFromMpv());
    unawaited(syncActiveSubtitleTrackFromMpv());
  }

  /// Some media open at their beginning whatever [start] they were given.
  /// Only those are sought: a stream would load the same part twice.
  Future<void> _seekIfAtBeginning(Duration start) async {
    const beginning = Duration(seconds: 5), patience = Duration(seconds: 30);
    if (start <= beginning) return;
    try {
      await _player.stream.duration
          .firstWhere((d) => d > Duration.zero)
          .timeout(patience);
      if (_player.state.position >= beginning &&
          await _player.stream.position.first.timeout(patience) >= beginning) {
        return;
      }
      if (mounted && start == _start) await _player.seek(start);
    } catch (_) {
      // It never played, or the player closed.
    }
  }

  Future<void> _initAniSkip() async {
    final controller = _streamController;
    bool current() => mounted && controller == _streamController;
    // Waits for the media to buffer, which can take longer than the player
    // stays open; closing the player first ends the stream without an element.
    try {
      await _player.stream.buffer.first;
    } on StateError {
      return;
    }
    if (!current()) return;
    // The lookup reads its provider after a delay the player may not survive.
    controller
        .getAniSkipResults((result) {
          if (!current()) return;
          Results? of(String type) =>
              result.where((r) => r.skipType == type).firstOrNull;
          // A mixed opening or ending (the song over the episode's own footage)
          // is skipped as one too.
          _skips = {
            _AniSkipPhase.opening: ?(of('op') ?? of('mixed-op')),
            _AniSkipPhase.ending: ?(of('ed') ?? of('mixed-ed')),
            _AniSkipPhase.recap: ?of('recap'),
          };
          _skipRanges.value = [
            for (final r in _skips.values)
              if (r.interval?.startTime != null && r.interval?.endTime != null)
                (
                  (r.interval!.startTime! * 1000).round(),
                  (r.interval!.endTime! * 1000).round(),
                ),
          ];
          setState(() {});
        }, episodeDuration: _player.state.duration)
        .catchError((_) => null);
  }

  // Bumped on each d-pad key (see _onPlayerKey) so the mobile controls reveal
  // themselves on a TV remote.
  final ValueNotifier<int> _revealControls = ValueNotifier(0);
  // TV-only: when the advanced settings panel is open the video docks left and
  // the panel slides in on the right (YouTube-style), instead of a bottom sheet.
  bool _tvSettingsOpen = false;
  // Owned focus anchors for the split view so Left/Right cross deterministically
  // (geometric directional focus was losing focus entirely).
  final FocusNode _tvVideoFocus = FocusNode(debugLabel: 'tvVideoFrame');
  final FocusNode _tvPanelFocus = FocusNode(debugLabel: 'tvPanelHeader');

  @override
  void dispose() {
    playbackFailure.dispose();
    _revealControls.dispose();
    _tvVideoFocus.dispose();
    _tvPanelFocus.dispose();
    _watchStopwatch.stop();
    _currentPosition.removeListener(_updateRpcTimestamp);
    _subDelayController.removeListener(onSubDelayChanged);
    _audioDelayController.removeListener(onAudioDelayChanged);
    _subSpeedController.removeListener(onSubSpeedChanged);
    _subSettingsSub?.close();
    WidgetsBinding.instance.removeObserver(this);
    _forgetAsked(_ahead?.$1);
    _setCurrentPosition(history: true, saveWatchTime: true);
    if (isDesktop && _rememberVolume) {
      final volume = _player.state.volume;
      settingsRepository.update((s) => s.playerVolume = volume);
    }
    final playerCleanup = disposePlaybackSession(
      listenerCancellations: [
        _completed.cancel(),
        _currentPositionSub.cancel(),
        _playerErrorSub.cancel(),
        _currentTotalDurationSub.cancel(),
        if (_tracksSub != null) _tracksSub!.cancel(),
        if (_trackSub != null) _trackSub!.cancel(),
      ],
      beforeDisposePlayer: Platform.isWindows
          ? () => Future<void>.delayed(const Duration(milliseconds: 250))
          : null,
      disposePlayer: _player.dispose,
    );
    // Once the player has let go of the file, which may be one to delete.
    unawaited(
      playerCleanup
          .catchError((_) {})
          .whenComplete(PendingDownloadDeletions.flush),
    );
    _currentPosition.dispose();
    _stayOnEpisode.dispose();
    _currentTotalDuration.dispose();
    _endsIn.dispose();
    _video.dispose();
    _playbackSpeed.dispose();
    _isDoubleSpeed.dispose();
    _tempPosition.dispose();
    _fit.dispose();
    _isLocked.dispose();
    _skipRanges.dispose();
    _autoplayNext.dispose();
    _skipPhase.dispose();
    _subDelayController.dispose();
    _audioDelayController.dispose();
    _subSpeedController.dispose();
    if (!isDesktop) stopOrientation();
    stopBackground();
    discordRpc?.showIdleText();
    discordRpc?.showOriginalTimestamp();
    _streamController.keepAliveLink?.close();
    super.dispose();
  }

  void _setCurrentPosition({bool history = false, bool saveWatchTime = false}) {
    if (_reachedPosition || _currentPosition.value > Duration.zero) {
      _streamController.setCurrentPosition(
        _currentPosition.value,
        _currentTotalDuration.value,
        save: true,
      );
    }
    if (history) {
      _streamController.setHistoryUpdate(
        elapsedSeconds: saveWatchTime ? _watchStopwatch.elapsed.inSeconds : 0,
      );
    }
  }

  Future<void> _setPlaybackSpeed(double speed) async {
    await _player.setRate(speed);
    _playbackSpeed.value = speed;
  }

  void _changeFit() {
    final PlayerState(:width, :height) = _player.state;
    final fit = nextFit(
      _fit.value,
      Size((width ?? 16).toDouble(), (height ?? 9).toDouble()),
      MediaQuery.sizeOf(context),
    );
    _fit.value = fit;
    _key.currentState?.update(fit: fit);
    final label = fitLabel(context.l10n, fit);
    BotToast.showCustomText(
      onlyOne: true,
      align: const Alignment(0, 0.90),
      duration: const Duration(seconds: 1),
      toastBuilder: (_) => ShioriOverlayLabel(label),
    );
  }

  Future<void> _toggleFullscreen(bool isFullscreen) async {
    if (isDesktop) {
      final isFullScreen = await setFullScreen(value: !isFullscreen);
      ref.read(fullscreenProvider.notifier).state = isFullScreen;
      widget.desktopFullScreenPlayer.call(isFullScreen);
    } else {
      toggleFullscreenOnPhone(isFullscreen);
      widget.desktopFullScreenPlayer.call(!isFullscreen);
    }
  }

  /// How high above the bottom edge (past the system's inset) what floats
  /// over the video sits so the controls panel never covers it: the
  /// timeline, a row of pills and the panel's margins.
  static const double _aboveControlsPanel = 128;

  BoxFit? _lastFit;
  Future<void> _resize(BoxFit fit) async {
    if (fit == _lastFit) return;
    _lastFit = fit;
    // Wait for the widget tree to settle before updating fit
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) {
      _key.currentState?.update(
        fit: fit,
        width: context.width(1),
        height: context.height(1),
      );
    }
  }

  /// [controls] above the comments and, for software output, the layer that
  /// adjusts its picture. [docked] is the TV's split view, where the video is
  /// contained.
  Widget _overVideoFilters(Widget controls, {required bool docked}) => Stack(
    fit: StackFit.expand,
    children: [
      if (softwareVideoOutput) const SoftwareVideoFilterLayer(),
      // The fit pill changes it without rebuilding the page.
      ValueListenableBuilder(
        valueListenable: _fit,
        builder: (_, fit, _) => DanmakuLayer(
          player: _player,
          episode: _episode,
          fit: docked ? BoxFit.contain : fit,
          picks: _picks,
        ),
      ),
      controls,
    ],
  );

  Widget _videoPlayer(BuildContext context) {
    final fit = _fit.value;
    _resize(fit);
    final enableAniSkip = ref.read(enableAniSkipStateProvider);
    final enableAutoSkip = ref.read(enableAutoSkipStateProvider);
    final aniSkipTimeoutLength = ref.read(aniSkipTimeoutLengthStateProvider);
    final skipIntroLength = ref.read(defaultSkipIntroLengthStateProvider);
    final splitSettingsTv = isTv && _tvSettingsOpen;
    final docked = splitSettingsTv;
    final insets = MediaQuery.viewPaddingOf(context);
    final Widget player = Stack(
      children: [
        if (_videoTextureVisible)
          Video(
            // Picture-in-picture when leaving the app (a setting), or from the
            // top bar's button; without it the app pauses when leaving.
            pip: PipConfig(autoEnter: ref.read(pipOnLeaveStateProvider)),
            onPipEvent: _onPipEvent,
            pauseUponEnteringBackgroundMode: false,
            subtitleViewConfiguration: SubtitleViewConfiguration(
              visible: false,
              style: subtitleTextStyle(ref),
            ),
            // Docked in the split view, always contain so the whole frame shows
            // at its true aspect ratio rather than cropping to the narrower slot.
            fit: docked ? BoxFit.contain : fit,
            key: _key,
            controls: (state) => _overVideoFilters(
              (isTv && ref.read(tvPlayerStyleProvider))
                  ? (_tvSettingsOpen ? const SizedBox.shrink() : tvControls())
                  : (isDesktop || isTv)
                  ? DesktopControllerWidget(
                      videoController: _controller,
                      topButtonBarWidget: topButtonBar(context),
                      videoStatekey: _key,
                      bottomButtonBarWidget: desktopBottomButtonBar(context),
                      streamController: _streamController,
                      seekToWidget: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ShioriSpace.s12,
                        ),
                        child: Row(children: [seekToWidget()]),
                      ),
                      tempDuration: (value) {
                        _tempPosition.value = value;
                      },
                      doubleSpeed: (value) {
                        _isDoubleSpeed.value = value ?? false;
                      },
                      skipIntroLength: () =>
                          _picks.introLength ?? skipIntroLength,
                      desktopFullScreenPlayer: widget.desktopFullScreenPlayer,
                      chapterMarks: _chapterMarks,
                      revealControls: _revealControls,
                      skipRanges: _skipRanges,
                      openEpisode: (episode) =>
                          pushToNewEpisode(context, episode),
                    )
                  : MobileControllerWidget(
                      videoController: _controller,
                      topButtonBarWidget: topButtonBar(context),
                      videoStatekey: _key,
                      bottomButtonBarWidget: mobileBottomButtonBar(context),
                      streamController: _streamController,
                      revealControls: _revealControls,
                      chapterMarks: _chapterMarks,
                      isLocked: _isLocked,
                      skipRanges: _skipRanges,
                      openEpisode: (episode) =>
                          pushToNewEpisode(context, episode),
                    ),
              docked: docked,
            ),
            controller: _controller,
            // When docked left for the settings panel, fill the (narrower) slot
            // the Row gives us rather than forcing full-screen width.
            width: docked ? null : context.width(1),
            height: docked ? null : context.height(1),
          )
        else
          const SizedBox.expand(),
        Stack(
          alignment: AlignmentDirectional.center,
          children: [
            Positioned(
              top: 30,
              child: ValueListenableBuilder<bool>(
                valueListenable: _isDoubleSpeed,
                builder: (context, snapshot, _) {
                  return Text.rich(
                    textAlign: TextAlign.center,
                    TextSpan(
                      style: TextStyle(
                        background: Paint()
                          ..color = context.shiori.color.ink0
                          ..strokeWidth = 30.0
                          ..strokeJoin = StrokeJoin.round
                          ..style = PaintingStyle.stroke,
                      ),
                      children: snapshot
                          ? [
                              TextSpan(
                                text: " 2X ",
                                style: TextStyle(
                                  fontSize: context.shiori.text.body.fontSize,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Icon(
                                  Symbols.fast_forward_rounded,
                                  fill: 1,
                                ),
                              ),
                            ]
                          : [],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        // Above the floating panel, on its right edge, where the eye already
        // goes for what comes next.
        if (enableAniSkip && _skips.isNotEmpty)
          Positioned(
            right: insets.right + ShioriSpace.s8,
            bottom: insets.bottom + _aboveControlsPanel,
            child: ValueListenableBuilder<bool>(
              valueListenable: _isLocked,
              builder: (context, isLocked, _) {
                if (isLocked) return const SizedBox.shrink();
                return ValueListenableBuilder<_AniSkipPhase>(
                  valueListenable: _skipPhase,
                  builder: (context, phase, _) {
                    if (phase == _AniSkipPhase.none) {
                      return const SizedBox.shrink();
                    }
                    return AniSkipCountDownButton(
                      key: Key('skip_${phase.name}'),
                      autoSkip: enableAutoSkip,
                      timeoutLength: aniSkipTimeoutLength,
                      skipTypeText: switch (phase) {
                        _AniSkipPhase.opening => context.l10n.skip_opening,
                        _AniSkipPhase.ending => context.l10n.skip_ending,
                        _ => context.l10n.skip_recap,
                      },
                      player: _player,
                      aniSkipResult: _skips[phase],
                    );
                  },
                );
              },
            ),
          ),
        // "Next episode in 12 s" over the last seconds, when the player is set
        // to roll on: say so, and let the viewer stay.
        if (hasNextEpisode)
          Positioned(
            right: insets.right + ShioriSpace.s16,
            bottom: insets.bottom + _aboveControlsPanel + ShioriSpace.s48,
            child: Consumer(
              builder: (context, ref, _) {
                if (!ref.watch(autoPlayNextEpisodeProvider)) {
                  return const SizedBox.shrink();
                }
                return ListenableBuilder(
                  listenable: Listenable.merge([_stayOnEpisode, playerSleep]),
                  builder: (context, _) => !_goesOn
                      ? const SizedBox.shrink()
                      : ValueListenableBuilder<int?>(
                          valueListenable: _endsIn,
                          builder: (context, seconds, _) => seconds == null
                              ? const SizedBox.shrink()
                              : UpNextChip(
                                  secondsLeft: seconds,
                                  onPlayNow: () => pushToNewEpisode(
                                    context,
                                    _streamController.getNextEpisode(),
                                  ),
                                  onCancel: () => _stayOnEpisode.value = true,
                                ),
                        ),
                );
              },
            ),
          ),
        ValueListenableBuilder(
          valueListenable: playbackFailure,
          builder: (_, failure, _) => failure == null
              ? const SizedBox.shrink()
              : PlaybackFailureCard(failure: failure),
        ),
        if (_showGestureHint)
          Positioned.fill(
            child: GestureHintOverlay(
              onDismiss: () {
                markGestureHintSeen();
                setState(() => _showGestureHint = false);
              },
            ),
          ),
      ],
    );
    if (!docked) return player;
    // YouTube-style split: video docks left (a single focusable unit — Left
    // from the panel focuses it, Select toggles play/pause), a gap, then the
    // settings panel on the right.
    final accent = context.shiori.color.accentInk;
    return ColoredBox(
      color: Colors.black,
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(ShioriSpace.s16),
              child: TvVideoFocusFrame(
                accent: accent,
                player: _player,
                focusNode: _tvVideoFocus,
                onSelect: () => _player.playOrPause(),
                onExitRight: () => _tvPanelFocus.requestFocus(),
                child: player,
              ),
            ),
          ),
          TvPlayerSettingsPanel(
            player: _player,
            speedListenable: _playbackSpeed,
            onSetSpeed: settingsSetPlaybackSpeed,
            selectedShaderListenable: _selectedShader,
            qualityOptions: tvQualityOptions,
            subtitleOptions: tvSubtitleOptions,
            audioOptions: tvAudioOptions,
            headerFocusNode: _tvPanelFocus,
            onExitLeft: () => _tvVideoFocus.requestFocus(),
            onClose: () => setState(() => _tvSettingsOpen = false),
          ),
        ],
      ),
    );
  }

  Future<void> _showShareScreenshotActions(
    BuildContext sheetContext,
    Chapter episode, {
    void Function(bool)? onChanged,
  }) => showAnimeShareScreenshotActions(
    sheetContext,
    episode: episode,
    player: _player,
    currentPosition: _currentPosition.value,
    includeSubtitles: () => _includeSubtitles,
    onIncludeSubtitlesChanged: (value) {
      setState(() => _includeSubtitles = value);
    },
    onChanged: onChanged,
  );

  @override
  Widget build(BuildContext context) {
    final body = _videoPlayer(context);
    // Desktop already gets player keyboard shortcuts through media_kit's
    // DesktopControllerWidget. On mobile / Android TV the controls have none,
    // so wrap the player so a physical keyboard or TV remote can drive
    // playback too. See #668 / #729.
    final content = Scaffold(
      body: isDesktop ? body : wrapWithPlayerShortcuts(body),
    );

    if (isDesktop) return content;

    return ValueListenableBuilder<bool>(
      valueListenable: _isLocked,
      builder: (context, isLocked, _) {
        return PopScope(
          canPop: !isLocked,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              _revealControls.value++;
            }
          },
          child: content,
        );
      },
    );
  }
}
