import 'dart:async';
import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/missing_chapters_warning.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/modules/novel/utils/reading_time.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/modules/reader_common/mixins/reader_gestures.dart';
import 'package:mangayomi/modules/reader_common/widgets/auto_scroll_button.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/novel/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel/mixins/novel_pagination_tts_mixin.dart';
import 'package:mangayomi/modules/novel/mixins/novel_straight_on_mixin.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/tts_player_bar.dart';
import 'package:mangayomi/modules/novel/tts/tts_settings_tab.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_transition_page.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_interactive_region.dart';
import 'package:mangayomi/providers/app_font_family.dart';
import 'package:mangayomi/modules/novel/utils/novel_reader_fonts.dart';
import 'package:mangayomi/modules/novel/widgets/novel_bottom_bar.dart';
import 'package:mangayomi/modules/novel/widgets/novel_general_settings_tab.dart';
import 'package:mangayomi/modules/novel/widgets/novel_html_content.dart';
import 'package:mangayomi/modules/novel/widgets/novel_reader_settings_sheet.dart';
import 'package:mangayomi/modules/novel/widgets/novel_tap_zones.dart';
import 'package:mangayomi/modules/widgets/custom_draggable_tabbar.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:mangayomi/services/discovery/service_availability.dart'
    show isNetworkFailure;
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/modules/more/download_queue/download_ahead.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/services/http/m_client.dart' show hasWebView;
import 'package:mangayomi/services/keep_awake.dart';
import 'package:window_manager/window_manager.dart';
import 'package:mangayomi/modules/reader_common/mixins/reader_auto_scroll.dart';

class NovelReaderView extends ConsumerStatefulWidget {
  final int chapterId;
  const NovelReaderView({super.key, required this.chapterId});

  @override
  ConsumerState<NovelReaderView> createState() => _NovelReaderViewState();
}

class _NovelReaderViewState extends ConsumerState<NovelReaderView> {
  // Kept for the route's life: the chapter's text is cached by this object.
  late final Chapter chapter = chapterRepository.getById(widget.chapterId);

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(getHtmlContentProvider(chapter: chapter));

    return NovelWebView(chapter: chapter, result: result);
  }
}

class NovelWebView extends ConsumerStatefulWidget {
  const NovelWebView({super.key, required this.chapter, required this.result});

  final Chapter chapter;
  final AsyncValue<(String, EpubNovel?)> result;

  @override
  ConsumerState createState() {
    return _NovelWebViewState();
  }
}

class _NovelWebViewState extends ConsumerState<NovelWebView>
    with
        TickerProviderStateMixin,
        WidgetsBindingObserver,
        ReaderAutoScroll,
        NovelPaginationAndTtsMixin<NovelWebView>,
        NovelStraightOnMixin<NovelWebView> {
  @override
  ValueNotifier<bool> get autoScrollEnabled => _autoScroll;
  @override
  ValueNotifier<double> get autoScrollSpeed => _pageOffset;
  @override
  ScrollController get autoScrollController => scrollController;
  @override
  bool get canAutoScroll => _isContinuousMode();

  /// Resolved in [initState]: `ref` is unavailable if `dispose` is first to read it.
  @override
  late final NovelReaderController readerController;
  ProviderSubscription<Object?>? _controllerHold;
  @override
  final scrollController = ScrollController(
    initialScrollOffset: 0,
    keepScrollOffset: true,
  );
  late PageMode _pageMode = readerController.getPageMode();
  late final _readerModeNotifier = ValueNotifier<ReaderMode>(
    readerController.getReaderMode(),
  );
  ReaderMode get _readerMode => _readerModeNotifier.value;
  set _readerMode(ReaderMode mode) => _readerModeNotifier.value = mode;

  @override
  bool scrolled = false;
  @override
  bool scrollRestoreScheduled = false;
  @override
  double offset = 0;
  @override
  double maxOffset = 0;
  int fontSize = 14;

  final Stopwatch _readingStopwatch = Stopwatch();
  int? _discordReaderSession;

  void onScroll() {
    if (scrollController.hasClients) {
      maxOffset = textScrollExtent;
      offset = min(scrollController.offset, maxOffset);
      rebuildDetail.add(offset);
    }
  }

  /// Saves how far the chapter was read, once its position was restored:
  /// leaving before that saved 0 over its progress, and a chapter shorter
  /// than the screen counts as read.
  int _countedSeconds = 0;

  void _saveHistory() {
    final seconds = _readingStopwatch.elapsed.inSeconds;
    readerController.setHistoryUpdate(
      elapsedSeconds: seconds - _countedSeconds,
    );
    _countedSeconds = seconds;
  }

  void _saveProgress() {
    updatePaginatedOffsetBeforeDispose(_readerMode);
    if (!scrolled) return;
    final whole = maxOffset == 0;
    readerController.setChapterOffset(
      whole ? 1 : offset,
      whole ? 1 : maxOffset,
      true,
    );
  }

  @override
  void dispose() {
    // On a chapter switch the new reader already owns the screen: volume key
    // paging, orientation, brightness, keep awake and fullscreen.
    final switching = ReaderChapterNavigation.consume();
    _readingStopwatch.stop();
    _controllerHold?.close();
    WidgetsBinding.instance.removeObserver(this);
    if (!switching) {
      VolumeKeys.disable();
      releaseReaderOrientation();
      applyReaderScreenBrightness(-1);
    }
    _saveProgress();
    _saveHistory();
    // After the save above, which may be what marks this chapter read.
    unawaited(PendingDownloadDeletions.flush());
    scrollController.removeListener(onScroll);
    scrollController.dispose();
    rebuildDetail.close();
    disposeAutoScroll();
    _autoScroll.removeListener(onAutoScrollChanged);
    _autoScroll.value = false;
    _autoScroll.dispose();
    _autoScrollPage.dispose();
    _readerModeNotifier.dispose();
    _keyboardFocusNode.dispose();
    _ttsDoneSub?.cancel();
    disposePaginationAndTts(stopSpeech: !_handingOffSpeech);
    if (switching) {
      // Chapter switch: the new reader owns fullscreen now.
    } else if (isDesktop) {
      setFullScreen(value: false);
    } else {
      restoreSystemUI();
    }
    final discordReaderSession = _discordReaderSession;
    if (discordReaderSession != null) {
      unawaited(discordRpc?.endReaderSession(discordReaderSession));
    }
    if (!switching) KeepAwake.release(KeepAwake.reading);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final keepOn = ref.read(keepScreenOnReaderStateProvider);
    // Control Center, a notification or a call: volume changed there isn't a
    // page turn, so the buttons go back to the system until the reader
    // returns.
    if (state == AppLifecycleState.inactive) VolumeKeys.disable();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _readingStopwatch.stop();
      if (keepOn) {
        KeepAwake.release(KeepAwake.reading);
      }
      // iOS may kill the app in the background, without calling dispose.
      _saveProgress();
      _saveHistory();
      // The volume buttons are the system's again while away.
      VolumeKeys.disable();
      applyReaderScreenBrightness(-1);
    } else if (state == AppLifecycleState.resumed) {
      _readingStopwatch.start();
      if (keepOn) {
        KeepAwake.hold(KeepAwake.reading);
      }
      _setVolumeKeys(ref.read(volumeKeysPagingStateProvider));
      applyReaderScreenBrightness(
        ref.read(readerScreenBrightnessStateProvider),
      );
      _catchUp();
    }
  }

  /// Takes the volume buttons for page turns while [on], as the manga
  /// reader does: volume down turns forward, volume up back, unless
  /// inverted.
  void _setVolumeKeys(bool on) {
    if (!on) {
      VolumeKeys.disable();
      return;
    }
    VolumeKeys.enable((up) {
      if (!mounted) return;
      final inverted = ref.read(volumeKeysInvertedStateProvider);
      _onBtnTapped((inverted ? up : !up) ? 100 : -100);
    });
  }

  void _initWakelock() {
    final keepOn = ref.read(keepScreenOnReaderStateProvider);
    if (keepOn) {
      KeepAwake.hold(KeepAwake.reading);
    }
  }

  @override
  late Chapter chapter = widget.chapter;
  @override
  EpubNovel? epubBook;

  @override
  final StreamController<double> rebuildDetail =
      StreamController<double>.broadcast();

  /// Whether this chapter, read aloud to its end, handed the voice to the
  /// next.
  bool _handingOffSpeech = false;

  /// Opened to continue reading aloud from this paragraph, not the screen's.
  int? _readOnAt;

  /// Opened by the chapter read aloud before it: continues reading from this
  /// paragraph once the text has loaded.
  int? _readingOnFrom;
  StreamSubscription<bool>? _ttsDoneSub;

  /// The chapter being read aloud: this one, or one the voice moved on to
  /// while the app was in the background, which opens on return.
  late Chapter _spoken = readerController.chapter;

  @override
  bool get readingAloudHere => _spoken.id == chapter.id;

  /// Whether the app is in the background, where nothing is drawn.
  bool get _away => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.paused ||
    AppLifecycleState.hidden ||
    AppLifecycleState.detached => true,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    // Before anything that can fail, so the controller dispose() needs is
    // always there: this is the whole point of not leaving it lazy.
    final controller = novelReaderControllerProvider(chapter: chapter);
    // Listened to so its hold on the chapter lasts while the reader is open.
    _controllerHold = ref.listenManual(controller, (_, _) {});
    readerController = ref.read(controller.notifier);
    WidgetsBinding.instance.addObserver(this);
    _readingStopwatch.start();
    _autoScroll.addListener(onAutoScrollChanged);
    _initWakelock();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _setVolumeKeys(ref.read(volumeKeysPagingStateProvider));
        applyReaderOrientation(ref.read(readerOrientationStateProvider));
        applyReaderScreenBrightness(
          ref.read(readerScreenBrightnessStateProvider),
        );
        downloadAhead(ref, chapter);
      }
      scrollController.addListener(onScroll);
      final initFontSize = ref.read(novelFontSizeStateProvider);
      setState(() {
        fontSize = initFontSize;
      });
      if (_autoScroll.value && _isContinuousMode()) {
        startAutoScroll();
      }
    });
    if (!isDesktop && ref.read(fullScreenReaderStateProvider)) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    }
    _discordReaderSession = discordRpc?.beginReaderSession();
    discordRpc?.showChapterDetails(ref, chapter);

    initTtsSubscriptions();
    // Taken at once, so a chapter that fails to load, or is left before it
    // loads, leaves no read-on position for a later one.
    _readingOnFrom = NovelTtsService.instance.readOnFrom;
    NovelTtsService.instance.readOnFrom = null;
    _ttsDoneSub = NovelTtsService.instance.chapterDoneStream.listen(_readOn);
    _describeSpeech(_spoken);
  }

  /// The source's headers, for its pictures and its cover.
  @override
  late final Map<String, String>? imageHeaders =
      readerController.getManga().isLocalArchive != true
      ? ref.read(
          headersProvider(
            source: readerController.getManga().source!,
            lang: readerController.getManga().lang!,
            sourceId: readerController.getManga().sourceId,
          ),
        )
      : null;

  /// Sets the lock screen's Now Playing info while reading aloud: [ch], the
  /// book and its cover.
  void _describeSpeech(Chapter ch) {
    final manga = readerController.getManga();
    NovelTtsService.instance.describe(
      title: ch.name ?? '',
      artist: manga.name,
      artworkKey: 'title-${manga.id}',
      artwork: () =>
          NowPlaying.coverOf(manga, headers: mounted ? imageHeaders : null),
    );
  }

  // Read aloud to its end, or past it with ⏭, the chapter opens the next,
  // which continues reading.
  Future<void> _readOn(bool skipped) async {
    if (!mounted || _handingOffSpeech) return;
    // Heard to its end: read, wherever the scroll position was left.
    readerController.setChapterOffset(
      1,
      1,
      true,
      of: readingAloudHere ? null : _spoken,
    );
    if (!skipped && !ref.read(ttsReadOnStateProvider)) return;
    if (_away || !readingAloudHere) return _readOnUnseen();
    if (_nextChapter == null) return;
    _handingOffSpeech = true;
    NovelTtsService.instance.readOnFrom = 0;
    // Nobody is there to answer a gap warning while the voice reads on.
    if (!await _goToChapter(true, confirmGap: false)) {
      _handingOffSpeech = false;
      NovelTtsService.instance.readOnFrom = null;
    }
  }

  // In the background nothing is drawn, so no chapter opens: the voice reads
  // on by itself, marking each chapter it finishes as read, and the screen
  // catches up on return.
  Future<void> _readOnUnseen() async {
    final tts = NovelTtsService.instance;
    // iOS only keeps the app running in the background while audio plays, and
    // the next chapter's text may take a while to load.
    final task = await beginIosBackgroundTask('read aloud');
    try {
      var from = _spoken;
      for (
        var next = readerController.chapterAfter(from);
        next != null;
        next = readerController.chapterAfter(next)
      ) {
        final (html, _) = await ref.read(
          getHtmlContentProvider(chapter: next).future,
        );
        if (!mounted) return;
        from = next;
        // A page of images has nothing to read.
        if (tts.extractParagraphs(html).isEmpty) {
          readerController.setChapterOffset(1, 1, true, of: next);
          continue;
        }
        _spoken = next;
        unawaited(readerController.setHistoryUpdate(of: next));
        _describeSpeech(next);
        unawaited(tts.speak(html));
        AppLogger.log('[read aloud] on to ${next.name} while away');
        break;
      }
    } catch (e) {
      AppLogger.log('[read aloud] could not read on: $e');
    } finally {
      await endIosBackgroundTask(task);
    }
    if (mounted && !_away) _catchUp();
  }

  /// Back in the foreground after reading on in the background: opens the
  /// chapter being read at its position, still reading if it was.
  void _catchUp() {
    if (!mounted || _handingOffSpeech || readingAloudHere) return;
    final tts = NovelTtsService.instance;
    final total = tts.paragraphs.length;
    if (total > 0) {
      readerController.setChapterOffset(
        tts.currentIndex.toDouble(),
        total.toDouble(),
        true,
        of: _spoken,
      );
    }
    _handingOffSpeech = true;
    if (tts.state == TtsState.playing) tts.readOnFrom = tts.currentIndex;
    unawaited(tts.stop());
    ReaderChapterNavigation.markNavigatingToChapter();
    pushReplacementMangaReaderView(context: context, chapter: _spoken);
  }

  // Looked up once: each lookup builds the whole chapter list.
  late final Chapter? _nextChapter = readerController.hasNextChapter
      ? readerController.getNextChapter()
      : null;
  late final bool _hasPrevChapter = readerController.hasPreviousChapter;

  // After the chapter's text: the next chapter, or the way back at the end.
  Widget _endPage() => ChapterTransitionPage(
    currentChapter: chapter,
    nextChapter: _nextChapter,
    mangaName: readerController.getMangaName(),
    readerMode: _readerMode,
  );

  late bool _isBookmarked = readerController.getChapterBookmarked();

  bool _isView = false;
  final _keyboardFocusNode = FocusNode();

  Color _backgroundColor(BuildContext context) =>
      context.shiori.color.ink1.withValues(alpha: Alphas.chrome);

  void _setFullScreen({bool? value}) async {
    if (isDesktop) {
      value = await windowManager.isFullScreen();
      if (!mounted) return;
      setFullScreen(value: !value);
    }
    final bool isOn = value ?? ref.read(fullScreenReaderStateProvider);
    ref.read(fullScreenReaderStateProvider.notifier).set(!isOn);
  }

  late final _autoScroll = ValueNotifier(
    readerController.autoScrollValues().$1,
  );
  late final _pageOffset = ValueNotifier(
    readerController.autoScrollValues().$2,
  );
  late final _autoScrollPage = ValueNotifier(_autoScroll.value);

  bool _isContinuousMode() {
    return _readerMode.isContinuous;
  }

  /// Goes to either next or previous chapter
  ///
  /// The [next] parameter determines the navigation direction:
  /// - `true` -> navigate to next chapter
  /// - `false` -> navigate to previous chapter
  ///
  /// If the reader is already at the first or last chapter (depending on
  /// the direction), the method returns without navigating.
  /// Returns whether it moved to the chapter.
  Future<bool> _goToChapter(bool next, {bool confirmGap = true}) async {
    if (next && !readerController.hasNextChapter) return false;
    if (!next && !readerController.hasPreviousChapter) return false;
    final chapter = next
        ? readerController.getNextChapter()
        : readerController.getPrevChapter();
    if (next &&
        confirmGap &&
        !await confirmSkippingMissingChapters(
          context,
          readerController,
          chapter,
        )) {
      return false;
    }
    if (!mounted) return false;
    ReaderChapterNavigation.markNavigatingToChapter();
    pushReplacementMangaReaderView(context: context, chapter: chapter);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(volumeKeysPagingStateProvider, (_, on) {
      _setVolumeKeys(on);
    });
    ref.listen<int>(readerOrientationStateProvider, (_, value) {
      applyReaderOrientation(value);
    });
    ref.listen<int>(readerScreenBrightnessStateProvider, (_, value) {
      applyReaderScreenBrightness(value);
    });
    ref.listen(keepScreenOnReaderStateProvider, (_, next) {
      if (next) {
        KeepAwake.hold(KeepAwake.reading);
      } else {
        KeepAwake.release(KeepAwake.reading);
      }
    });
    final backgroundColor = ref.watch(backgroundColorStateProvider);
    final fullScreenReader = ref.watch(fullScreenReaderStateProvider);
    final doublePageAuto = ref.watch(novelDoublePageAutoStateProvider);
    final orientation = MediaQuery.orientationOf(context);
    final effectivePageMode = doublePageAuto
        ? (orientation == Orientation.landscape
              ? PageMode.doublePage
              : PageMode.onePage)
        : _pageMode;

    syncPaginationModeTransition(
      effectivePageMode: effectivePageMode,
      readerMode: _readerMode,
      autoScroll: _autoScroll,
      stopAutoScroll: stopAutoScroll,
      startAutoScroll: startAutoScroll,
    );

    return ReaderKeyboardHandler(
      onEscape: () => _goBack(context),
      onFullScreen: () => _setFullScreen(),
      onNextChapter: () => _goToChapter(true),
      onPreviousChapter: () => _goToChapter(false),
      onNextPage: () => _onBtnTapped(100),
      onPreviousPage: () => _onBtnTapped(-100),
      onToggleUI: _isViewFunction,
      onShowShortcuts: () => showReaderShortcuts(
        context,
        zoom: false,
        bindings: ref.read(keyBindingsStateProvider),
      ),
      bindings: ref.watch(keyBindingsStateProvider),
    ).wrapWithKeyboardListener(
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            if (notification.dragDetails != null) {
              isUserDragging = true;
            }
          } else if (notification is ScrollEndNotification) {
            isUserDragging = false;
          }
          if (notification is UserScrollNotification) {
            if (notification.direction == ScrollDirection.idle) {
              if (_isView) {
                _isViewFunction();
              }
            }
          }
          pullStraightOn(notification);
          return true;
        },
        child: Material(
          child: SafeArea(
            top: !fullScreenReader,
            bottom: false,
            child: widget.result.when(
              data: (data) {
                return Stack(
                  children: [
                    Column(
                      children: [
                        Flexible(
                          child: Builder(
                            builder: (context) {
                              epubBook = data.$2;
                              if (currentHtmlContent != data.$1) {
                                currentHtmlContent = data.$1;
                                chapterMinutes = readingMinutes(data.$1);
                              }
                              endPageExtent = straightOnAtEnd
                                  ? 0
                                  : MediaQuery.sizeOf(context).height * 0.7;
                              if (_readingOnFrom != null && ttsSupported) {
                                _readOnAt = _readingOnFrom;
                                _readingOnFrom = null;
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  if (mounted) {
                                    setState(() => showTts = true);
                                  }
                                });
                              }

                              final padding = ref.watch(
                                novelReaderPaddingStateProvider,
                              );
                              final lineHeight = ref.watch(
                                novelReaderLineHeightStateProvider,
                              );
                              final textAlign = ref.watch(
                                novelTextAlignStateProvider,
                              );
                              final removeExtraSpacing = ref.watch(
                                novelRemoveExtraParagraphSpacingStateProvider,
                              );
                              final customBackgroundColor = ref.watch(
                                novelReaderThemeStateProvider,
                              );
                              final customTextColor = ref.watch(
                                novelReaderTextColorStateProvider,
                              );
                              // "Default" is the font the user picked in
                              // Appearance.
                              final fontFamily =
                                  resolveNovelFontFamily(
                                    ref.watch(novelFontFamilyStateProvider),
                                  ) ??
                                  ref.watch(
                                    appFontFamilyProvider.select((t) => t.$2),
                                  );

                              if (!scrollRestoreScheduled &&
                                  _readerMode.isContinuous) {
                                scrollRestoreScheduled = true;
                                Future.delayed(
                                  const Duration(milliseconds: 100),
                                  () {
                                    if (!scrolled &&
                                        mounted &&
                                        scrollController.hasClients) {
                                      scrollController.jumpTo(
                                        textScrollExtent * savedProgress,
                                      );
                                      scrolled = true;
                                      // Measure now, as no scroll may follow.
                                      onScroll();
                                      if (_autoScroll.value &&
                                          _isContinuousMode()) {
                                        startAutoScroll();
                                      }
                                    }
                                  },
                                );
                              }
                              return Consumer(
                                builder: (context, ref, _) {
                                  final fontSize = ref.watch(
                                    novelFontSizeStateProvider,
                                  );
                                  return ValueListenableBuilder<
                                    ({
                                      int paragraph,
                                      int wordStart,
                                      int wordEnd,
                                    })
                                  >(
                                    valueListenable: ttsProgress,
                                    builder: (context, tts, _) {
                                      final parsedTextColor = parseNovelColor(
                                        customTextColor,
                                        fallback: Colors.white,
                                      );
                                      final parsedBackgroundColor =
                                          parseNovelColor(
                                            customBackgroundColor,
                                            // shiori: the book's own styles, set against whatever page colour the reader chose
                                            fallback: const Color(0xFF292832),
                                          );
                                      final textAlignEnum = getNovelTextAlign(
                                        textAlign,
                                      );

                                      if (!_readerMode.isContinuous) {
                                        return buildPaginatedSpreadView(
                                          effectivePageMode: effectivePageMode,
                                          htmlData: data.$1,
                                          endPage: straightOnAtEnd
                                              ? null
                                              : _endPage(),
                                          fontSize: fontSize,
                                          lineHeight: lineHeight,
                                          padding: padding,
                                          fontFamily: fontFamily,
                                          removeExtraSpacing:
                                              removeExtraSpacing,
                                          textAlignEnum: textAlignEnum,
                                          parsedTextColor: parsedTextColor,
                                          parsedBackgroundColor:
                                              parsedBackgroundColor,
                                          tts: tts,
                                        );
                                      }

                                      String htmlData = data.$1;
                                      if (showTts && tts.paragraph >= 0) {
                                        final result = NovelTtsService.instance
                                            .highlightHtml(
                                              data.$1,
                                              tts.paragraph,
                                              wordStart: tts.wordStart,
                                              wordEnd: tts.wordEnd,
                                            );
                                        htmlData = result.$1;
                                      }
                                      return Scrollbar(
                                        controller: scrollController,
                                        interactive: true,
                                        child: GestureDetector(
                                          behavior: HitTestBehavior.translucent,
                                          onTap: () {
                                            _isViewFunction();
                                          },
                                          child: CustomScrollView(
                                            controller: scrollController,
                                            physics:
                                                const BouncingScrollPhysics(),
                                            slivers: [
                                              SliverToBoxAdapter(
                                                child: NovelHtmlContent(
                                                  htmlData: htmlData,
                                                  fontFamily: fontFamily,
                                                  fontSize: fontSize,
                                                  lineHeight: lineHeight,
                                                  padding: padding,
                                                  textAlign: textAlignEnum,
                                                  removeExtraSpacing:
                                                      removeExtraSpacing,
                                                  textColor: parsedTextColor,
                                                  backgroundColor:
                                                      parsedBackgroundColor,
                                                  showTts: showTts,
                                                  tts: tts,
                                                  epubBook: epubBook,
                                                  imageHeaders: imageHeaders,
                                                ),
                                              ),
                                              if (!straightOnAtEnd)
                                                SliverToBoxAdapter(
                                                  child: SizedBox(
                                                    height: endPageExtent,
                                                    child: _endPage(),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        if (ref.watch(novelShowScrollPercentageStateProvider))
                          NovelScrollProgressBanner(
                            rebuildStream: rebuildDetail.stream,
                            isContinuous: _readerMode.isContinuous,
                            cachedPagination: () => cachedPagination,
                            effectivePageMode: effectivePageMode,
                            currentSpreadIndex: () => currentSpreadIndex,
                            offset: () => offset,
                            maxOffset: () => maxOffset,
                          ),
                      ],
                    ),
                    // Keep the end page's buttons tappable under the tap zones.
                    ReaderInteractiveHitTestBlocker(
                      child: NovelTapZones(
                        usePageTapZones: ref.watch(
                          novelTapToScrollStateProvider,
                        ),
                        isContinuousMode: _readerMode.isContinuous,
                        onPageStep: _onBtnTapped,
                        onToggleUi: _isViewFunction,
                      ),
                    ),
                    _appBar(),
                    _bottomBar(backgroundColor, effectivePageMode),
                    ReaderAutoScrollButton(
                      isContinuousMode: _readerMode.isContinuous,
                      isUiVisible: _isView,
                      autoScrollPage: _autoScrollPage,
                      autoScroll: _autoScroll,
                      onToggle: () {
                        _autoScroll.value = !_autoScroll.value;
                      },
                    ),
                    if (ttsSupported && showTts && currentHtmlContent != null)
                      Positioned(
                        // Just above the panel while it is shown.
                        bottom: _isView
                            ? novelBottomBarHeightAbove(context)
                            : 0,
                        left: 0,
                        right: 0,
                        child: TtsPlayerBar(
                          htmlContent: currentHtmlContent!,
                          startParagraph: () {
                            final at = _readOnAt;
                            _readOnAt = null;
                            return at ?? paragraphOnScreen(_readerMode);
                          },
                          onClose: () {
                            if (mounted) {
                              setState(() => showTts = false);
                            }
                          },
                        ),
                      ),
                  ],
                );
              },
              loading: () => scaffoldWith(context, const ShioriLoading()),
              error: (err, stack) {
                if (widget.result.isRefreshing || widget.result.isReloading) {
                  return scaffoldWith(context, const ShioriLoading());
                }
                return scaffoldWith(
                  context,
                  ErrorState(
                    message: isNetworkFailure(err)
                        ? context.l10n.chapter_load_offline_hint
                        : null,
                    detail: errorToastMessage(err),
                    onRetry: () => ref.invalidate(
                      getHtmlContentProvider(chapter: widget.chapter),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      focusNode: _keyboardFocusNode,
    );
  }

  Widget scaffoldWith(BuildContext context, Widget body) {
    return Scaffold(
      backgroundColor: context.shiori.color.ink0,
      appBar: AppBar(
        title: const Text(''),
        leading: BackButton(onPressed: () => Navigator.of(context).pop()),
      ),
      body: body,
    );
  }

  void _goBack(BuildContext context) {
    restoreSystemUI();
    Navigator.pop(context);
  }

  // [value] gives the direction: a screenful in the text, a page when paged.
  void _onBtnTapped(double value) {
    final next = value > 0;
    if (!_readerMode.isContinuous) {
      if (!spreadController.hasClients) return;
      final p = spreadController.position;
      if (next ? p.extentAfter == 0 : p.extentBefore == 0) {
        openSection(next);
      } else if (next) {
        spreadController.nextPage(
          duration: ShioriMotion.standard,
          curve: Curves.easeOut,
        );
      } else {
        spreadController.previousPage(
          duration: ShioriMotion.standard,
          curve: Curves.easeOut,
        );
      }
      return;
    }
    if (!scrollController.hasClients) return;
    final p = scrollController.position;
    if (next ? p.extentAfter == 0 : p.extentBefore == 0) {
      openSection(next);
      return;
    }
    scrollController.animateTo(
      (p.pixels + (next ? 1 : -1) * p.viewportDimension * 0.9).clamp(
        p.minScrollExtent,
        p.maxScrollExtent,
      ),
      duration: ShioriMotion.fast,
      curve: Curves.linear,
    );
  }

  Widget _appBar() {
    return ReaderAppBar(
      chapter: chapter,
      mangaName: readerController.getMangaName(),
      chapterTitle: readerController.getChapterTitle(),
      isVisible: _isView,
      isBookmarked: _isBookmarked,
      backgroundColor: _backgroundColor,
      // In the bottom panel, within reach.
      showChapterList: false,
      onBackPressed: () => Navigator.pop(context),
      onBookmarkPressed: () {
        final bookmarked = readerController.toggleBookmark();
        setState(() => _isBookmarked = bookmarked);
      },
      onWebViewPressed: (chapter.manga.value!.isLocalArchive ?? false)
          ? null
          : () async {
              final manga = chapter.manga.value!;
              final source = getSource(
                manga.lang!,
                manga.source!,
                manga.sourceId,
                installedOnly: true,
              );
              if (source == null) {
                botToast(context.l10n.source_not_added);
                return;
              }
              final base = (source.baseUrl ?? '').replaceFirst(
                RegExp(r'/+$'),
                '',
              );
              final url = chapter.url!.startsWith('/')
                  ? '$base${chapter.url!}'
                  : chapter.url!;
              if (!hasWebView) {
                // The chosen browser, or the system default: the reader cannot
                // show a page here, so the link leaves the app.
                await ExternalBrowser.open(url);
              } else {
                context.push(
                  '/mangawebview',
                  extra: {
                    'url': url,
                    'sourceId': source.id.toString(),
                    'title': chapter.name!,
                  },
                );
              }
            },
    );
  }

  Widget _bottomBar(
    BackgroundColor backgroundColor,
    PageMode effectivePageMode,
  ) {
    return NovelBottomBar(
      chapter: chapter,
      readerController: readerController,
      isVisible: _isView,
      backgroundColor: _backgroundColor,
      rebuildStream: rebuildDetail.stream,
      readerMode: _readerMode,
      effectivePageMode: effectivePageMode,
      cachedPagination: () => cachedPagination,
      currentSpreadIndex: () => currentSpreadIndex,
      spreadController: spreadController,
      scrollController: scrollController,
      textScrollExtent: () => textScrollExtent,
      offset: () => offset,
      maxOffset: () => maxOffset,
      chapterMinutes: () => chapterMinutes,
      hasPrevChapter: _hasPrevChapter,
      hasNextChapter: _nextChapter != null,
      ttsSupported: ttsSupported,
      showTts: showTts,
      onFontSizeChanged: (size) => setState(() => fontSize = size),
      onPageScrub: (scrubbing) {
        pageScrubbing = scrubbing;
        if (!scrubbing) {
          readerController.setChapterOffset(offset, maxOffset, true);
        }
      },
      onLayoutModeCycled: (mode, pageMode) {
        setState(() {
          _readerMode = mode;
          _pageMode = pageMode;
        });
      },
      onToggleTts: () {
        if (showTts) NovelTtsService.instance.stop();
        setState(() {
          showTts = !showTts;
        });
      },
      onOpenSettings: () async {
        bool autoScrollAlreadyFalse = _autoScroll.value == false;
        if (!autoScrollAlreadyFalse) {
          _autoScroll.value = false;
        }
        await customDraggableTabBar(
          tabs: [
            Tab(text: context.l10n.reader),
            Tab(text: context.l10n.general),
            if (ttsSupported) Tab(text: context.l10n.book_read_aloud),
          ],
          children: [
            ReaderSettingsTab(
              readerController: readerController,
              currentReaderMode: _readerMode,
              onReaderModeChanged: (newMode) {
                setState(() {
                  _readerMode = newMode;
                });
              },
              currentPageMode: effectivePageMode,
              onPageModeChanged: (newMode) {
                setState(() {
                  _pageMode = newMode;
                });
              },
            ),
            GeneralSettingsTab(
              autoScrollPage: _autoScrollPage,
              autoScroll: _autoScroll,
              readerController: readerController,
              pageOffset: _pageOffset,
              readerMode: _readerModeNotifier,
            ),
            if (ttsSupported) const TtsSettingsTab(),
          ],
          context: context,
        );
        if (!autoScrollAlreadyFalse || _autoScroll.value) {
          if (_autoScrollPage.value && _isContinuousMode()) {
            _autoScroll.value = true;
          }
        }
      },
    );
  }

  void _isViewFunction() {
    final fullScreenReader = ref.read(fullScreenReaderStateProvider);
    if (mounted) {
      setState(() {
        _isView = !_isView;
      });
    }
    if (fullScreenReader) {
      if (_isView) {
        restoreSystemUI();
      } else {
        SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
      }
    }
  }
}
