import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/modules/book_reader/book_actions.dart';
import 'package:mangayomi/modules/book_reader/book_bottom_bar.dart';
import 'package:mangayomi/modules/book_reader/book_curl.dart';
import 'package:mangayomi/modules/book_reader/book_go_to.dart';
import 'package:mangayomi/modules/book_reader/book_load_views.dart';
import 'package:mangayomi/modules/book_reader/book_messages.dart';
import 'package:mangayomi/modules/book_reader/book_over_bar.dart';
import 'package:mangayomi/modules/book_reader/book_over_page.dart';
import 'package:mangayomi/modules/book_reader/book_page_options.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_reading.dart';
import 'package:mangayomi/modules/book_reader/book_top_bar.dart';
import 'package:mangayomi/modules/book_reader/book_web_view.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/downloads/download_ahead.dart';
import 'package:mangayomi/modules/lookup/book_lookup_card.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/library_removal.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';

/// Linux has no WebView and keeps the old reader.
class BookReaderView extends ConsumerStatefulWidget {
  const BookReaderView({super.key, required this.chapterId});

  final int chapterId;

  @override
  ConsumerState<BookReaderView> createState() => BookReaderState();
}

class BookReaderState extends ConsumerState<BookReaderView>
    with WidgetsBindingObserver {
  ProviderSubscription<Object?>? _controllerHold;
  late final ProviderSubscription<ListeningMemory> _memoryWatch;
  late final StreamSubscription<TtsState> _voiceState;

  // Kept for dispose, where ref no longer answers.
  late final BookReaderOptionsNotifier _options;

  late final BookReading _reading;
  late final _messages = BookMessages(_reading);

  /// What the held slider says; a notifier, so a drag does not draw the reader.
  final _scrubbed = ValueNotifier<String?>(null);
  int? _discordSession;

  @override
  void initState() {
    super.initState();
    final controller = novelReaderControllerProvider(
      chapter: chapterRepository.getById(widget.chapterId),
    );
    // Listened to so its hold on the chapter lasts while the reader is open.
    _controllerHold = ref.listenManual(controller, (_, _) {});
    _reading = BookReading(
      OpenBook(
        ref.read(controller.notifier),
        ProviderScope.containerOf(context, listen: false),
      ),
      context,
      ref,
      changed: () {
        if (mounted) setState(() {});
      },
    );
    _options = ref.read(bookReaderOptionsProvider.notifier);
    final BookReading(:book, :keeper, :phone, :voice, :auto, :moves) = _reading;
    WidgetsBinding.instance.addObserver(this);
    keeper.resume(); // the time read counts from here
    phone.take();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      phone.arrive();
      downloadAhead(ref, book.opened);
    });
    _discordSession = discordRpc?.beginReaderSession();
    discordRpc?.showChapterDetails(ref, book.opened);
    voice.listen();
    _voiceState = NovelTtsService.instance.stateStream.listen((state) {
      // A reader up under another page may have taken them since.
      if (!phone.covered) phone.volumeKeys();
      if (state == TtsState.playing) auto.stop();
    });
    ref.listenManual(readAloudProvider, (_, now) {
      if (now == null) voice.stopped();
    });
    _memoryWatch = ref.listenManual(listeningMemoryProvider, (was, now) {
      if (was?.slept == now.slept) return;
      moves
        ..forgetTimerStart()
        ..offerTimerStart();
    });
    // Not once the page asks for it: its own loading takes a while.
    if (book.web) book.webTexts.of(book.opened).ignore();
    unawaited(_reading.load.prepare());
  }

  void _cancelDownload() {
    _reading.load.cancelDownload();
    context.pop();
  }

  Future<void> _openFolderSettings() async {
    await _reading.phone.coveredBy(
      context.push(
        '/downloads',
        extra: const SettingsTarget(tab: SettingsTab.localFolders),
      ),
    );
    if (mounted) _reading.retry();
  }

  Future<void> _removeFromLibrary() async {
    await removeTitles([_reading.book.manga]);
    if (mounted) context.pop();
  }

  void _openDetails() {
    final stack = GoRouter.of(context)
        .routerDelegate
        .currentConfiguration
        .matches;
    final under = stack.length > 1 ? stack[stack.length - 2] : null;
    if (under is ImperativeRouteMatch &&
        under.matches.uri.path == '/manga-reader/detail' &&
        under.matches.extra == _reading.book.manga.id) {
      context.pop();
      return;
    }
    _reading.keeper.save();
    _showTitle();
  }

  void _showTitle() => unawaited(
    _reading.phone.coveredBy(
      context.push('/manga-reader/detail', extra: _reading.book.manga.id),
    ),
  );

  @visibleForTesting
  void search(String query) => _reading.finds.search(query);

  @visibleForTesting
  void showHit(int i) => _reading.finds.showHit(i);

  @visibleForTesting
  Future<void> goToAnnotation(BookAnnotation a, int index) =>
      _reading.moves.lookAt(a, index);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduce Motion turns the app's curl off (drawsCurl), which the page is told.
    _reading.feed.send();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final BookReading(:book, :keeper, :phone, :auto, :load, :voice, :page) =
        _reading;
    phone.volumeKeys();
    auto.send();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      keeper.pause();
      phone.away();
      // iOS may kill the app in the background, without calling dispose.
      keeper
        ..addReadingTime()
        ..save();
      _options.persist();
    } else if (state == AppLifecycleState.resumed) {
      keeper.resume();
      phone.back();
      voice.showSpoken();
      if (keeper.voiceStopped != null && load.ready) {
        unawaited(page.call('showPlace', [keeper.opening()]));
      }
      if (load.waiting) load.awaitReady();
      if (book.web) unawaited(page.call('retry'));
    }
  }

  @override
  void didChangeMetrics() => _reading.feed.sendSoon();

  @override
  void didChangePlatformBrightness() {
    final shown = ref
        .read(bookReaderOptionsProvider)
        .forBook(_reading.book.lookKey);
    if (shown.theme != 'auto') return;
    setState(() {});
    _reading.feed.send();
  }

  @override
  void dispose() {
    _reading.keeper.pause();
    _controllerHold?.close();
    _memoryWatch.close(); // nothing is offered on the way out
    WidgetsBinding.instance.removeObserver(this);
    _reading.close();
    _options.persist(); // the reading pace learned
    // After the save above, which may be what marks this chapter read.
    unawaited(PendingDownloadDeletions.flush());
    unawaited(_voiceState.cancel());
    _scrubbed.dispose();
    _reading.dispose();
    // On a switch of books the new reader already owns the phone's settings.
    _reading.phone.giveBack(switching: ReaderChapterNavigation.consume());
    final session = _discordSession;
    if (session != null) unawaited(discordRpc?.endReaderSession(session));
    super.dispose();
  }

  String? _chapterName() {
    final label = (_reading.keeper.at?['toc'] as Map?)?['label'] as String?;
    if (label != null && label.isNotEmpty) return label;
    final row = _reading.book.web ? _reading.keeper.row : null;
    return row == null
        ? null
        : nameOfChapter(row, _reading.book.manga, context.l10n);
  }

  @override
  Widget build(BuildContext context) {
    final options = ref
        .watch(bookReaderOptionsProvider)
        .forBook(_reading.book.lookKey);
    ref.listen(bookReaderOptionsProvider, (_, _) => _reading.feed.send());
    ref.listen(learningProvider, (_, _) => _reading.feed.send());
    ref.watch(readAloudProvider); // for the voice's bar
    ref.watch(barButtonsProvider(BarOf.book));
    ref.watch(barNamesProvider); // for the height of the bar
    ref.watch(learningProvider); // for who a name is and the story so far
    final BookReading(
      :book,
      :page,
      :load,
      :keeper,
      :chrome,
      :phone,
      :auto,
      :lookups,
      :finds,
      :moves,
    ) = _reading;
    phone.follow();
    final colors = options.colors;
    final pad = MediaQuery.viewPaddingOf(context);
    final server = load.server;
    final failure = load.failure;
    final at = keeper.at;
    final ready = load.ready;
    final locked = chrome.locked;
    // While one searches or listens only that bar stands at the foot.
    final running = finds.hitShown != null || _reading.voice.spoken != null;
    if (!running) chrome.others = false;
    // Also asked for when a sheet or a screen covers the reader.
    ModalRoute.isCurrentOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => auto.send());
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _reading.feed.measure(),
    );
    final actions = bookBarActions(context, _reading, onDetails: _openDetails);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: colors.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      // Back closes the lookup card, a footnote and the search bar first.
      child: PopScope(
        canPop:
            !locked &&
            lookups.current == null &&
            !chrome.footnote &&
            finds.hitShown == null,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          if (chrome.locked) {
            return readerLock.showPadlock();
          }
          if (lookups.current != null) {
            return lookups.close();
          }
          if (chrome.footnote) {
            chrome.footnoteOpen(open: false);
            unawaited(page.call('hideMenu'));
            return;
          }
          finds.clearSearch();
        },
        child: Scaffold(
          backgroundColor: colors.bg,
          // Or the card's keyboard would have the page laid out anew.
          resizeToAvoidBottomInset: false,
          // The bars' blurs are one pass over the page.
          body: BackdropGroup(
            child: Stack(
              children: [
                if (server != null && failure == null)
                  Positioned.fill(
                    child: BookWebView(
                      server: server,
                      web: book.web,
                      page: page,
                      load: load,
                      onMessage: _messages.handle,
                    ),
                  ),
                // Touches go through to the page, which reports its drags.
                if (server != null &&
                    failure == null &&
                    drawsCurl(context, options, book))
                  Positioned.fill(
                    child: IgnorePointer(
                      child: BookCurl(
                        key: _reading.curl,
                        paper: colors.bg,
                        capture: () => page.capture(context),
                        look: page.peek,
                        turn: page.turnNow,
                        settle: _reading.settleTurn,
                        end: _reading.ending.show,
                      ),
                    ),
                  ),
                if (!ready && failure == null)
                  // Locked, a tap while the book opens still finds the padlock.
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: readerLock.showPadlock,
                    child: BookLoadingView(
                      colors: colors,
                      download: load.downloading,
                      fetched: load.fetched,
                      onCancel: _cancelDownload,
                    ),
                  ),
                if (failure != null)
                  BookFailureView(
                    colors: colors,
                    message: failure(context.l10n),
                    advice: load.advice?.call(context.l10n),
                    cause: load.cause,
                    problem: load.problem,
                    inLibrary: book.manga.favorite == true,
                    onRetry: _reading.retry,
                    onFolders: _openFolderSettings,
                    onDetails: _showTitle,
                    onRemove: _removeFromLibrary,
                  ),
                ...bookOverPage(context, ref, _reading, options: options),
                // Keyed, or what leaves the stack before them takes their place and their slide.
                BookTopBar(
                  key: const ValueKey('topBar'),
                  colors: colors,
                  pad: pad,
                  shown: (chrome.bars || !ready) && !locked,
                  ready: ready,
                  title: book.title,
                  chapter: _chapterName(),
                  bookmarked: at?['bookmark'] != null,
                  actions: actions,
                  onTitle: _openDetails,
                  onBookmark: () => unawaited(page.call('toggleBookmark')),
                ),
                if (ready)
                  BookBottomBar(
                    key: const ValueKey('bottomBar'),
                    colors: colors,
                    pad: pad,
                    shown:
                        chrome.bars && !locked && (!running || chrome.others),
                    actions: actions,
                    at: at,
                    info: book.info,
                    web: book.web,
                    onJump: moves.jump,
                    onHeld: (said) {
                      if (mounted) _scrubbed.value = said;
                    },
                    onPlace: () {
                      chrome.hide();
                      showBookGoTo(
                        context,
                        book: book,
                        moves: moves,
                        at: keeper.at,
                      );
                    },
                  ),
                BookOverBar(
                  reading: _reading,
                  colors: colors,
                  scrubbed: _scrubbed,
                ),
                if (lookups.current case final lookup?)
                  BookLookupCard(
                    lookup: lookup,
                    colors: colors,
                    onClose: lookups.close,
                    onHold: () => unawaited(page.call('holdLookup')),
                    onFind: _reading.findInBook,
                    onWho: _reading.story.on
                        ? (name) {
                            lookups.close();
                            _reading.story.showWho(name);
                          }
                        : null,
                  ),
                ReaderPadlock(onUnlock: _reading.unlocked),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
