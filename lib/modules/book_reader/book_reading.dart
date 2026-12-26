import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_auto_scroll.dart';
import 'package:mangayomi/modules/book_reader/book_chrome.dart';
import 'package:mangayomi/modules/book_reader/book_contents_panel.dart';
import 'package:mangayomi/modules/book_reader/book_marks_tab.dart';
import 'package:mangayomi/modules/book_reader/book_curl.dart';
import 'package:mangayomi/modules/book_reader/book_details.dart';
import 'package:mangayomi/modules/book_reader/book_ending.dart';
import 'package:mangayomi/modules/book_reader/book_finds.dart';
import 'package:mangayomi/modules/book_reader/book_glosses.dart';
import 'package:mangayomi/modules/book_reader/book_keeper.dart';
import 'package:mangayomi/modules/book_reader/book_load.dart';
import 'package:mangayomi/modules/book_reader/book_lookups.dart';
import 'package:mangayomi/modules/book_reader/book_notes.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/book_page_feed.dart';
import 'package:mangayomi/modules/book_reader/book_phone.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_translation.dart';
import 'package:mangayomi/modules/book_reader/story/book_story.dart';
import 'package:mangayomi/modules/book_reader/book_voice.dart';
import 'package:mangayomi/modules/book_reader/book_way_back.dart';
import 'package:mangayomi/modules/book_reader/book_web_source.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';

class BookReading {
  BookReading(this.book, this.context, this.ref, {required this.changed})
    : _readBefore = BookStory.readBefore(book);

  final DateTime? _readBefore;

  final OpenBook book;
  final BuildContext context;
  final WidgetRef ref;

  final VoidCallback changed;

  final page = BookPage();
  final curl = GlobalKey<BookCurlState>();
  late final keeper = BookKeeper(book, ref);
  late final load = BookLoad(book, ref, changed: changed);
  late final chrome = BookChrome(
    failed: () => load.failure != null,
    changed: changed,
  );
  late final phone = BookPhone(context, ref, turnPage: turnPage);
  late final auto = BookAutoScroll(
    page,
    context,
    ref,
    held: _pageHeld,
    changed: changed,
  );
  late final voice = BookVoice(
    book,
    keeper,
    page,
    auto,
    context,
    ref,
    started: chrome.hide,
  );
  late final moves = BookWayBack(
    book,
    keeper,
    page,
    context,
    ref,
    changed: changed,
  );
  late final lookups = BookLookups(
    book,
    keeper,
    page,
    context,
    ref,
    changed: changed,
  );
  late final finds = BookFinds(
    page,
    onShow: _onHit,
    changed: changed,
    downloaded: _downloaded,
    download: _download,
  );
  late final notes = BookNotes(book, keeper, page, context, changed: changed);
  late final translator = BookTranslator(book, keeper, context, ref);
  late final ending = BookEnding(book, keeper, context, ref);
  late final glosses = BookGlosses(page, ref, changed: changed);
  late final story = BookStory(
    book,
    page,
    context,
    ref,
    changed: changed,
    findPlaces: _findPlaces,
    lastRead: _readBefore,
  );
  late final source = BookWebSource(book, phone, context, ref);
  late final feed = BookPageFeed(
    book,
    page,
    load,
    keeper,
    notes,
    translator,
    source,
    curl,
    context,
    ref,
  );

  void retry() {
    feed.reset();
    page.web = null;
    load.retry();
  }

  void openContents(BookPanelTab tab, {BookMarks marks = BookMarks.all}) {
    if (book.info == null) return;
    chrome.show(bars: false);
    showBookContents(
      context,
      tab: tab,
      book: book,
      finds: finds,
      notes: notes,
      moves: moves,
      at: keeper.at,
      pace: ref.read(bookReaderOptionsProvider).pace,
      marks: marks,
    );
  }

  ({Set<int> here, int count})? _downloaded() {
    if (!book.web) return null;
    final ids = downloadRepository.getDownloadedIdsAmong([
      for (final row in book.rows) row.id!,
    ]).toSet();
    return (
      here: {
        for (final (i, row) in book.rows.indexed)
          if (ids.contains(row.id)) i,
      },
      count: book.rows.length,
    );
  }

  void _download(List<int> chapters) => unawaited(
    queueDownloads(ProviderScope.containerOf(context, listen: false), [
      for (final i in chapters) book.rows[i],
    ]),
  );

  void _onHit(String cfi) {
    chrome.hide();
    unawaited(moves.look('showHit', [cfi]));
  }

  void lock() {
    readerLock.lock(context);
    chrome.show(bars: false);
    if (lookups.current != null) lookups.close();
    feed.send();
  }

  /// Unlocked, the bars come back.
  void unlocked() {
    chrome.show(bars: true);
    feed.send();
  }

  void _findPlaces(String name, Map<String, dynamic> upTo) {
    finds.search(name, upTo: upTo);
    openContents(BookPanelTab.search);
  }

  void findInBook(String text) {
    lookups.close();
    finds.search(text);
    openContents(BookPanelTab.search);
  }

  /// The page moving by itself waits meanwhile.
  bool? _pageHeld() {
    if (!load.ready || !context.mounted) return null;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return chrome.bars ||
        lookups.current != null ||
        chrome.footnote ||
        !(ModalRoute.isCurrentOf(context) ?? true) ||
        lifecycle != null && lifecycle != AppLifecycleState.resumed;
  }

  void startAuto() {
    voice.cancel(); // a read aloud still loading is not started after all
    if (ref.read(readAloudProvider) != null) {
      unawaited(NovelTtsService.instance.stop());
    }
    chrome.hide();
    auto.start();
  }

  void turnPage({required bool forward}) {
    if (curl.currentState case final drawn?) {
      drawn.turnPage(forward: forward, rtl: book.info?.rtl ?? false);
    } else {
      unawaited(page.call(forward ? 'next' : 'prev'));
    }
  }

  Future<void> updateSource() async {
    if (!await source.update()) return;
    feed.send();
    await page.call('retry');
  }

  Future<void> openWebView() async {
    if (await source.open(keeper.row ?? book.opened)) {
      unawaited(page.call('retry'));
    }
  }

  /// The page loaded again has none of these.
  void pageReset() {
    page.held = null;
    glosses.reset();
    finds.reset();
    auto.reset();
    moves.reset();
    chrome
      ..footnote = false
      ..pinching = false;
    changed();
    lookups.closed();
    curl.currentState?.changed();
  }

  void opened(Map<String, dynamic> m) {
    final info = BookInfo(m);
    book.opens(info);
    load.ready = true;
    changed();
    unawaited(takeBookDetails(book, page, info.title, '${m['author'] ?? ''}'));
    voice.meet();
    moves.offerTimerStart();
    unawaited(story.opened());
    if (keeper.arrival case (:final heard, play: true)) {
      keeper.arrival = null;
      unawaited(voice.readAloudAt(heard));
    }
    feed.send(); // the phone may have been turned meanwhile
    // CI's simulator run looks for this line: Dart can't read environment variables
    // on iOS.
    if (kDebugMode) {
      debugPrint(
        '[book reader] opened "${info.title}": ${info.sectionIds.length} '
        'sections; ${book.rows.map((r) => r.name).join(' | ')}',
      );
    }
  }

  void relocated(Map<String, dynamic> m) {
    keeper.voiceStopped = null;
    curl.currentState?.moved(
      '${m['index']}:${m['cfi']}',
      reflow: m['reason'] == 'anchor',
      atStart: m['atStart'] == true,
      atEnd: m['atEnd'] == true,
    );
    final row = keeper.rowAt((m['index'] as num?)?.toInt());
    final from = keeper.row;
    // The place it leaves.
    if (from != null && row.id != from.id) keeper.save();
    final read = BookKeeper.reading.contains(m['reason']);
    moves.follow(m);
    keeper.moved(m, row);
    if (book.web && row.id == book.rows.last.id) {
      unawaited(ending.askForNewer());
    }
    // Moved by itself, the bars stay.
    if (read && m['auto'] != true) chrome.bars = false;
    changed();
    if (read) {
      moves.turned();
      story.turned();
      glosses.turned();
    }
  }

  void settleTurn(bool keep) => page.settle(keep).forEach(relocated);

  /// Everything goes with the reader; the voice reads on.
  void close() {
    feed.close();
    translator.stop();
    load.stopWaiting();
    auto.close();
    keeper
      ..addReadingTime(always: true)
      ..save();
  }

  void dispose() {
    load.close();
    finds.dispose();
    page.dispose();
    voice.close();
    notes.close();
  }
}
