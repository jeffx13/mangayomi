import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart'
    show libraryListDelay;
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/today_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/ask_for_days.dart';
import 'package:mangayomi/services/releases/awaited_release.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';
import 'package:mangayomi/services/releases/title_outlook.dart';
import 'package:mangayomi/utils/frame_gaps.dart';
import 'package:mangayomi/utils/stream_throttle.dart';

/// A title of the library, what is known of its releases to come, and the one
/// [out] that is not here, [outFrom] the first number of that day.
typedef Upcoming = ({
  Manga manga,
  ReleaseOutlook outlook,
  Release? out,
  int? outFrom,
});

/// How many of [titles] Upcoming lists under [today].
int releasesOn(List<Upcoming> titles, int today) => titles
    .where(
      (title) =>
          title.out != null ||
          title.outlook.history.days.contains(today) ||
          title.outlook.ahead.any((r) => dayNumber(r.at) == today),
    )
    .length;

/// How often answers that come in show, at most.
const _answersDelay = Duration(seconds: 2);

/// Once with what is kept, and again as the library changes or AniList or
/// Bangumi has something to add.
final upcomingProvider = StreamProvider.autoDispose
    .family<List<Upcoming>, ItemType>((ref, kind) {
      final web =
          kind == ItemType.anime && ref.watch(webEpisodeInfoStateProvider);
      // Worked out by the clock: anew with the day, and below on each return.
      ref.watch(todayProvider);
      var titles = const <Manga>[];
      final changes = StreamController<int>();
      var last = 0;
      void changed([_]) => changes.add(++last);
      Future<void>? asking;
      // A library update saves every title, one at a time.
      final library =
          throttleLatest(
            mangaRepository.watchCalendarFavorites(kind),
            libraryListDelay,
          ).listen((found) {
            titles = found;
            changed();
            if (!web) return;
            asking ??= askForDays(found).whenComplete(() {
              asking = null;
            });
          }, onError: changes.addError);
      ref.onDispose(() {
        library.cancel();
        changes.close();
      });
      if (web) {
        final answers = StreamController<void>();
        void answered() => answers.add(null);
        final stores = Listenable.merge([airingStore, bangumiStore])
          ..addListener(answered);
        final shown = throttleLatest(
          answers.stream,
          _answersDelay,
        ).listen(changed);
        ref.onDispose(() {
          stores.removeListener(answered);
          shown.cancel();
          answers.close();
        });
      }
      final back = AppLifecycleListener(onResume: changed);
      ref.onDispose(back.dispose);
      // Of those that came while the page was out of sight, the last will do.
      return changes.stream
          .where((change) => change == last)
          .asyncMap((_) => _look(titles, web: web));
    });

Future<List<Upcoming>> _look(List<Manga> titles, {required bool web}) async {
  if (web) {
    await airingStore.load();
    await bangumiStore.load();
  }
  final gaps = FrameGaps();
  final found = <Upcoming>[];
  for (final manga in titles) {
    final outlook = outlookOfTitle(manga, web: web);
    final waited = awaitedReleases(manga, web: web);
    if (!outlook.over || waited.isNotEmpty) {
      found.add((
        manga: manga,
        outlook: outlook,
        out: waited.lastOrNull,
        outFrom: waited.firstOrNull?.number,
      ));
    }
    await gaps.leave();
  }
  return found;
}
