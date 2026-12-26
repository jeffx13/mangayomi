import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/downloads/download_ahead.dart';
import 'package:mangayomi/modules/manga_reader/managers/chapter_switch.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_arrivals.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_counter.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_feed.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_turner.dart';
import 'package:mangayomi/modules/manga_reader/managers/panel_reading.dart';
import 'package:mangayomi/modules/manga_reader/managers/place_keeper.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_chrome.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_layout.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_menus.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_views.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_zoom.dart';
import 'package:mangayomi/modules/manga_reader/managers/screen_hold.dart';
import 'package:mangayomi/modules/manga_reader/words/page_marks.dart';
import 'package:mangayomi/modules/manga_reader/words/page_words.dart';
import 'package:mangayomi/modules/manga_reader/words/words_layer.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/modules/manga_reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/subsampling_scale_image_view.dart'
    as ssiv;
import 'package:mangayomi/modules/manga_reader/widgets/manga_reader_bars.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_ground_box.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_over_page.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_overlays.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_pages.dart';
import 'package:mangayomi/modules/reader_common/key_bindings.dart';
import 'package:mangayomi/modules/reader_common/mixins/reader_auto_scroll.dart';
import 'package:mangayomi/modules/reader_common/mixins/reader_gestures.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart'
    show getBackgroundColor;
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/reader/decoded_image_budget.dart';
import 'package:mangayomi/utils/connectivity.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';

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
    with TickerProviderStateMixin, WidgetsBindingObserver, ReaderAutoScroll {
  late final ReaderPosition at = ReaderPosition(
    ref: ref,
    context: context,
    chapter: widget.chapter,
    urlModel: widget.chapterUrlModel,
    atEnd: widget.atEnd,
    visit: pageOfPlace(takePendingPlace(widget.chapter.id)),
  );
  late final ReaderViews views = ReaderViews(
    at,
    openSpot: widget.atEnd || at.visit != null
        ? null
        : widget.chapter.spotToResume(),
  );
  late final PlaceKeeper place = PlaceKeeper(at);
  late final ReaderChrome chrome = ReaderChrome(ref)
    ..addListener(() => setState(() {}));
  late final PageFeed feed = PageFeed(
    at,
    rebuild: setState,
    onCut: (index, parts) => layout.pageCut(index, parts),
    onLongStrip: () => layout.followLongStrip(),
  );
  late final ReaderLayout layout = ReaderLayout(
    at,
    views,
    feed,
    chrome,
    place,
    rebuild: setState,
    onAutoScroll: onAutoScrollChanged,
  );
  late final ReaderZoom zoom = ReaderZoom(
    at,
    vsync: this,
    onChanged: () => setState(() {}),
  );
  late final PageTurner turner = PageTurner(
    at,
    views,
    zoom,
    turnBack: () => chapters.turnBack(),
  )..panels = panels;
  late final PanelReading panels = PanelReading(
    at,
    views: views,
    zoom: zoom,
    words: words,
    vsync: this,
  );
  late final PageCounter counter = PageCounter(at, views, place);
  late final ReaderChapterSwitch chapters = ReaderChapterSwitch(at, place);
  late final ReaderScreenHold screen = ReaderScreenHold(
    ref,
    onVolumeKey: turner.turn,
    barsShown: () => chrome.barsShown,
  );
  late final PageArrivals arrivals = PageArrivals(
    at,
    views: views,
    zoom: zoom,
    feed: feed,
    chrome: chrome,
    counter: counter,
    chapters: chapters,
    place: place,
    rebuild: setState,
    isDragging: () => isUserDragging,
  );
  late final ReaderMenus menus = ReaderMenus(
    at,
    chrome: chrome,
    screen: screen,
    feed: feed,
    counter: counter,
    chapters: chapters,
    layout: layout,
    words: words,
    rebuild: setState,
  );
  late final PageWords words = PageWords(
    at,
    menu: (page) => menus.pageMenu(page),
    onCard: _onCard,
  );

  /// Whether auto-scroll ran when the word card opened.
  bool _scrolledBeforeCard = false;

  void _onCard(bool open) {
    // The reader is rebuilt: the card holds back the way out.
    setState(() {});
    if (open) {
      _scrolledBeforeCard = layout.autoScroll.value;
      layout.autoScroll.value = false;
      chrome.clear();
      screen.barsChanged();
    } else {
      layout.autoScroll.value = _scrolledBeforeCard;
      _keyboardFocusNode.requestFocus();
    }
  }

  @override
  ValueNotifier<bool> get autoScrollEnabled => layout.autoScroll;
  @override
  ValueNotifier<double> get autoScrollSpeed => layout.scrollSpeed;
  @override
  ScrollController get autoScrollController => views.strip;
  @override
  bool get canAutoScroll => at.mode.value.isVerticalContinuous;
  @override
  bool get autoScrollWaits => words.reading;

  @override
  void onAutoScrollChanged() {
    if (layout.autoScroll.value) views.navigated();
    super.onAutoScrollChanged();
  }

  final _keyboardFocusNode = FocusNode();
  int? _discordReaderSession;
  late final StreamSubscription<void> _connection;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      chrome.hint(chapter: false);
      screen.take();
      downloadAhead(ref, at.chapter);
    });

    final saved = at.openedAt;
    if ((saved > 0 || widget.atEnd || (views.openSpot ?? 0) > 0) &&
        at.mode.value.isContinuous) {
      views.holdOpening();
    }

    views.strip.addListener(arrivals.scrolled);
    views.list.addListener(arrivals.scrolled);
    _open();
    chapters.watch(arrivals.chaptersChanged);
    _discordReaderSession = discordRpc?.beginReaderSession();
    discordRpc?.showChapterDetails(ref, at.chapter);
    WidgetsBinding.instance.addObserver(this);
    // Pages that failed for want of a network, the one on screen among them.
    _connection = connectionBack.listen(
      (_) => feed.recovery.wake(at.readIndex),
      onError: (Object _) {},
    );
    layout.autoScroll.addListener(onAutoScrollChanged);
    at.shownIndex.addListener(_askUnderBars);
    at.shownIndex.addListener(words.close);
    at.shownIndex.addListener(panels.turned);
    at.mode.addListener(panels.drop);
    at.shownIndex.addListener(
      () => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) words.look();
      }),
    );
    if (at.visit != null) counter.offerWayBack();
    if (layout.autoScroll.value && canAutoScroll) {
      startAutoScroll();
    }
    screen.keepAwake();
  }

  Future<void> _open() async {
    // Before the first frame, so the pages in reading order win the HTTP race
    // against the loads their own widgets start.
    unawaited(feed.prefetch());
    feed.preloadAtOpen();

    place.writeHistory();
    await Future(() {});
    if (!mounted) return;
    if (ref.read(fullScreenReaderStateProvider) &&
        (!isDesktop || mayEnterFullScreenOnItsOwn)) {
      screen.applyFullScreen(true);
    }
    // As it is by now: the pages may have told a long strip meanwhile.
    final mode = at.mode.value;
    layout.setMode(mode);
    // A saved spot is taken first: auto-scroll calls the opening jump off.
    if ((views.openSpot ?? 0) > 0) await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    onAutoScrollChanged();
    // A chapter of one page, or of one spread, opens at its end: no page is
    // turned that would mark it read.
    if (!mode.isContinuous && at.page != null) {
      at.controller.setPageIndex(
        at.lastPageShown ?? 0,
        false,
        at.urlModel.pageUrls,
      );
    }
  }

  // The next chapter's reader is built before this one is disposed.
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
    unawaited(_connection.cancel());
    chapters.dispose();
    panels.dispose();
    words.dispose();
    if (!switching) PageWords.translating = false;
    // Before anything else writes: see [LeftPlace].
    place.close();

    feed.dispose();
    screen.dispose();
    chrome.dispose();
    zoom.dispose();
    disposeAutoScroll();
    layout.autoScroll.removeListener(onAutoScrollChanged);
    layout.dispose();
    counter.dispose();
    _keyboardFocusNode.dispose();
    views.strip.removeListener(arrivals.scrolled);
    views.list.removeListener(arrivals.scrolled);
    views.dispose();
    at.dispose();
    final discordReaderSession = _discordReaderSession;
    if (discordReaderSession != null) {
      unawaited(discordRpc?.endReaderSession(discordReaderSession));
    }
    if (!switching) ReaderController.forgetFinished();
    // After the last save, which may be what marks this chapter read.
    unawaited(PendingDownloadDeletions.flush());
    // Only its own decoded pages: the budget is shared with a reader replacing it.
    unawaited(at.loaded.dispose());
    at.controller.keepAliveLink?.close();
    super.dispose();
  }

  @override
  void didHaveMemoryPressure() {
    _dropPages();
    super.didHaveMemoryPressure();
  }

  /// Gives up every decoded page but those in sight; their files stay.
  void _dropPages() {
    DecodedImageBudget.instance.clear();
    ssiv.ffiImageDecoder.clearCache();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    screen.lifecycleChanged(state);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      place.pause();
      // A phone short of memory ends the largest app that is away first.
      _dropPages();
      place.save();
    } else if (state == AppLifecycleState.resumed) {
      place.resume();
      // What failed while the app was away may well come now.
      feed.recovery.wake(at.readIndex);
      unawaited(feed.prefetch());
    }
  }

  void _askUnderBars() {
    final page = at.page;
    if (!chrome.barsShown || page == null) return;
    unawaited(
      askForGround(page, cropBorders: ref.read(cropBordersStateProvider)),
    );
  }

  void _toggleBars() {
    // Locked, what would bring the bars brings the padlock.
    if (readerLock.locked.value) return readerLock.showPadlock();
    chrome.toggleBars();
    // What a remote had picked on the bars goes with them.
    if (isTv && !chrome.barsShown) _keyboardFocusNode.requestFocus();
    _askUnderBars();
    screen.barsChanged();
  }

  @override
  Widget build(BuildContext context) {
    // What the status bar lies over: the page's own colour, or the reader's
    // bars, which bring it back in full screen.
    final fullScreen = ref.watch(fullScreenReaderStateProvider);
    final underStatusBar = getBackgroundColor(
      ref.watch(backgroundColorStateProvider),
    );
    final wide = MediaQuery.orientationOf(context) == Orientation.landscape;
    return PageGroundListener(
      turned: at.shownIndex,
      // In full screen a strip's page runs on under the status bar.
      ground: () => fullScreen && at.mode.value.isContinuous
          ? at.pageUnderBars()
          : at.ground(),
      builder: (context, ground, child) {
        final top = ground != null
            ? Color(wide ? ground.color : ground.top)
            : underStatusBar;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: ThemeData.estimateBrightnessForColor(top) == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: child!,
        );
      },
      // Read right to left, a swipe from the screen's left edge turns the
      // page on, where Apple's goes back and closed the reader instead.
      child: PopScope(
        canPop:
            !(isApple && at.mode.value.isRTL) &&
            !(isTv && chrome.barsShown) &&
            !readerLock.locked.value &&
            words.shown == null,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (words.shown != null) return words.close();
          // A remote's Back puts its bars away first.
          if (isTv && chrome.barsShown) return _toggleBars();
          readerLock.showPadlock();
        },
        child: PageWordsScope(
          words: words,
          child: PanelScope(
            panels: panels,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _reader(context),
                // Beside the reader's keys: what is typed in the card is its
                // own.
                PageWordsLayer(words: words),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _reader(BuildContext context) {
    final backgroundColor = ref.watch(backgroundColorStateProvider);
    final fullScreen = ref.watch(fullScreenReaderStateProvider);
    final mode = at.mode.value;
    screen.watchSettings();
    layout.watchSettings(ref);

    final scrollHideThreshold = switch (ref.watch(
      readerHideThresholdStateProvider,
    )) {
      0 => 5.0,
      1 => 13.0,
      2 => 31.0,
      _ => 47.0,
    };

    ref.watch(doublePageAutoStateProvider);
    final pageMode = layout.pageModeOn(MediaQuery.orientationOf(context));

    // Named as in the series' own list.
    final manga = at.controller.getManga();
    final chapterTitle = chapterDisplayName(
      at.chapter,
      manga,
      context.l10n,
      byNumber: ref.watch(
        chapterNumberDisplayProvider.select((ids) => ids.contains(manga.id)),
      ),
    );

    return ReaderKeyboardHandler(
      onPreviousPage: () => turner.turn(forward: false),
      onNextPage: () => turner.turn(forward: true),
      onEscape: () {
        if (words.shown != null) return words.close();
        if (isTv && chrome.barsShown) return _toggleBars();
        if (!readerLock.locked.value) {
          restoreSystemUI();
          return Navigator.pop(context);
        }
        readerLock.unlock();
        _toggleBars();
      },
      onFullScreen: screen.toggleFullScreen,
      onNextChapter: () => chapters.open(next: true),
      onPreviousChapter: () => chapters.open(next: false),
      onToggleUI: _toggleBars,
      barsShown: chrome.barsShown,
      onZoomIn: () => zoom.zoomBy(1.5),
      onZoomOut: () => zoom.zoomBy(1 / 1.5),
      onZoomReset: zoom.reset,
      onShowShortcuts: () => showReaderShortcuts(
        context,
        isReverseHorizontal: mode.isRTL,
        bindings: ref.read(keyBindingsStateProvider),
      ),
      bindings: ref.watch(keyBindingsStateProvider),
    ).wrapWithKeyboardListener(
      isReverseHorizontal: mode.isRTL,
      focusNode: _keyboardFocusNode,
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            if (notification.dragDetails != null) {
              isUserDragging = true;
            }
          } else if (notification is ScrollEndNotification) {
            isUserDragging = false;
            zoom.fitPagesLeft();
            // Each screen read of a tall page, too.
            if (mode.isContinuous) {
              feed.recovery.approach(at.readIndex, arrived: false);
            }
          }
          if (notification is ScrollUpdateNotification && !views.jumping) {
            final delta = notification.scrollDelta ?? 0.0;
            if (delta.abs() > scrollHideThreshold && chrome.barsShown) {
              _toggleBars();
            }
          }
          return true;
        },
        child: Material(
          // The bands beside a notch are part of the page.
          color: getBackgroundColor(backgroundColor),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageGroundListener(
                turned: at.shownIndex,
                ground: at.ground,
                builder: (context, ground, _) =>
                    PageGroundPaint(ground, ease: true),
              ),
              SafeArea(
                top: !fullScreen,
                left: false,
                right: false,
                bottom: false,
                child: Stack(
                  children: [
                    SafeArea(
                      top: false,
                      bottom: false,
                      child: stillUnderFingers(
                        child: ReaderPages(
                          at: at,
                          views: views,
                          zoom: zoom,
                          feed: feed,
                          layout: layout,
                          turner: turner,
                          chapters: chapters,
                          arrivals: arrivals,
                          openedChapter: widget.chapter,
                          pageMode: pageMode,
                          backgroundColor: backgroundColor,
                          words: words,
                          onHold: words.hold,
                        ),
                      ),
                    ),
                    // To the screen's very edges, where thumbs rest.
                    ReaderOverlays(
                      barsShown: chrome.barsShown,
                      isReverseHorizontal: mode.isRTL,
                      onToggleUI: _toggleBars,
                      onPreviousPage: () => turner.turn(forward: false),
                      onNextPage: () => turner.turn(forward: true),
                      strip: views.strip,
                      isFlashing: chrome.isFlashing,
                      flashOverlayColor: chrome.flashColor,
                      showNavigationOverlay: chrome.zonesShown,
                      onCloseNavigationOverlay: chrome.closeZones,
                    ),
                    // Translucent: the page under the edge still takes the clicks.
                    if (isDesktop && !chrome.barsShown) ...[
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
                              if (!chrome.barsShown) _toggleBars();
                            },
                          ),
                        ),
                    ],
                    // The Scroll button is lit while auto-scroll is on.
                    ListenableBuilder(
                      listenable: Listenable.merge([
                        layout.autoScrollPage,
                        words,
                      ]),
                      builder: (context, _) => MangaReaderBars(
                        at: at,
                        chrome: chrome,
                        counter: counter,
                        chapters: chapters,
                        layout: layout,
                        menus: menus,
                        chapterTitle: chapterTitle,
                        pageMode: pageMode,
                      ),
                    ),
                    ReaderOverPage(
                      at: at,
                      chrome: chrome,
                      counter: counter,
                      layout: layout,
                      betweenChapters: feed.transitionOnShow,
                      chapterTitle: chapterTitle,
                      fullScreen: fullScreen,
                      onUnlock: _toggleBars,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
