import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_feed.dart';
import 'package:mangayomi/modules/manga_reader/managers/place_keeper.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_chrome.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_views.dart';
import 'package:mangayomi/modules/manga_reader/utils/reading_kind.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';

/// The reading and page mode, auto-scroll and the cuts that follow from them.
class ReaderLayout {
  ReaderLayout(
    this.at,
    this.views,
    this.feed,
    this.chrome,
    this.place, {
    required this.rebuild,
    required this.onAutoScroll,
  });

  final ReaderPosition at;
  final ReaderViews views;
  final PageFeed feed;
  final ReaderChrome chrome;
  final PlaceKeeper place;

  final void Function(VoidCallback change) rebuild;

  /// Starts or stops auto-scroll as [autoScroll] and the mode stand.
  final VoidCallback onAutoScroll;

  late final autoScroll = ValueNotifier(at.controller.autoScrollValues().$1);
  late final autoScrollPage = ValueNotifier(autoScroll.value);
  late final scrollSpeed = ValueNotifier(at.controller.autoScrollValues().$2);

  void saveAutoScroll(bool enabled, double offset) =>
      at.controller.setAutoScroll(enabled, offset);

  void setMode(ReaderMode value, {bool fromUser = false}) {
    // A new reading mode moves the tap zones; show where they went, for a
    // moment, whether or not the map is set to show on start.
    final showZones =
        fromUser || at.ref.read(showNavigationOverlayOnStartStateProvider);
    if (fromUser) at.controller.setReaderMode(value);

    if (!value.isContinuous) place.spot = null;
    rebuild(() {
      at.mode.value = value;
      if (showZones) chrome.showZones();
      views.stayOn(feed.recut() ?? at.readIndex);
    });
    // After the mode is set: whether auto-scroll can run is asked of it.
    if (!value.isVerticalContinuous) {
      autoScroll.value = false;
    } else if (autoScrollPage.value) {
      autoScroll.value = true;
    }
    if (fromUser) chrome.hideZonesSoon();
  }

  /// Makes [mode] the one titles of this one's kind open in. This one follows
  /// it again, rather than keeping a mode of its own that says the same.
  void setDefaultMode(ReaderMode mode) {
    if (isLongStrip(at.controller.getManga())) {
      at.ref.read(stripReadingModeStateProvider.notifier).set(mode);
    } else {
      at.ref.read(defaultReadingModeStateProvider.notifier).set(mode);
    }
    at.controller.setReaderMode(null);
  }

  void useDefaultMode() {
    at.controller.setReaderMode(null);
    // Not getReaderMode: the write above waits its turn, the old pick there.
    setMode(at.controller.defaultReaderMode);
  }

  void _takeOwnMode() {
    final mode = at.controller.getReaderMode();
    if (mode != at.mode.value) setMode(mode);
  }

  /// The pages told a long strip: its mode is taken, and named.
  void followLongStrip() {
    // Not inside the build a picture already cached tells its size in.
    scheduleMicrotask(() {
      if (!at.context.mounted) return;
      if (at.controller.getReaderMode() == at.mode.value) return;
      _takeOwnMode();
      chrome.hint(chapter: false);
    });
  }

  /// Cuts the pages by the settings as they are now, staying on the one read.
  void recut({bool sizesChanged = false}) => rebuild(() {
    final found = feed.recut(sizesChanged: sizesChanged);
    if (found != null) views.stayOn(found);
  });

  void pageCut(int index, int parts) {
    // Opened at its end, the chapter goes on showing it: the page's last part.
    final held = at.controller.onlyEndShown ? 1 : 0;
    final moved = index < at.readIndex + held ? parts - 1 : 0;
    if (!at.mode.value.isContinuous) {
      if (moved > 0) views.stayOn(at.readIndex + moved);
      return;
    }
    views.stripPageCut(index, parts, moved: moved, held: held);
  }

  /// A page found to be wide stands alone in double page, and those after it
  /// pair anew. Not under the turn that brought it in.
  void widePageLoaded() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!at.context.mounted) return;
      rebuild(() {
        if (at.math.actualToPageViewIndex(at.readIndex) != at.currentIndex) {
          views.stayOn(at.readIndex);
        }
      });
    });
  }

  void toggleDoublePage() {
    final picked = at.pageMode == PageMode.onePage
        ? PageMode.doublePage
        : PageMode.onePage;
    rebuild(() {
      // With Double page auto on, the pick holds while reading; with it off,
      // it becomes the page mode from now on.
      if (at.ref.read(doublePageAutoStateProvider)) {
        ReaderPosition.pickedWhileAuto = picked;
      } else {
        at.controller.setPageMode(picked);
        at.configuredPageMode = picked;
      }
    });
  }

  PageMode? _lastPageMode;

  /// The page mode to build with on a screen turned as [orientation], the page
  /// read kept on show where it changed. From build.
  PageMode pageModeOn(Orientation orientation) {
    at.orientation = orientation;
    final mode = at.pageMode;
    final changed = _lastPageMode != null && _lastPageMode != mode;
    _lastPageMode = mode;
    if (changed) views.stayOn(feed.recut() ?? at.readIndex);
    return mode;
  }

  /// Follows the settings changed while reading. From build.
  void watchSettings(WidgetRef ref) {
    for (final kind in [
      defaultReadingModeStateProvider,
      stripReadingModeStateProvider,
    ]) {
      ref.listen<ReaderMode>(kind, (_, _) => _takeOwnMode());
    }
    ref.listen<bool>(cropBordersStateProvider, (_, _) {
      recut(sizesChanged: true);
    });
    for (final cuts in [
      splitWidePagesStateProvider,
      dualPageInvertStateProvider,
    ]) {
      ref.listen<bool>(cuts, (_, _) => recut());
    }
    ref.listen<bool>(doublePageSingleFirstPageStateProvider, (_, _) {
      if (at.isDoublePage) rebuild(() => views.stayOn(at.readIndex));
    });
  }

  void dispose() {
    autoScroll.dispose();
    autoScrollPage.dispose();
    scrollSpeed.dispose();
  }
}
