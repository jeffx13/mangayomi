import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/browse/extension/widgets/update_extension.dart';
import 'package:mangayomi/modules/player/anime_stream_page.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_background_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_orientation_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_session_mixin.dart';
import 'package:mangayomi/modules/player/player_session.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/utils/player_lifecycle.dart';
import 'package:mangayomi/modules/player/utils/player_lock.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/utils/videos_ahead.dart';
import 'package:mangayomi/modules/player/widgets/player_levels.dart';
import 'package:mangayomi/modules/player/widgets/sound_page.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_bar_title.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart'
    show buildWebViewData;
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/services/torrent_server.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Asks for the videos of the episode of [session], and plays them.
class AnimeEpisodeView extends riv.ConsumerStatefulWidget {
  const AnimeEpisodeView({super.key, required this.session, this.kept = false});

  final PlayerSession session;

  /// Without a page: it draws nothing and leaves the screen alone.
  final bool kept;

  @override
  riv.ConsumerState<AnimeEpisodeView> createState() => _AnimeEpisodeViewState();
}

/// The player pages there are: two while one replaces another.
int _openPages = 0;

class _AnimeEpisodeViewState extends riv.ConsumerState<AnimeEpisodeView> {
  late Chapter episode =
      VideosAhead.handedTo(widget.session.opened.id!) ?? widget.session.opened;
  List<String> _infoHashList = [];

  /// The videos on their way: a page left before they arrive still has to let
  /// go of their torrents.
  Future<VideoList>? _coming;
  bool _arrived = false;

  /// The videos the open player has, kept when its source fails or has none
  /// on being asked again: the card over the picture says so.
  VideoList? _playing;
  bool desktopFullScreenPlayer = false;
  bool _episodeReplacementInProgress = false;

  /// Opened by Next, autoplay or the episode list to replace another
  /// episode's player, which is only disposed once this one has started.
  bool _continuing = false;
  bool _playerBuilt = false;

  /// Waits for the other episodes of a show another device sent, which may
  /// have come with this one alone: without them nothing follows it.
  late bool _listLoading = episode.manga.value?.neverLoaded ?? false;

  @override
  void initState() {
    super.initState();
    if (widget.kept) {
      _tellWithoutPage();
    } else {
      _openPages++;
      _continuing = ReaderChapterNavigation.isNavigatingToChapter;
    }
    if (_listLoading) unawaited(_loadList());
  }

  /// Started from the small bar, which then says why no file came.
  void _tellWithoutPage() {
    void failed(String said) => widget.session.failed(
      said,
      retry: () => ref.invalidate(getVideoListProvider(episode: episode)),
    );
    ref.listenManual(getVideoListProvider(episode: episode), (_, videos) {
      if (!widget.kept || videos.isLoading) return;
      switch (videos) {
        case riv.AsyncError(:final error):
          failed(failureInWords(error));
        case riv.AsyncData(:final value) when value.$1.isEmpty:
          failed(context.l10n.video_list_empty);
        default:
      }
    });
  }

  @override
  void didUpdateWidget(AnimeEpisodeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.kept == oldWidget.kept) return;
    if (!widget.kept) {
      _openPages++;
      return;
    }
    _openPages--;
    if (isDesktop && desktopFullScreenPlayer) {
      desktopFullScreenPlayer = false;
      unawaited(setFullScreen(value: false));
    }
  }

  Future<void> _loadList() async {
    try {
      await ref
          .read(
            updateMangaDetailProvider(
              mangaId: episode.mangaId,
              isInit: true,
              showToast: false,
            ).future,
          )
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      AppLogger.log('[player] the other episodes did not load: $e');
    }
    if (!mounted) return;
    setState(() {
      episode.name = chapterRepository.resolveForReading(episode).name;
      episode.manga.loadSync();
      _listLoading = false;
    });
  }

  @override
  void dispose() {
    final kept = widget.kept;
    // Replaced by another episode's player, which keeps the screen as it is.
    final switching =
        !kept &&
        (ReaderChapterNavigation.consume() || _episodeReplacementInProgress);
    if (shouldExitDesktopFullscreenOnDispose(
      isDesktop: isDesktop,
      isFullscreen: desktopFullScreenPlayer,
      isEpisodeReplacement: switching,
    )) {
      unawaited(setFullScreen(value: false));
    }
    if (!kept) _openPages--;
    if (switching) {
      MTorrentServer.handOver(_infoHashList);
    } else {
      for (var infoHash in _infoHashList) {
        MTorrentServer().removeTorrent(infoHash);
      }
      // Handed to a page that was left before it had its own.
      if (_openPages == 0) MTorrentServer().settleHandOver(const []);
    }
    if (!_arrived) {
      unawaited(_coming?.then((videos) => _letGo(videos.$3), onError: (_) {}));
    }
    if (!switching) {
      if (!kept) restoreSystemUI();
      SeriesPicks.of(episode.mangaId).heldServer = null;
      // A player opened meanwhile listens to both, and may not rebuild now.
      scheduleMicrotask(() {
        playerSleep.set(null);
        if (!kept) playerLocked.value = false;
      });
    }
    if (_continuing && !_playerBuilt && !switching && !isDesktop) {
      releaseHandedOverOrientation();
      PlayerLevels.releaseHandedOver();
      NowPlaying.endVideo();
    }
    super.dispose();
  }

  /// The torrents of videos nobody waited for: another page on screen may
  /// play the same, and then decides.
  static void _letGo(List<String> hashes) {
    if (_openPages > 0) return MTorrentServer.handOver(hashes);
    hashes.forEach(MTorrentServer().removeTorrent);
  }

  /// Whether the page of sound is due, as far as it is known without a player.
  bool get _sound {
    final file = episode.manga.value?.isLocalArchive ?? false
        ? episode.archivePath
        : null;
    return !isTv &&
        (saidToBeSound(episode, address: file, isLocal: true) ?? false);
  }

  Widget _buildLoading() {
    if (widget.kept) return const SizedBox.shrink();
    if (_sound) {
      setPlayerSystemUI(sound: true);
      final afresh =
          AnimePlayerSessionMixin.startsOver == episode.id ||
          settingsRepository.current.incognitoMode!;
      return SoundPageOpening(
        episode: episode,
        place: afresh ? Duration.zero : keptPlaceOf(episode),
        onBack: _leave,
      );
    }
    return _stateScaffold(const ShioriLoading(), onImage: true);
  }

  void _leave() {
    restoreSystemUI();
    Navigator.pop(context);
  }

  /// The back button takes a TV remote's focus: nothing else here does.
  Widget _stateScaffold(Widget body, {bool onImage = false}) {
    if (widget.kept) return const SizedBox.shrink();
    setPlayerSystemUI(sound: _sound);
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
          onPressed: _leave,
        ),
      ),
      body: body,
    );
  }

  /// Offered where the episode's source has an update, which may mend it.
  Widget? _updateAction() {
    final manga = episode.manga.value;
    if (manga == null || (manga.isLocalArchive ?? false)) return null;
    return updateSourceAction(
      getSource(
        manga.lang!,
        manga.source!,
        manga.sourceId,
        installedOnly: true,
      ),
      onUpdated: () {
        if (mounted) ref.invalidate(getVideoListProvider(episode: episode));
      },
    );
  }

  /// Where a viewer sees why the source gives no video, or passes its check.
  VoidCallback? get _openWebView {
    if (episode.manga.value?.isLocalArchive ?? true) return null;
    final data = buildWebViewData(episode);
    if (data == null) return null;
    return () async {
      await context.push("/mangawebview", extra: data);
      if (mounted) ref.invalidate(getVideoListProvider(episode: episode));
    };
  }

  @override
  Widget build(BuildContext context) {
    final defaultSubtitleLang = ref.watch(defaultSubtitleLangStateProvider);
    final serversData = ref.watch(getVideoListProvider(episode: episode));
    final coming = ref.read(getVideoListProvider(episode: episode).future);
    _coming = coming..ignore();
    return serversData.when(
      skipError: _playing != null,
      data: (data) {
        final (videos, isLocal, infoHashList, mpvDirectory) = data.$1.isEmpty
            ? _playing ?? data
            : data;
        _arrived = true;
        _infoHashList = infoHashList;
        MTorrentServer().settleHandOver(infoHashList);
        if (videos.isEmpty) {
          if (serversData.isLoading) return _buildLoading();
          final openWebView = _openWebView;
          return _stateScaffold(
            ErrorState(
              message: context.l10n.video_list_empty,
              action: _updateAction(),
              autofocusRetry: false,
              onRetry: () =>
                  ref.invalidate(getVideoListProvider(episode: episode)),
              secondaryLabel: openWebView == null ? null : context.l10n.webview,
              secondaryIcon: Symbols.public_rounded,
              onSecondary: openWebView,
            ),
          );
        }

        if (_listLoading) return _buildLoading();

        _playerBuilt = true;
        _playing = (videos, isLocal, infoHashList, mpvDirectory);
        return AnimeStreamPage(
          session: widget.session,
          kept: widget.kept,
          defaultSubtitle: completeLanguageNameEnglish(
            defaultSubtitleLang.toLanguageTag(),
          ),
          episode: episode,
          videos: videos,
          isLocal: isLocal,
          isTorrent: infoHashList.isNotEmpty,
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
        // The back button has the TV's focus; a d-pad still reaches this one.
        return _stateScaffold(
          ErrorState(
            autofocusRetry: false,
            who: episode.manga.value?.source,
            detail: error,
            action: _updateAction(),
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
