import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/current_kind.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/router/router.dart';

/// Nav destinations kept off the anime-only TV layout (the manga & novel
/// libraries). True means "keep this destination".
bool isNotHiddenLibOnTv(String nav) =>
    nav != "/MangaLibrary" && nav != "/NovelLibrary";

/// Null for a destination with no one kind to search.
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

/// The newest history row, of [itemType] when given, leaving out the titles
/// of a removed folder, which stay hidden until it is back.
History? latestToResume([ItemType? itemType]) =>
    historyRepository.getLatestHistory(
      itemType,
      (settingsRepository.currentOrNull?.removedLocalFolders ?? const [])
          .toSet(),
    );

/// Resumes the most recently read/watched entry from history (optionally filtered by [itemType]),
/// with the next chapter once that one is finished, or shows a snackbar if none found.
Future<void> resumeLatestHistory(
  BuildContext context, [
  ItemType? itemType,
]) async {
  final history = latestToResume(itemType);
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

/// Other tabs' lists are alive out of sight, so the one to move is the one a
/// finger would reach.
void scrollTabToTop(BuildContext shell) {
  void visit(Element element) {
    if (element case StatefulElement(state: final ScrollableState list)
        when axisDirectionToAxis(list.axisDirection) == Axis.vertical) {
      if (isOnScreen(element)) {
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

/// Library opens the kind last looked at, Activity its last part; the current
/// tab scrolls up; a double tap searches or resumes.
void openNavDestination(
  BuildContext context,
  WidgetRef ref,
  String destination, {
  required bool isDoubleTap,
}) {
  final target = resolveNavDestination(
    destination,
    visible: ref.read(visibleNavDestinationsProvider),
    // The libraries share the kind with Activity and Browse.
    lastVisited: destination == NavGroup.library
        ? libraryRouteFor(ref.read(currentKindProvider))
        : ref.read(lastNavMemberProvider)[destination],
  );
  if (isDoubleTap &&
      (target == '/history' || destination == NavGroup.activity)) {
    unawaited(resumeLatestHistory(context, ref.read(activityKindProvider)));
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
