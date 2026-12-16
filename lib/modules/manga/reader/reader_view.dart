import 'dart:async';
import 'dart:math';

import 'package:mangayomi/modules/reader_common/missing_chapters_warning.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/modules/more/download_queue/download_ahead.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/manga/reader/subsampling_scale_image_view/subsampling_scale_image_view.dart'
    as ssiv;
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/modules/more/settings/reader/reader_screen.dart'
    show getBackgroundColor, getReaderModeName;
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga/reader/mixins/reader_double_page_mixin.dart';
import 'package:mangayomi/modules/reader_common/mixins/reader_gestures.dart';
import 'package:mangayomi/modules/manga/reader/mixins/reader_input_and_mode_mixin.dart';
import 'package:mangayomi/modules/manga/reader/services/page_navigation_service.dart';
import 'package:mangayomi/modules/manga/reader/mixins/reader_memory_management.dart';
import 'package:mangayomi/modules/manga/reader/mixins/reader_prefetch_mixin.dart';
import 'package:mangayomi/modules/manga/reader/mixins/reader_zoom_control.dart';
import 'package:mangayomi/modules/reader_common/widgets/btn_chapter_list_dialog.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_auto_scroll_sheet.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_overlays.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_page_content.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_page_states.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_settings_modal.dart';
import 'package:mangayomi/modules/manga/reader/widgets/pull_past_start.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_slider_preview_overlay.dart';
import 'package:mangayomi/modules/reader_common/widgets/auto_scroll_button.dart';
import 'package:mangayomi/modules/manga/reader/widgets/page_indicator.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/riverpod.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/modules/manga/reader/utils/reader_page_index_math.dart';
import 'package:mangayomi/modules/manga/reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/modules/manga/reader/providers/manga_reader_provider.dart';
import 'package:mangayomi/services/reader/decoded_image_budget.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:window_manager/window_manager.dart';
import 'package:mangayomi/modules/reader_common/mixins/reader_auto_scroll.dart';

/// Gives back what a reader holds of the screen: volume keys, orientation,
/// brightness, keep awake and fullscreen.
void releaseReaderScreen() {
  VolumeKeys.disable();
  releaseReaderOrientation();
  applyReaderScreenBrightness(-1);
  ReaderDoublePageMixin.pickedWhileAuto = null;
  KeepAwake.release(KeepAwake.reading);
  if (isDesktop) {
    setFullScreen(value: false);
  } else {
    restoreSystemUI();
  }
}

class MangaChapterPageGallery extends ConsumerStatefulWidget {
  const MangaChapterPageGallery({
    super.key,
    required this.chapter,
    required this.chapterUrlModel,
    this.atEnd = false,
  });
  final GetChapterPagesModel chapterUrlModel;

  final Chapter chapter;

  /// Whether the chapter opens at its last page, turned back to from the next
  /// chapter's first, rather than where it was left.
  final bool atEnd;

  @override
  ConsumerState createState() {
    return _MangaChapterPageGalleryState();
  }
}

class _MangaChapterPageGalleryState
    extends ConsumerState<MangaChapterPageGallery>
    with
        TickerProviderStateMixin,
        WidgetsBindingObserver,
        ReaderMemoryManagement,
        ReaderDoublePageMixin,
        ReaderPrefetchMixin,
        ReaderZoomControl,
        PageNavigationMixin,
        ReaderInputAndModeMixin,
        ReaderAutoScroll {
  @override
  ValueNotifier<bool> get autoScrollEnabled => _autoScroll;
  @override
  ValueNotifier<double> get autoScrollSpeed => _pageOffset;
  @override
  ScrollController get autoScrollController => _continuousScrollController;
  @override
  bool get canAutoScroll => _cachedReaderMode.isVerticalContinuous;

  @override
  Chapter get activeChapterForDoublePage => chapter;
  @override
  ReaderController get activeReaderControllerForDoublePage => _readerController;
  @override
  GetChapterPagesModel get activeChapterUrlModelForDoublePage =>
      _chapterUrlModel;
  @override
  ReaderMode get cachedReaderMode => _cachedReaderMode;
  @override
  ReaderMode? get activeReaderMode => ref.read(_currentReaderMode);
  @override
  PageMode get configuredPageMode => _pageMode;
  @override
  Orientation? get lastKnownOrientation => _lastOrientation;
  @override
  int? get currentDoublePageViewIndex => _currentIndex;

  @override
  ScrollController get inputContinuousScrollController =>
      _continuousScrollController;
  @override
  bool get isReverseHorizontalForInput => _isReverseHorizontal;

  @override
  Chapter get activeChapterForPrefetch => chapter;
  @override
  ReaderController get activeReaderControllerForPrefetch => _readerController;
  @override
  int get readIndexForPrefetch => _readIndex;
  @override
  bool get isReverseHorizontalForPrefetch => _isReverseHorizontal;
  @override
  bool get isDoublePageActiveForPrefetch => isDoublePageActive;
  @override
  bool get isVerticalStripForPrefetch => _cachedReaderMode.isVerticalContinuous;

  @override
  void onPageCut(int index, int parts) {
    // Opened at its end, the chapter goes on showing it: the page's last part.
    final held = _readerController.onlyEndShown ? 1 : 0;
    final moved = index < _readIndex + held ? parts - 1 : 0;
    if (!_cachedReaderMode.isContinuous) {
      if (moved > 0) _stayOn(_readIndex + moved);
      return;
    }
    // The strip holds what is on screen in place, once its list counts the
    // parts where they are.
    if (_listController.isAttached) {
      _listController.removeItem(index);
      for (var i = 0; i < parts; i++) {
        _listController.addItem(index + i);
      }
    }
    _show(_currentIndex + moved);
    if (_initialContinuousTargetIndex case final target?
        when index < target + held) {
      _initialContinuousTargetIndex = target + parts - 1;
    }
  }

  @override
  int? get currentZoomPageViewIndex => _currentIndex;
  @override
  bool get isReverseHorizontalForZoom => _isReverseHorizontal;
  @override
  bool get isDoublePageActiveForZoom => isDoublePageActive;
  @override
  int pageViewToActualIndexForZoom(int pageViewIndex) =>
      pageViewToActualIndex(pageViewIndex);
  @override
  void handlePageNavigationFromZoom({required bool forward}) =>
      handlePageNavigation(forward: forward);

  late ReaderController _readerController = ref.read(
    readerControllerProvider(chapter: chapter).notifier,
  );

  final Stopwatch _readingStopwatch = Stopwatch();
  int? _discordReaderSession;

  // Fullscreen is kept when navigating between chapters via pushReplacement:
  // the old widget's dispose runs after the new widget is created, which
  // would clobber the new reader's fullscreen state. See
  // [ReaderChapterNavigation].

  @override
  void dispose() {
    // On a chapter switch the new reader already owns the screen: volume key
    // paging, orientation, brightness, keep awake and fullscreen.
    final switching = ReaderChapterNavigation.consume();
    WidgetsBinding.instance.removeObserver(this);
    if (!switching) {
      releaseReaderScreen();
      // The next chapter's reader shares the decoder, so only a reader that
      // is really closing gives back the pages it holds open.
      ssiv.ffiImageDecoder.clearCache();
      unawaited(trimArchivePages());
    }
    _readingStopwatch.stop();
    _progressSaveTimer?.cancel();
    _hideNavigationOverlayTimer?.cancel();
    _writeHistory();
    _rebuildDetail.close();

    disposePrefetchMixin();
    _currentPageViewIndex.dispose();
    disposeZoomControl();
    disposeAutoScroll();
    _autoScroll.removeListener(onAutoScrollChanged);
    _autoScroll.value = false;
    _autoScroll.dispose();
    _autoScrollPage.dispose();
    _currentPageDisplayIndex.dispose();
    _sliderPreviewIndex.dispose();
    _keyboardFocusNode.dispose();
    _continuousScrollController.removeListener(_scheduleReadProgressListener);
    _listController.removeListener(_scheduleReadProgressListener);
    _continuousScrollController.dispose();
    _listController.dispose();

    _extendedController.dispose();
    final discordReaderSession = _discordReaderSession;
    if (discordReaderSession != null) {
      unawaited(discordRpc?.endReaderSession(discordReaderSession));
    }
    _saveCurrentPage();
    // After the save above, which may be what marks this chapter read.
    unawaited(PendingDownloadDeletions.flush());
    // Releases this reader's own decoded pages. The budget itself is shared
    // with the reader replacing this one on a chapter switch, so clearing it
    // here would throw away images the new reader just decoded.
    disposePreloadManager();
    _readerController.keepAliveLink?.close();
    super.dispose();
  }

  @override
  void didHaveMemoryPressure() {
    DecodedImageBudget.instance.clear();
    ssiv.ffiImageDecoder.clearCache();
    super.didHaveMemoryPressure();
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
      _saveCurrentPage();
      _writeHistory();
      // The volume buttons are the system's again while away (on iOS the
      // volume comes back too), and the reader's on return.
      VolumeKeys.disable();
      applyReaderScreenBrightness(-1);
    } else if (state == AppLifecycleState.resumed) {
      _readingStopwatch.start();
      if (keepOn) {
        KeepAwake.hold(KeepAwake.reading);
      }
      setVolumeKeys(ref.read(volumeKeysPagingStateProvider));
      applyReaderScreenBrightness(
        ref.read(readerScreenBrightnessStateProvider),
      );
    }
  }

  Timer? _progressSaveTimer;
  Timer? _hideNavigationOverlayTimer;
  int _countedSeconds = 0;

  /// Writes the history entry and the reading time not yet counted.
  void _writeHistory() {
    final seconds = _readingStopwatch.elapsed.inSeconds;
    _readerController.setHistoryUpdate(
      elapsedSeconds: seconds - _countedSeconds,
    );
    _countedSeconds = seconds;
  }

  /// Saves the position a few seconds after the last page change, so a kill
  /// loses little of the session.
  void _scheduleProgressSave() {
    _progressSaveTimer?.cancel();
    _progressSaveTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      _saveCurrentPage();
      _writeHistory();
    });
  }

  /// Persists the page read as this chapter's reading position.
  /// Bounds-checked: it runs from dispose, where a throw would skip the rest
  /// of the cleanup (wakelock, super.dispose).
  void _saveCurrentPage() {
    if (_readIndex >= pages.length) return;
    final index = pages[_readIndex].index;
    if (index != null) {
      _readerController.setPageIndex(index, true, _chapterUrlModel.pageUrls);
    }
  }

  late final _autoScroll = ValueNotifier(
    _readerController.autoScrollValues().$1,
  );
  late final _autoScrollPage = ValueNotifier(_autoScroll.value);
  late GetChapterPagesModel _chapterUrlModel = widget.chapterUrlModel;

  late Chapter chapter = widget.chapter;
  // Chapter whose page index _currentPageDisplayIndex holds.
  late int? _displayedChapterId = chapter.id;

  late ReaderMode _cachedReaderMode = _readerController.getReaderMode();
  late PageMode _pageMode = _readerController.getPageMode();
  Orientation? _lastOrientation;
  PageMode? _lastEffectivePageMode;
  late final _currentReaderMode = StateProvider<ReaderMode?>(
    () => _cachedReaderMode,
  );

  /// The saved position within the chapter. It can point past the end when
  /// the source now serves fewer pages than when the chapter was last read.
  late final int _savedPageIndex = min(
    widget.atEnd
        ? widget.chapterUrlModel.uChapDataPreload.length
        : _readerController.getPageIndex(),
    max(0, widget.chapterUrlModel.uChapDataPreload.length - 1),
  );

  /// The place in [pages] of the page read: in double page, the first one of
  /// its spread. [_currentIndex] counts spreads there, and which pages share
  /// one changes with the settings and with every wide page that loads, so on
  /// its own it would not say.
  late int _readIndex = _savedPageIndex;

  /// The page or spread on show, as the view counts them.
  late int _currentIndex = actualToPageViewIndex(_savedPageIndex);
  late final ValueNotifier<int?> _currentPageViewIndex = ValueNotifier(
    _currentIndex,
  );

  /// Notes the page or spread at [index] of the view as the one on show.
  void _show(int index) {
    _currentIndex = index;
    _currentPageViewIndex.value = index;
    _readIndex = pageViewToActualIndex(index);
  }

  /// Whether the reader is moving the pages itself, which leaves the bars up
  /// where the reader's own scrolling hides them.
  bool _jumping = false;

  void _jumpTo(int index) {
    _jumping = true;
    navigationService.jumpToPage(
      index: index,
      readerMode: _cachedReaderMode,
      alignment: widget.atEnd && _initialContinuousJumpPending ? 1 : 0,
    );
    _jumping = false;
  }

  /// Whether [_stayOn] has yet to take the view to its page: what a strip
  /// shows until then is not where the reader is.
  bool _moving = false;

  /// Keeps the page at [actual] of [pages] on show as the view is laid out
  /// anew: its pages, how they pair, or the reading mode changed.
  void _stayOn(int actual) {
    final index = actualToPageViewIndex(actual);
    _show(index);
    _moving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _jumpTo(index);
      WidgetsBinding.instance.addPostFrameCallback((_) => _moving = false);
    });
  }

  /// Cuts the pages by the settings as they are now, staying on the one read.
  void _recutPages({bool sizesChanged = false}) => setState(() {
    final at = recutPages(_readIndex, sizesChanged: sizesChanged);
    if (at != null) _stayOn(at);
  });

  /// The page the slider is being dragged over, for its preview; null when
  /// the slider is not being dragged.
  final ValueNotifier<int?> _sliderPreviewIndex = ValueNotifier(null);

  late final ValueNotifier<int> _currentPageDisplayIndex = ValueNotifier(
    _savedPageIndex,
  );

  late final ListController _listController = ListController();
  late final ScrollController _continuousScrollController = ScrollController();
  bool _readProgressScheduled = false;
  bool _initialContinuousJumpPending = false;
  int? _initialContinuousTargetIndex;

  @override
  void onUserNavigated() {
    _initialContinuousJumpPending = false;
    _initialContinuousTargetIndex = null;
  }

  @override
  void onAutoScrollChanged() {
    if (_autoScroll.value) onUserNavigated();
    super.onAutoScrollChanged();
  }

  void _scheduleReadProgressListener() {
    if (_readProgressScheduled) return;
    _readProgressScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _readProgressScheduled = false;
      if (!mounted) return;
      _readProgressListener();
    });
  }

  final StreamController<double> _rebuildDetail =
      StreamController<double>.broadcast();
  @override
  void initState() {
    super.initState();
    _readingStopwatch.start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // The reading mode's name for a moment, then gone.
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) setState(() => _showModeHint = false);
      });
      setVolumeKeys(ref.read(volumeKeysPagingStateProvider));
      applyReaderOrientation(ref.read(readerOrientationStateProvider));
      applyReaderScreenBrightness(
        ref.read(readerScreenBrightnessStateProvider),
      );
      downloadAhead(ref, chapter);
    });

    // Before anything reads _currentIndex: a double-page index is counted over
    // the pages, and without them the chapter opened at page 1.
    initializePreloadManager(_chapterUrlModel);
    _readerController.onlyEndShown = widget.atEnd;
    final saved = _savedPageIndex;
    if ((saved > 0 || widget.atEnd) && _cachedReaderMode.isContinuous) {
      _initialContinuousJumpPending = true;
      _initialContinuousTargetIndex = _currentIndex;
    }

    _continuousScrollController.addListener(_scheduleReadProgressListener);
    _listController.addListener(_scheduleReadProgressListener);
    initPageNavigation(
      listController: _listController,
      continuousScrollController: _continuousScrollController,
      extendedController: _extendedController,
    );
    _initCurrentIndex();
    _discordReaderSession = discordRpc?.beginReaderSession();
    discordRpc?.showChapterDetails(ref, chapter);
    WidgetsBinding.instance.addObserver(this);
    _autoScroll.addListener(onAutoScrollChanged);
    if (_autoScroll.value && canAutoScroll) {
      startAutoScroll();
    }
    _initWakelock();
  }

  void _initWakelock() {
    final keepOn = ref.read(keepScreenOnReaderStateProvider);
    if (keepOn) {
      KeepAwake.hold(KeepAwake.reading);
    }
  }

  late bool _isBookmarked = _readerController.getChapterBookmarked();

  bool _isView = false;
  final _keyboardFocusNode = FocusNode();

  /// Whether the reading mode's name is shown, as a chapter opens.
  bool _showModeHint = true;

  late final _extendedController = PageController(initialPage: _currentIndex);

  late Axis _scrollDirection = _cachedReaderMode == ReaderMode.vertical
      ? Axis.vertical
      : Axis.horizontal;
  late bool _isReverseHorizontal = _cachedReaderMode.isRTL;

  Color _backgroundColor(BuildContext context) =>
      context.shiori.color.ink1.withValues(alpha: Alphas.chrome);

  /// Toggles fullscreen, going by the window itself on desktop: it may have
  /// left it without the reader.
  void _toggleFullScreen() async {
    final setting = fullScreenReaderStateProvider;
    final on = isDesktop
        ? !await windowManager.isFullScreen()
        : !ref.read(setting);
    if (!mounted) return;
    if (ref.read(setting) == on) _applyFullScreen(on);
    ref.read(setting.notifier).set(on);
  }

  /// Takes the whole screen or gives it back: the window on desktop, elsewhere
  /// the status bar, which stays while the reader's own bars are up.
  void _applyFullScreen(bool on) {
    if (isDesktop) {
      setFullScreen(value: on);
    } else if (on && !_isView) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    } else {
      restoreSystemUI();
    }
  }

  bool _turnedBack = false;

  @override
  void turnBackAChapter() {
    if (_turnedBack || !_readerController.hasPreviousChapter) return;
    _turnedBack = true;
    ReaderChapterNavigation.openInstantly(at: 1);
    unawaited(_goToChapter(false));
  }

  /// Goes to either next or previous chapter
  ///
  /// The [next] parameter determines the navigation direction:
  /// - `true` -> navigate to next chapter
  /// - `false` -> navigate to previous chapter
  ///
  /// If the reader is already at the first or last chapter (depending on
  /// the direction), the method returns without navigating.
  Future<void> _goToChapter(bool next) async {
    if (next && !_readerController.hasNextChapter) return;
    if (!next && !_readerController.hasPreviousChapter) return;
    final chapter = next
        ? _readerController.getNextChapter()
        : _readerController.getPrevChapter();
    if (next &&
        !await confirmSkippingMissingChapters(
          context,
          _readerController,
          chapter,
        )) {
      return;
    }
    if (!mounted) return;
    ReaderChapterNavigation.markNavigatingToChapter();
    try {
      pushReplacementMangaReaderView(context: context, chapter: chapter);
    } catch (_) {
      // If the replacement fails, dispose() never runs to reset this flag, so reset it here instead.
      ReaderChapterNavigation.reset();
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    // What the status bar lies over: the page's own colour, or the reader's
    // bars, which bring it back in full screen.
    final underStatusBar = ref.watch(fullScreenReaderStateProvider)
        ? null
        : getBackgroundColor(ref.watch(backgroundColorStateProvider));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          ThemeData.estimateBrightnessForColor(
                underStatusBar ?? context.shiori.color.ink1,
              ) ==
              Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      // Read right to left, a swipe from the screen's left edge turns the
      // page on, where Apple's goes back and closed the reader instead.
      child: PopScope(
        canPop: !(isApple && _isReverseHorizontal),
        child: _reader(context),
      ),
    );
  }

  Widget _reader(BuildContext context) {
    final backgroundColor = ref.watch(backgroundColorStateProvider);
    final fullScreenReader = ref.watch(fullScreenReaderStateProvider);
    final readerMode = ref.watch(_currentReaderMode);
    if (readerMode == null) return const SizedBox.shrink();
    ref.listen<bool>(volumeKeysPagingStateProvider, (_, on) {
      setVolumeKeys(on);
    });
    ref.listen<bool>(keepScreenOnReaderStateProvider, (_, on) {
      on
          ? KeepAwake.hold(KeepAwake.reading)
          : KeepAwake.release(KeepAwake.reading);
    });
    ref.listen<bool>(cropBordersStateProvider, (_, _) {
      _recutPages(sizesChanged: true);
    });
    for (final cuts in [
      splitWidePagesStateProvider,
      dualPageInvertStateProvider,
      splitTallImagesStateProvider,
    ]) {
      ref.listen<bool>(cuts, (_, _) => _recutPages());
    }
    ref.listen<bool>(
      fullScreenReaderStateProvider,
      (_, on) => _applyFullScreen(on),
    );
    ref.listen<int>(readerOrientationStateProvider, (_, value) {
      applyReaderOrientation(value);
    });
    ref.listen<int>(readerScreenBrightnessStateProvider, (_, value) {
      applyReaderScreenBrightness(value);
    });

    final thresholdIdx = ref.watch(readerHideThresholdStateProvider);
    final double scrollHideThreshold = switch (thresholdIdx) {
      0 => 5.0,
      1 => 13.0,
      2 => 31.0,
      _ => 47.0,
    };

    ref.watch(doublePageAutoStateProvider);
    _lastOrientation = MediaQuery.orientationOf(context);
    final currentEffectivePageMode = effectivePageMode;
    final pageModeChanged =
        _lastEffectivePageMode != null &&
        _lastEffectivePageMode != currentEffectivePageMode;
    _lastEffectivePageMode = currentEffectivePageMode;
    if (pageModeChanged) _stayOn(recutPages(_readIndex) ?? _readIndex);

    ref.listen<bool>(doublePageSingleFirstPageStateProvider, (_, _) {
      if (isDoublePageActive) setState(() => _stayOn(_readIndex));
    });

    // Named as in the series' own list.
    final chapterTitle = chapterDisplayName(
      chapter,
      _readerController.getManga(),
      context.l10n,
      byNumber: ref.watch(
        chapterNumberDisplayProvider.select(
          (ids) => ids.contains(_readerController.getManga().id),
        ),
      ),
    );

    return ReaderKeyboardHandler(
      onPreviousPage: () => turnPage(forward: false),
      onNextPage: () => turnPage(forward: true),
      onEscape: () => _goBack(context),
      onFullScreen: _toggleFullScreen,
      onNextChapter: () => _goToChapter(true),
      onPreviousChapter: () => _goToChapter(false),
      onToggleUI: _isViewFunction,
      onZoomIn: () => zoomBy(1.5),
      onZoomOut: () => zoomBy(1 / 1.5),
      onZoomReset: zoomReset,
      onShowShortcuts: () => showReaderShortcuts(
        context,
        isReverseHorizontal: _isReverseHorizontal,
        bindings: ref.read(keyBindingsStateProvider),
      ),
      bindings: ref.watch(keyBindingsStateProvider),
    ).wrapWithKeyboardListener(
      isReverseHorizontal: _isReverseHorizontal,
      focusNode: _keyboardFocusNode,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            if (notification.dragDetails != null) {
              isUserDragging = true;
            }
          } else if (notification is ScrollEndNotification) {
            isUserDragging = false;
            fitPagesLeft();
          }
          if (notification is ScrollUpdateNotification && !_jumping) {
            final delta = notification.scrollDelta ?? 0.0;
            if (delta.abs() > scrollHideThreshold && _isView) {
              _isViewFunction();
            }
          }
          return true;
        },
        child: Material(
          // The bands beside a notch are part of the page.
          color: getBackgroundColor(backgroundColor),
          child: SafeArea(
            top: !fullScreenReader,
            left: false,
            right: false,
            bottom: false,
            child: Stack(
              children: [
                SafeArea(
                  top: false,
                  bottom: false,
                  child: Listener(
                    // A wheel turns the page in the paged modes, on desktop;
                    // the continuous ones scroll with it already.
                    onPointerSignal: readerMode.isContinuous
                        ? (_) => onUserNavigated()
                        : isDesktop
                        ? onPointerSignal
                        : null,
                    child: PullPastStart(
                      // Scrolling a strip back to its start is done in long
                      // strokes, the last one often too many.
                      distance: readerMode.isVerticalContinuous ? 200 : 72,
                      onPulled: turnBackAChapter,
                      child: ReloadChapter(
                        reload: _isLocal ? null : _refreshChapter,
                        child: ReaderPageContent(
                          pages: pages,
                          chapter: widget.chapter,
                          readerMode: readerMode,
                          pageMode: currentEffectivePageMode,
                          backgroundColor: backgroundColor,
                          pagePreloadAmount: pagePreloadAmount,
                          initialScrollIndex: _currentIndex,
                          currentPageViewIndex: _currentPageViewIndex,
                          isReverseHorizontal: _isReverseHorizontal,
                          isCurrentPageZoomed: isCurrentPageZoomed,
                          listController: _listController,
                          continuousScrollController:
                              _continuousScrollController,
                          extendedController: _extendedController,
                          scrollDirection: _scrollDirection,
                          pageControllerFor: (index) =>
                              pageControllers.putIfAbsent(
                                index,
                                () => ssiv.SubsamplingScaleImageViewController()
                                  ..addListener(
                                    () => updateZoomStateForIndex(index),
                                  ),
                              ),
                          onPageSize: cutPageOfSize,
                          onPageImageLoaded: _onContinuousPageImageLoaded,
                          onWidePageLoaded: _onWidePageLoaded,
                          onUserScroll: onUserNavigated,
                          onDoublePageZoomChanged: (index, zoomed) {
                            if (index == _currentIndex) updateZoomState();
                          },
                          onDoublePageControllerChanged:
                              (index, controller, attached) {
                                if (attached) {
                                  doublePageControllers[index] = controller;
                                } else if (identical(
                                  doublePageControllers[index],
                                  controller,
                                )) {
                                  // A spread rebuilt under a new key registers its
                                  // controller before the old one is disposed;
                                  // only drop the entry if it is still the
                                  // disposed one's.
                                  doublePageControllers.remove(index);
                                }
                              },
                          onPageChanged: _onPageChanged,
                        ),
                      ),
                    ),
                  ),
                ),
                // To the screen's very edges, where thumbs rest.
                ReaderOverlays(
                  isReverseHorizontal: _isReverseHorizontal,
                  onToggleUI: _isViewFunction,
                  onPreviousPage: () => turnPage(forward: false),
                  onNextPage: () => turnPage(forward: true),
                  isFlashing: isFlashing,
                  flashOverlayColor: flashOverlayColor,
                  showNavigationOverlay: showNavigationOverlay,
                  onCloseNavigationOverlay: () {
                    setState(() {
                      showNavigationOverlay = false;
                    });
                  },
                ),
                // On desktop, a pointer reaching the top or bottom edge
                // brings the bars back. Translucent: the page still takes
                // the clicks under them.
                if (isDesktop && !_isView) ...[
                  for (final top in [true, false])
                    Positioned(
                      left: 0,
                      right: 0,
                      top: top ? 0 : null,
                      bottom: top ? null : 0,
                      height: 40,
                      child: MouseRegion(
                        hitTestBehavior: HitTestBehavior.translucent,
                        onEnter: (_) {
                          if (!_isView) _isViewFunction();
                        },
                      ),
                    ),
                ],
                ReaderAppBar(
                  chapter: chapter,
                  mangaName: _readerController.getMangaName(),
                  chapterTitle: chapterTitle,
                  isVisible: _isView,
                  isBookmarked: _isBookmarked,
                  backgroundColor: _backgroundColor,
                  // In the bottom panel, within reach.
                  showChapterList: false,
                  onBackPressed: () => Navigator.pop(context),
                  onBookmarkPressed: () {
                    final bookmarked = _readerController.toggleBookmark();
                    setState(() => _isBookmarked = bookmarked);
                  },
                  onWebViewPressed: _isLocal
                      ? null
                      : () {
                          final data = buildWebViewData(chapter);
                          if (data != null) {
                            context.push("/mangawebview", extra: data);
                          }
                        },
                  onRefreshPressed: _isLocal ? null : _refreshChapter,
                ),
                SafeArea(
                  top: false,
                  bottom: false,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ReaderBottomBar(
                        chapter: chapter,
                        isVisible: _isView,
                        hasPreviousChapter:
                            _readerController.hasPreviousChapter,
                        hasNextChapter: _readerController.hasNextChapter,
                        onPreviousChapter: () => _goToChapter(false),
                        onNextChapter: () => _goToChapter(true),
                        onSliderChanged: (value, ref) {
                          _sliderPreviewIndex.value = value;
                          _currentPageDisplayIndex.value = value;
                          ref
                              .read(currentIndexProvider(chapter).notifier)
                              .setCurrentIndex(value);
                        },
                        onSliderChangeEnd: (value) {
                          _sliderPreviewIndex.value = null;
                          final actual = actualIndexOfChapterPage(value);
                          if (actual == -1) return;
                          onUserNavigated();
                          final index = actualToPageViewIndex(actual);
                          _show(index);
                          _jumpTo(index);
                        },
                        onChaptersPressed: () async {
                          await showChapterListPanel(
                            context,
                            title: context.l10n.chapters,
                            chapter: chapter,
                          );
                          // The list bookmarks chapters too, this one among them.
                          if (!mounted) return;
                          setState(
                            () => _isBookmarked = _readerController
                                .getChapterBookmarked(),
                          );
                        },
                        onReaderModeChanged: (mode) =>
                            _setReaderMode(mode, fromUser: true),
                        onSetDefaultMode: _setDefaultReaderMode,
                        onPageModeToggle: () {
                          final picked = effectivePageMode == PageMode.onePage
                              ? PageMode.doublePage
                              : PageMode.onePage;
                          setState(() {
                            // With Double page auto on, the pick holds while reading;
                            // with it off, it becomes the page mode from now on.
                            if (ref.read(doublePageAutoStateProvider)) {
                              ReaderDoublePageMixin.pickedWhileAuto = picked;
                            } else {
                              _readerController.setPageMode(picked);
                              _pageMode = picked;
                            }
                          });
                        },
                        onSettingsPressed: () => ReaderSettingsModal.show(
                          context: context,
                          currentReaderModeProvider: _currentReaderMode,
                          autoScroll: _autoScroll,
                          autoScrollPage: _autoScrollPage,
                          pageOffset: _pageOffset,
                          onAutoPageScroll: _autoPagescroll,
                          seriesName: _readerController.getManga().name ?? '',
                          onReaderModeChanged: (mode) =>
                              _setReaderMode(mode, fromUser: true),
                          onSetDefaultMode: _setDefaultReaderMode,
                          onAutoScrollSave: (enabled, offset) {
                            _readerController.setAutoScroll(enabled, offset);
                          },
                        ),
                        currentReaderModeProvider: _currentReaderMode,
                        currentPageListenable: _currentPageDisplayIndex,
                        currentPageMode: currentEffectivePageMode,
                        isReverseHorizontal: _isReverseHorizontal,
                        totalPages: _readerController.getCachedPageLength(
                          _chapterUrlModel.pageUrls,
                        ),
                        currentIndexLabel: currentIndexLabel,
                        backgroundColor: _backgroundColor,
                        autoScrollEnabled: _autoScrollPage,
                        onAutoScrollPressed: _showAutoScrollSheet,
                      ),
                      // The page under the slider while it is dragged.
                      ReaderSliderPreviewOverlay(
                        sliderPreviewIndex: _sliderPreviewIndex,
                        isUiVisible: _isView,
                        pages: pages,
                        totalPages: _readerController.getCachedPageLength(
                          _chapterUrlModel.pageUrls,
                        ),
                        isReverseHorizontal: _isReverseHorizontal,
                        actualIndexOfChapterPage: actualIndexOfChapterPage,
                        currentIndexLabel: currentIndexLabel,
                      ),
                      RepaintBoundary(
                        child: PageIndicator(
                          isUiVisible: _isView,
                          currentPageListenable: _currentPageDisplayIndex,
                          totalPages: _readerController.getCachedPageLength(
                            _chapterUrlModel.pageUrls,
                          ),
                          formatCurrentIndex: currentIndexLabel,
                        ),
                      ),
                      // As a chapter opens, which way it reads: the reading mode's
                      // name for a moment, the series keeping a mode of its own.
                      // Turned back to, the chapter's own name.
                      Positioned(
                        top:
                            ShioriSpace.s16 +
                            (fullScreenReader
                                ? MediaQuery.paddingOf(context).top
                                : 0),
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: Center(
                            child: AnimatedOpacity(
                              opacity: _showModeHint && !_isView ? 1 : 0,
                              duration: ShioriMotion.of(
                                context,
                                ShioriMotion.standard,
                              ),
                              child: ShioriOverlayLabel(
                                widget.atEnd
                                    ? chapterTitle
                                    : getReaderModeName(readerMode, context),
                              ),
                            ),
                          ),
                        ),
                      ),
                      ReaderAutoScrollButton(
                        isContinuousMode: readerMode.isVerticalContinuous,
                        isUiVisible: _isView,
                        autoScrollPage: _autoScrollPage,
                        autoScroll: _autoScroll,
                        onToggle: () {
                          _autoScroll.value = !_autoScroll.value;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Handles scroll-based page changes in continuous mode (vertical or horizontal).
  void _readProgressListener() {
    if (!mounted || _moving || !_listController.isAttached) return;
    final range = _listController.visibleRange;
    if (range == null) return;
    final (first, last) = range;
    if (_initialContinuousJumpPending) {
      if (!isUserDragging) {
        if (_initialContinuousTargetIndex case final target?) _show(target);
        return;
      }
      onUserNavigated();
    }
    final math = indexMath;
    if (last >= math.pageViewPageCount) return;
    final bool pageChanged = _currentIndex != first;
    _show(first);
    if (pageChanged) triggerFlash();
    _updateChapterIfNeeded();

    // ── Next-chapter preloading: trigger when near the end ──
    // On a new page only: this runs on every frame of a scroll, and even a
    // preload already done works out the next chapter from the whole
    // chapter list, which made webtoon scrolling stutter near the end.
    final distToEnd = math.pageViewPageCount - 1 - last;
    if (pageChanged &&
        distToEnd <= pagePreloadAmount &&
        !isLastPageTransition) {
      triggerNextChapterPreload();
    }
    final lastShown = math.lastActualIndexOnSpread(
      math.pageViewToActualIndex(last),
    );
    transitionShown(pages[lastShown].isTransitionPage);

    _noteEndLeft(lastShown);
    _updateDisplayIndex();
    if (chapterEndShown(
      pages,
      _readIndex,
      lastShown,
      atEnd: _continuousScrollController.position.extentAfter < 1,
    )) {
      _readerController.setPageIndex(
        _readerController.getCachedPageLength(_chapterUrlModel.pageUrls) - 1,
        false,
        _chapterUrlModel.pageUrls,
      );
    }
    if (pageChanged) {
      scheduleEvictionsAndPrefetch();
    }
  }

  /// From here on the chapter keeps its place again, if it was opened at its
  /// end: [last], the last page on show, has more of it after.
  void _noteEndLeft(int last) {
    if (!_readerController.onlyEndShown || last + 1 >= pages.length) return;
    final after = pages[last + 1];
    if (!after.isTransitionPage && after.chapter?.id == chapter.id) {
      _readerController.onlyEndShown = false;
    }
  }

  /// Takes the strip back to the page the chapter opened on as images load,
  /// until the reader scrolls.
  void _onContinuousPageImageLoaded() {
    if (!_initialContinuousJumpPending || !_cachedReaderMode.isContinuous) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_initialContinuousJumpPending) return;
      if (_initialContinuousTargetIndex case final target?) _jumpTo(target);
    });
  }

  /// A page found to be wide stands alone in double page, and those after it
  /// pair anew. Not under the turn that brought it in.
  void _onWidePageLoaded() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        if (actualToPageViewIndex(_readIndex) != _currentIndex) {
          _stayOn(_readIndex);
        }
      });
    });
  }

  void _initCurrentIndex() async {
    final readerMode = _cachedReaderMode;
    _currentPageDisplayIndex.value = _savedPageIndex;

    // Kick off ordered prefetch before the first frame so lower-indexed pages
    // win the HTTP race against the simultaneous widget-driven loads.
    prefetchPagesInOrder(); // intentionally not awaited

    // proactively start loading adjacent chapters in background
    proactivePreload();

    _readerController.setHistoryUpdate();
    // Use post-frame callback instead of Future.delayed(1ms) timing hack
    await Future(() {});
    if (!mounted) return;
    if (ref.read(fullScreenReaderStateProvider) &&
        (!isDesktop || mayEnterFullScreenOnItsOwn)) {
      _applyFullScreen(true);
    }
    _setReaderMode(readerMode);

    if (!readerMode.isVerticalContinuous) {
      _autoScroll.value = false;
    }
    _autoPagescroll();
    // A chapter of one page, or of one spread, opens at its end: no page is
    // turned that would mark it read.
    if (!readerMode.isContinuous && _readIndex < pages.length) {
      _readerController.setPageIndex(
        _lastPageShown ?? 0,
        false,
        _chapterUrlModel.pageUrls,
      );
    }
  }

  /// The number in its chapter of the last page on show: of both pages of a
  /// spread, the second.
  int? get _lastPageShown =>
      pages[indexMath.lastActualIndexOnSpread(_readIndex)].index;

  /// Handles page changes in PageView mode (discrete pages).
  void _onPageChanged(int index) {
    final bool pageChanged = _currentIndex != index;
    _show(index);
    _updateChapterIfNeeded();
    _noteEndLeft(indexMath.lastActualIndexOnSpread(_readIndex));
    updateZoomState();

    if (pageChanged) triggerFlash();
    _updateDisplayIndex();

    // ── Next-chapter preloading: trigger when near the end ──
    final distToEnd = pages.length - 1 - _readIndex;
    if (distToEnd <= pagePreloadAmount && !isLastPageTransition) {
      triggerNextChapterPreload();
    }
    transitionShown(pages[_readIndex].isTransitionPage);

    handleEvictionsAndPrefetch();
  }

  /// Updates the active chapter when the user scrolls or swipes into a page
  /// belonging to a different chapter.
  void _updateChapterIfNeeded() {
    final newChapter = pages[_readIndex].chapter!;
    if (_readerController.chapter.id == newChapter.id) return;

    if (!mounted) return;

    final previousController = _readerController;
    previousController.setPageIndex(
      _currentPageDisplayIndex.value,
      true,
      _chapterUrlModel.pageUrls,
    );

    setState(() {
      _readerController = ref.read(
        readerControllerProvider(chapter: newChapter).notifier,
      );
      chapter = newChapter;

      final chapterUrlModel = pages[_readIndex].chapterUrlModel;
      if (chapterUrlModel != null) {
        _chapterUrlModel = chapterUrlModel;
      }

      _isBookmarked = _readerController.getChapterBookmarked();
    });
    _writeHistory();
    downloadAhead(ref, newChapter);

    // dispose() only closes the last controller, so this releases every chapter crossed during continuous scrolling.
    previousController.keepAliveLink?.close();
  }

  bool get _isLocal => chapter.manga.value!.isLocalArchive ?? false;

  /// Asks the source for this chapter's pages again, and opens it anew where
  /// it was.
  Future<void> _refreshChapter() async {
    _saveCurrentPage();
    // First, as the reader built anew reads the list.
    await ChapterCache().expire(chapter);
    if (!mounted) return;
    ref.invalidate(getChapterPagesProvider(chapter: chapter));
    if (chapter.id != null) ref.invalidate(mangaReaderProvider(chapter.id!));
    ReaderChapterNavigation.markNavigatingToChapter();
    if (_readerController.onlyEndShown) {
      ReaderChapterNavigation.openInstantly(at: 1);
    }
    try {
      pushReplacementMangaReaderView(chapter: chapter, context: context);
    } catch (_) {
      ReaderChapterNavigation.reset();
      rethrow;
    }
  }

  /// Updates the user-facing page index (e.g., "Page 5 of 32") and syncs
  /// progress to the reader controller + Riverpod state.
  void _updateDisplayIndex() {
    final idx = pages[_readIndex].index;
    if (idx == null) return;
    if (_currentPageDisplayIndex.value != idx ||
        _displayedChapterId != chapter.id) {
      _displayedChapterId = chapter.id;
      _currentPageDisplayIndex.value = idx;
      // A spread shows its second page too: the chapter is read once that
      // one is on screen.
      _readerController.setPageIndex(
        _lastPageShown ?? idx,
        false,
        _chapterUrlModel.pageUrls,
      );
      _scheduleProgressSave();
      ref.read(currentIndexProvider(chapter).notifier).setCurrentIndex(idx);
    }
  }

  late final _pageOffset = ValueNotifier(
    _readerController.autoScrollValues().$2,
  );

  void _showAutoScrollSheet() {
    showReaderAutoScrollSheet(
      context,
      autoScrollPage: _autoScrollPage,
      autoScroll: _autoScroll,
      pageOffset: _pageOffset,
      onSave: (enabled, offset) =>
          _readerController.setAutoScroll(enabled, offset),
      onAutoPageScroll: _autoPagescroll,
    );
  }

  void _autoPagescroll() {
    onAutoScrollChanged();
  }

  /// Makes [mode] the one titles open in. This one follows it again, rather
  /// than keeping a mode of its own that says the same for now.
  void _setDefaultReaderMode(ReaderMode mode) {
    ref.read(defaultReadingModeStateProvider.notifier).set(mode);
    _readerController.setReaderMode(mode);
  }

  void _setReaderMode(ReaderMode value, {bool fromUser = false}) {
    // A new reading mode moves the tap zones; show where they went, for a
    // moment, whether or not the map is set to show on start.
    final showOverlay =
        fromUser || ref.read(showNavigationOverlayOnStartStateProvider);
    if (!value.isVerticalContinuous) {
      _autoScroll.value = false;
    } else if (_autoScrollPage.value) {
      _autoPagescroll();
      _autoScroll.value = true;
    }

    _readerController.setReaderMode(value, save: fromUser);

    ref.read(_currentReaderMode.notifier).state = value;
    setState(() {
      // Cache the reader mode for safe access in dispose
      _cachedReaderMode = value;
      _isReverseHorizontal = value.isRTL;

      if (value == ReaderMode.vertical) {
        _scrollDirection = Axis.vertical;
      } else if (value.isHorizontalPaged) {
        _scrollDirection = Axis.horizontal;
      }

      if (showOverlay) {
        showNavigationOverlay = true;
      }
      _stayOn(recutPages(_readIndex) ?? _readIndex);
    });
    if (fromUser) {
      _hideNavigationOverlayTimer?.cancel();
      _hideNavigationOverlayTimer = Timer(const Duration(seconds: 3), () {
        if (mounted && showNavigationOverlay) {
          setState(() => showNavigationOverlay = false);
        }
      });
    }
  }

  void _goBack(BuildContext context) {
    restoreSystemUI();
    Navigator.pop(context);
  }

  void _isViewFunction() {
    if (context.mounted) {
      setState(() {
        _isView = !_isView;
      });
    }
    if (!isDesktop && ref.read(fullScreenReaderStateProvider)) {
      _applyFullScreen(true);
    }
  }
}
