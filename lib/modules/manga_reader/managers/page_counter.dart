import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/modules/manga_reader/managers/place_keeper.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_views.dart';
import 'package:mangayomi/modules/manga_reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_back_chip.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// The number of the page read, and the jumps made with it: by the slider, the
/// grid of pages and the way back.
class PageCounter {
  PageCounter(this.at, this.views, this.place) {
    number.addListener(_announce);
    number.addListener(_countSinceJump);
  }

  final ReaderPosition at;
  final ReaderViews views;
  final PlaceKeeper place;

  /// The page's number in its chapter, from 0.
  late final number = ValueNotifier(at.openedAt);

  /// The chapter [number] counts in.
  late int? _chapterId = at.chapter.id;

  /// The page the slider is being dragged over, for its preview; null when it
  /// is not being dragged.
  final dragged = ValueNotifier<int?>(null);
  int? _dragFrom;

  final wayBack = WayBack();

  /// Offers the way from a page only looked at back to the reading place,
  /// which is saved again once that way is gone and another page is turned.
  void offerWayBack() {
    wayBack.offer(at.readingPlace, shown: number.value);
  }

  /// Takes the number of the page now read, and keeps it as the progress.
  void update() {
    final index = at.page?.index;
    if (index == null) return;
    if (number.value == index && _chapterId == at.chapter.id) return;
    _chapterId = at.chapter.id;
    number.value = index;
    if (wayBack.value == null) at.controller.visiting = false;
    // A spread shows its second page too: the chapter is read once that one is
    // on screen.
    at.controller.setPageIndex(
      at.lastPageShown ?? index,
      false,
      at.urlModel.pageUrls,
      whole: at.showsWholePages,
    );
    place.saveSoon();
    _tell(index);
  }

  void _tell(int index) => at.ref
      .read(currentIndexProvider(at.chapter).notifier)
      .setCurrentIndex(index);

  /// Turns to page [target] of the chapter read, counted from 0.
  void goTo(int target) {
    final actual = at.indexOfPage(target);
    if (actual == -1) return;
    views.navigated();
    final index = at.math.actualToPageViewIndex(actual);
    at.show(index);
    views.jumpTo(index);
    // A dragged slider already shows this number, which would pass for a page
    // not turned, and so not saved.
    at.noteEndLeft(at.math.lastActualIndexOnSpread(at.readIndex));
    _chapterId = null;
    update();
  }

  /// Goes to page [target], leaving the way back to [from].
  void jumpTo(int target, {int? from}) {
    final left = from ?? number.value;
    goTo(target);
    wayBack.jumped(from: left, to: target, shown: number.value);
  }

  void drag(int value) {
    if (dragged.value == null) _dragFrom = number.value;
    dragged.value = value;
    number.value = value;
    _tell(value);
  }

  void release(int value) {
    dragged.value = null;
    jumpTo(value, from: _dragFrom);
  }

  void _countSinceJump() {
    // A slider still dragged turns no page.
    if (dragged.value == null) wayBack.shows(number.value);
  }

  void _announce() {
    final context = at.context;
    if (!context.mounted || !MediaQuery.accessibleNavigationOf(context)) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        context.l10n.page_of(number.value + 1, at.urlModel.pageUrls.length),
        Directionality.of(context),
      ),
    );
  }

  void dispose() {
    number.dispose();
    dragged.dispose();
    wayBack.dispose();
  }
}
