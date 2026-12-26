import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/aniskip.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/show_search.dart';
import 'package:mangayomi/services/episode_match.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/marked_times.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/show_info.dart';
import 'package:mangayomi/services/show_kind.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// Kept, not to be asked in every episode.
final _looked = <Object, SkipShow?>{};

/// The viewer's pick, else the tracked show, else one found before or by the
/// title; a found one is kept for offline.
Future<SkipShow?> _showToAskAbout(
  Manga manga, {
  SkipShow? picked,
  SkipShow? found,
}) async {
  if (picked != null) return picked;
  final title = manga.name ?? '';
  // Of a link, else as the source names it.
  final mal =
      trackRepository.getMediaIdBySyncAndManga(1, manga.id!) ??
      manga.idsOnTrackers[1];
  if (mal != null) return (malId: mal, title: title);
  final aniList =
      trackRepository.getMediaIdBySyncAndManga(2, manga.id!) ??
      manga.idsOnTrackers[2];
  if (aniList == null) {
    if (found != null) return found;
    final info = await showInfoStore.load(manga);
    if (info case ShowInfo(:final malId?, :final showTitle?)) {
      return (malId: malId, title: showTitle);
    }
  }
  final key = aniList ?? title;
  if (!_looked.containsKey(key)) {
    try {
      final media = aniList == null
          ? await findShow(title)
          : (await fetchMediaWithRelations(aniList)).$1;
      _looked[key] = switch (media?.idMal) {
        final malId? => (malId: malId, title: media!.title),
        null => null,
      };
    } catch (_) {
      if (found == null) rethrow;
      return found;
    }
  }
  final show = _looked[key];
  if (show != null) airingStore.keepFound(manga.id!, show);
  return show;
}

/// The season of its show that [episode] is of, where a tracker lists that as
/// several, and its number there; none where the season has no id to ask by.
/// [picked] by the viewer goes before it, unless it is one of them.
(SkipShow?, int?)? _seasonOf(Manga manga, Chapter episode, SkipShow? picked) {
  final seasons = TitleSeasons.of(manga);
  final number = seasons.through(episode);
  final place = number == null ? -1 : seasons.listed.placeOf(number);
  if (place < 0 ||
      number != number!.roundToDouble() ||
      picked != null &&
          seasons.listed.every((season) => season.malId != picked.malId)) {
    return null;
  }
  final season = seasons.listed[place];
  return switch (season.malId) {
    null => (null, null),
    final malId => (
      (malId: malId, title: '${manga.name} · ${season.name}'),
      number.toInt() - season.begins + 1,
    ),
  };
}

/// Whom to ask about [episode], and by which number.
Future<(SkipShow?, int?)> skipLookupOf(
  Chapter episode, {
  required bool webInfo,
  SkipShow? picked,
  SkipShow? found,
}) async {
  final manga = episode.manga.value!;
  if (_seasonOf(manga, episode, picked) case final season?) return season;
  final show = await _showToAskAbout(manga, picked: picked, found: found);
  return (
    show,
    show == null ? null : await _skipNumberOf(show, episode, webInfo: webInfo),
  );
}

/// A source may count across seasons or parts, which the web's list knows.
Future<int?> _skipNumberOf(
  SkipShow show,
  Chapter episode, {
  required bool webInfo,
}) async {
  final manga = episode.manga.value!;
  if (webInfo && hasWebShow(manga)) {
    final info = await showInfoStore.load(manga);
    if (info != null && info.malId == show.malId) {
      final number = matchEpisodes(
        manga.name ?? '',
        chapterRepository.getAllByMangaId(manga.id),
        info,
        now: DateTime.now(),
      )?.byChapter[episode.id]?.web.number;
      if (number != null) return number;
    }
  }
  return episodeNumberIn(show, manga.name ?? '', episode);
}

/// Whether [manga] is an anime: picked or linked as one, or by what its source
/// calls it; null where nothing says.
bool? _isAnime(Manga manga, SkipShow? picked) =>
    picked != null ||
        [1, 2].any(
          (tracker) =>
              trackRepository.getMediaIdBySyncAndManga(tracker, manga.id!) !=
                  null ||
              manga.idsOnTrackers[tracker] != null,
        )
    ? true
    : switch (showKindOf(manga.genre ?? const [])) {
        ShowKind.anime => true,
        ShowKind.series || ShowKind.variety || ShowKind.documentary => false,
        _ => null,
      };

/// The show [episode] was taken for, null where none was found, and what
/// viewers marked in it: AniSkip knows anime, by [aniSkip], and [marked] films
/// and any other series. Where nothing says which a title is, both are asked.
Future<(String?, List<SkipSpan>)> skipTimesOf(
  Chapter episode, {
  required bool webInfo,
  required Future<List<SkipSpan>> Function(int malId, int number) aniSkip,
  required Future<(SkipSeries?, List<SkipSpan>)> Function() marked,
  SkipShow? picked,
  SkipShow? found,
  SkipSeries? series,
}) async {
  final anime = series != null ? false : _isAnime(episode.manga.value!, picked);
  // IMDb counts the seasons of an anime in its own way; a film has none.
  final byImdb = anime != true || (await episodeQueryOf(episode)).film;
  String? name;
  Object? trouble;
  StackTrace? where;
  if (anime != false) {
    try {
      final (show, number) = await skipLookupOf(
        episode,
        webInfo: webInfo,
        picked: picked,
        found: found,
      );
      name = show?.title;
      if (show != null && number != null) {
        final times = await aniSkip(show.malId, number);
        if (times.isNotEmpty) return (name, times);
      }
    } catch (error, stack) {
      if (!byImdb) rethrow;
      (trouble, where) = (error, stack);
    }
  }
  if (byImdb) {
    final (other, times) = await marked();
    if (other != null && (times.isNotEmpty || name == null)) {
      return (other.title, times);
    }
  }
  if (trouble != null) Error.throwWithStackTrace(trouble, where!);
  return (name, const <SkipSpan>[]);
}

/// For a downloaded [episode], played with no connection.
Future<void> keepSkipTimes(Chapter episode, {required bool webInfo}) async {
  try {
    final id = episode.mangaId!;
    final keptIn = await skipTimesDirectory();
    // A download's length isn't known: all lengths are asked for.
    await skipTimesOf(
      episode,
      webInfo: webInfo,
      picked: airingStore.pickOf(id),
      found: airingStore.foundOf(id),
      series: airingStore.seriesOf(id),
      aniSkip: (malId, number) =>
          fetchSkipTimes(malId, number, Duration.zero, keptIn: keptIn),
      marked: () => MarkedTimes(
        ServiceNet(),
        keptIn: keptIn,
      ).of(episode, Duration.zero, picked: airingStore.seriesOf(id)),
    );
  } catch (error, stack) {
    recordError(
      error,
      stack: stack,
      source: 'skip_times',
      level: LogLevel.warning,
    );
  }
}
