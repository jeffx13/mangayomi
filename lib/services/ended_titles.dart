import 'dart:math';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/bangumi_match.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// Ended, with everything of it here; in doubt it is not. A database that
/// knows of the end goes before the source's word: [bangumi] by the title's own
/// numbers, [undated] where it lists an episode without a day, and AniList's
/// [show].
bool endedInFull(
  Manga manga, {
  required AiringShow? show,
  Map<int, BangumiDay> bangumi = const {},
  bool undated = false,
  required DateTime now,
  required Iterable<Track> tracks,
  required Iterable<Chapter> Function() chapters,
}) {
  // Run on through several entries of a database, the show may get another: no
  // entry's end is its own.
  if (manga.status == Status.ongoing && manga.listedSeasons.length > 1) {
    return false;
  }
  final anime = manga.itemType == ItemType.anime;
  // Trakt counts what has aired, the local tracker repeats the source.
  int total(Set<TrackerProviders> databases) => tracks
      .where((t) => databases.any((d) => d.syncId == t.syncId))
      .fold(0, (most, t) => max(most, t.totalChapter ?? 0));
  // These two count a comic's or a novel's chapters only once it has ended.
  final ofBooks = anime
      ? 0
      : total(const {TrackerProviders.anilist, TrackerProviders.myAnimeList});
  final saysSource = manga.status == Status.completed;
  final bool over;
  final int all;
  if (bangumi.isNotEmpty) {
    over =
        (show?.over ?? true) &&
        !undated &&
        bangumi.values.every((e) => dayNumber(e.day) <= dayNumber(now));
    all = bangumi.keys.max;
  } else if (show != null) {
    all = show.total ?? 0;
    over = show.over && (all > 0 || saysSource);
  } else if (ofBooks > 0) {
    (over, all) = (true, ofBooks);
  } else {
    over = saysSource;
    all = anime
        ? total(const {
            TrackerProviders.anilist,
            TrackerProviders.myAnimeList,
            TrackerProviders.kitsu,
            TrackerProviders.simkl,
            TrackerProviders.bangumi,
          })
        : 0;
  }
  if (!over) return false;

  final recognition = ChapterRecognition();
  final seasons = <int>{};
  var count = 0;
  int? newest;
  for (final chapter in chapters()) {
    if ((chapter.isExtra ?? false) || (chapter.isTrailer ?? false)) continue;
    count++;
    if (ChapterRecognition.namesSpecial(manga.name ?? '', chapter.name ?? '')) {
      continue;
    }
    final (season, number) = recognition.seasonAndNumberOf(
      manga.name ?? '',
      chapter,
    );
    if (season > 0) seasons.add(season);
    if (number != null && number < ChapterRecognition.largestChapterNumber) {
      newest = max(newest ?? 0, number.floor());
    }
  }
  if (count == 0) return false;
  if (all <= 0) return true;
  // A database's entry is one season; extras may be numbered a little past it.
  final reached = newest ?? count;
  return seasons.length < 2 && reached >= all && reached <= all + 2;
}

/// [endedInFull] by what is stored; the stores have to be loaded.
bool hasEndedInFull(Manga manga) {
  final web = settingsRepository.current.webEpisodeInfo ?? true;
  return endedInFull(
    manga,
    show: web ? airingStore.peekCounted(manga)?.show : null,
    bangumi: web ? bangumiStore.peek(manga) ?? const {} : const {},
    undated: web && bangumiStore.undated(manga),
    now: DateTime.now(),
    tracks: trackRepository.getAllByMangaId(manga.id),
    chapters: () => chapterRepository.getAllByMangaId(manga.id!),
  );
}
