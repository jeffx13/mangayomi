import 'dart:async';

import 'package:flutter/gestures.dart' show HitTestResult;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/history/providers/isar_providers.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/modules/manga/detail/widgets/read_action.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/item_type_filters.dart';

final libLocationRegex = RegExp(r"^/(Manga|Anime|Novel)Library$");

/// Nav destinations kept off the anime-only TV layout (the manga & novel
/// libraries). True means "keep this destination".
bool isNotHiddenLibOnTv(String nav) =>
    nav != "/MangaLibrary" && nav != "/NovelLibrary";

/// The ItemType a nav destination maps to, or null for destinations with no
/// single content type to scope a global search to (Updates, History,
/// Browse, More, ...). Shared by the desktop rail and mobile bottom bar's
/// double-tap-for-global-search handling.
ItemType? itemTypeForNavDest(String dest) => switch (dest) {
  "/MangaLibrary" => ItemType.manga,
  "/AnimeLibrary" => ItemType.anime,
  "/NovelLibrary" => ItemType.novel,
  _ => null,
};

/// How close together two taps on the same nav destination need to land to
/// count as a double-tap/double-click, rather than two separate single taps.
const navDoubleTapWindow = Duration(milliseconds: 450);

/// Whether [location] is a reader or the player.
bool isReadingScreen(String? location) => const {
  '/mangaReaderView',
  '/animePlayerView',
  '/novelReaderView',
}.contains(location);

/// Resumes the most recently read/watched entry from history (optionally filtered by [itemType]),
/// with the next chapter once that one is finished, or shows a snackbar if none found.
Future<void> resumeLatestHistory(
  BuildContext context, [
  ItemType? itemType,
]) async {
  // When an itemType is specified (e.g. from the active tab), strictly query that itemType.
  final history = itemType != null
      ? historyRepository.getLatestHistory(itemType)
      : historyRepository.getLatestHistory();
  if (history != null && history.chapterId != null) {
    final last = chapterRepository.findByIdSync(history.chapterId!);
    final manga = last?.manga.value;
    if (last != null && manga != null) {
      final chapter = pickUpAfter(manga, last)..manga.value ??= manga;
      await pushMangaReaderView(context: context, chapter: chapter);
      return;
    }
  }
  if (context.mounted) {
    botToast(context.l10n.nothing_to_resume, second: 2);
  }
}

/// Whether tapping [current] counts as a double-tap on [last], given when
/// [last] landed. Shared by the desktop rail and mobile bottom bar, which
/// each track their own last-tap state (an index vs. a route string) but
/// apply the same timing check to it.
bool isNavDoubleTap<T>(
  T current,
  T? last,
  DateTime? lastTapTime,
  DateTime now,
) {
  return current == last &&
      lastTapTime != null &&
      now.difference(lastTapTime) < navDoubleTapWindow;
}

/// Brings the list on screen below [shell] back to its top. The other tabs
/// and their lists are there too, only out of sight, and several lists have a
/// controller of their own: the one to move is the one a finger would reach.
void scrollTabToTop(BuildContext shell) {
  bool onScreen(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      hit,
      box.localToGlobal(box.size.center(Offset.zero)),
      View.of(context).viewId,
    );
    return hit.path.any((entry) => entry.target == box);
  }

  void visit(Element element) {
    if (element case StatefulElement(state: final ScrollableState list)
        when axisDirectionToAxis(list.axisDirection) == Axis.vertical) {
      if (onScreen(element)) {
        // As a Scaffold answers a tap on the iPhone's clock.
        list.position.animateTo(
          list.position.minScrollExtent,
          duration: const Duration(seconds: 1),
          curve: Curves.easeOutCirc,
        );
      }
      return;
    }
    element.visitChildElements(visit);
  }

  shell.visitChildElements(visit);
}

/// Opens [destination] from a tap on the navigation: a group resolves to the
/// member last visited, and the tab one is on goes back to the top of its
/// list. A second tap inside the double-tap window opens Global Search on a
/// library, or resumes reading on Activity and History, as it always has on
/// their own routes. Shared by the bottom bar and the rail.
void openNavDestination(
  BuildContext context,
  WidgetRef ref,
  String destination, {
  required bool isDoubleTap,
}) {
  final target = resolveNavDestination(
    destination,
    visible: ref.read(visibleNavDestinationsProvider),
    lastVisited: ref.read(lastNavMemberProvider)[destination],
  );
  if (isDoubleTap &&
      (target == '/history' || destination == NavGroup.activity)) {
    final visibleTypes = visibleItemTypes(ref.read(hideItemsStateProvider));
    final activeType = ref.read(activeHistoryItemTypeStateProvider);
    final effectiveType = visibleTypes.contains(activeType)
        ? activeType
        : visibleTypes.firstOrNull;
    unawaited(resumeLatestHistory(context, effectiveType));
    return;
  }
  final itemType = itemTypeForNavDest(target);
  if (isDoubleTap && itemType != null) {
    context.push('/globalSearch', extra: (null, itemType));
    return;
  }
  if (target == ref.read(routerCurrentLocationStateProvider)) {
    scrollTabToTop(context);
    return;
  }
  GoRouter.of(context).go(target);
}
