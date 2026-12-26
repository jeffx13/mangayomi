import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/chapter_switch.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_counter.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_feed.dart';
import 'package:mangayomi/modules/manga_reader/managers/place_keeper.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_chrome.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_views.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_zoom.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_page_index_math.dart';
import 'package:mangayomi/modules/manga_reader/utils/strip_spot.dart';

/// What happens as a page comes into view, turned to or scrolled to: its
/// chapter and number are counted, and the pages after it sent for.
class PageArrivals {
  PageArrivals(
    this.at, {
    required this.views,
    required this.zoom,
    required this.feed,
    required this.chrome,
    required this.counter,
    required this.chapters,
    required this.place,
    required this.rebuild,
    required this.isDragging,
  });

  final ReaderPosition at;
  final ReaderViews views;
  final ReaderZoom zoom;
  final PageFeed feed;
  final ReaderChrome chrome;
  final PageCounter counter;
  final ReaderChapterSwitch chapters;
  final PlaceKeeper place;

  final void Function(VoidCallback change) rebuild;

  /// Whether a finger or pointer drags the pages.
  final bool Function() isDragging;

  /// A page or spread the paged view turned to.
  void turned(int index) {
    final changed = at.currentIndex != index;
    at.show(index);
    _followChapter();
    at.noteEndLeft(at.math.lastActualIndexOnSpread(at.readIndex));
    zoom.update();

    if (changed) {
      unawaited(chrome.flash());
      feed.recovery.approach(at.readIndex);
    }
    counter.update();

    if (at.pages.length - 1 - at.readIndex <= feed.preloadAmount) {
      unawaited(feed.loadNext());
    }
    feed.transitionShown(at.pages[at.readIndex].isTransitionPage);
    feed.evictAndPrefetch();
  }

  bool _scrollNoted = false;

  /// The strip moved: what it has on screen is taken once it is laid out.
  void scrolled() {
    if (_scrollNoted) return;
    _scrollNoted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollNoted = false;
      if (at.context.mounted) _takeStrip();
    });
  }

  void _takeStrip() {
    final shown = views.stripShown(dragging: isDragging());
    if (shown == null) return;
    final (first, last) = shown;
    final changed = at.currentIndex != first;
    at.show(first);
    place.spot = at.mode.value.isContinuous && !at.isDoublePage
        ? stripSpot(views.list, views.strip.position, at.pages, at.readIndex)
        : null;
    if (changed) {
      unawaited(chrome.flash());
      feed.recovery.approach(at.readIndex);
    }
    _followChapter();

    // Once a page: working out the next chapter at every frame made strips stutter.
    final math = at.math;
    if (changed && math.pageViewPageCount - 1 - last <= feed.preloadAmount) {
      unawaited(feed.loadNext());
    }
    final lastShown = math.lastActualIndexOnSpread(
      math.pageViewToActualIndex(last),
    );
    feed.transitionShown(at.pages[lastShown].isTransitionPage);

    at.noteEndLeft(lastShown);
    counter.update();
    if (chapterEndShown(
      at.pages,
      at.readIndex,
      lastShown,
      atEnd: views.strip.position.extentAfter < 1,
    )) {
      at.controller.setPageIndex(
        at.controller.getCachedPageLength(at.urlModel.pageUrls) - 1,
        false,
        at.urlModel.pageUrls,
      );
    }
    if (changed) feed.evictAndPrefetchSoon();
  }

  /// Counts the chapter of the page read, once scrolled or swiped into.
  void _followChapter() {
    if (!chapters.follow(number: counter.number.value)) return;
    rebuild(() {});
    counter.wayBack.drop();
    // A strip has the name in it, on a line of its own.
    if (!at.mode.value.isContinuous) chrome.hint(chapter: true);
  }

  /// A library update added chapters to the title, or took some.
  Future<void> chaptersChanged() async {
    rebuild(chapters.look);
    // The end page said there was no next one: it follows now.
    if (!feed.atTitleEnd || chapters.beside.next == null) return;
    feed.atTitleEnd = false;
    await feed.loadNext(again: true);
    if (at.context.mounted && !at.mode.value.isContinuous) {
      turned(at.currentIndex);
    }
  }
}
