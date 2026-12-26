import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/cinemeta.dart';
import 'package:mangayomi/services/subtitles/picked_title.dart';

/// Which series a title is, and its episodes there; once per title and season.
typedef _Place = ({SkipSeries series, List<CinemetaEpisode> episodes});

/// Openings and endings of series that are no anime: which one a title is,
/// Cinemeta knows, and TheIntroDB and IntroDB what viewers marked in it.
class MarkedTimes {
  MarkedTimes(this.net, {required this.keptIn});

  final ServiceNet net;

  /// Where answers are kept, so that an episode is asked for once and a
  /// downloaded one plays with no connection.
  final Directory keptIn;

  static final _places = <Object, Future<_Place?>>{};

  /// The series [episode] is of, by hand [picked] or found by its name, and
  /// what is marked in it; an empty [length] only keeps the answer.
  Future<(SkipSeries?, List<SkipSpan>)> of(
    Chapter episode,
    Duration length, {
    SkipSeries? picked,
  }) async {
    final names = [episode.manga.value?.name, episode.name];
    final file = File('${keptIn.path}/episode-${episode.id}.json');
    if (await _keptIn(file, names) case (final series, final said)
        when picked == null || picked.imdb == series.imdb) {
      return (series, readMarkedTimes(said[0], said[1], length));
    }
    final playing = await episodeQueryOf(episode);
    final known = pickedTitleOf(playing);
    final series =
        picked ??
        (known == null ? null : (imdb: known.imdb, title: known.title));
    final asked = known != null && known.imdb == series?.imdb
        ? known.episode
        : playing;
    final number = asked.episode;
    if (asked.film || number == null) return (picked, const <SkipSpan>[]);
    final key = (playing.seriesId, asked.season, series?.imdb);
    final place = await (_places[key] ??= _placeOf(asked, length, series)
        .onError<Object>((error, stack) {
          _places.remove(key);
          Error.throwWithStackTrace(error, stack);
        }));
    if (place == null) return (null, const <SkipSpan>[]);
    final (season, at) = _in(place.episodes, asked.season, number);
    final said = await _ask(place.series.imdb, season, at, length);
    if (_saysAnything(said)) {
      try {
        await keptIn.create(recursive: true);
        await file.writeAsString(
          jsonEncode({
            'of': names,
            'imdb': place.series.imdb,
            'title': place.series.title,
            'said': said,
          }),
        );
      } on FileSystemException {
        // A full disk keeps nothing, and the times are still good.
      }
    }
    return (place.series, readMarkedTimes(said[0], said[1], length));
  }

  /// Found by name alone, a series has to be like the title: drawn or not,
  /// with as many episodes, as long as the video. A short drama can share its
  /// name with a long one.
  Future<_Place?> _placeOf(
    EpisodeQuery asked,
    Duration length,
    SkipSeries? known,
  ) async {
    final cinemeta = Cinemeta(net);
    if (known != null) {
      return (
        series: known,
        episodes: (await cinemeta.series(known.imdb)).episodes,
      );
    }
    final listed = chapterRepository.getAllByMangaId(asked.seriesId).length;
    final found = await cinemeta.search(asked.title, film: false);
    final some = found.take(3).toList();
    final all = await Future.wait([
      for (final title in some) cinemeta.series(title.imdb),
    ]);
    for (final (i, (:episodes, :drawn, :minutes)) in all.indexed) {
      final regular = episodes.where((e) => e.season > 0).length;
      final part = length > Duration.zero && minutes != null
          ? length.inSeconds / 60 / minutes
          : 1.0;
      if (regular < (asked.episode ?? 1) ||
          regular + 5 < listed ||
          part < 0.5 ||
          part > 2 ||
          (asked.isAnime ?? drawn) != drawn) {
        continue;
      }
      return (
        series: (imdb: some[i].imdb, title: some[i].label),
        episodes: episodes,
      );
    }
    return null;
  }

  /// A source may count on across the seasons.
  (int, int) _in(List<CinemetaEpisode> episodes, int season, int number) {
    final regular = [
      for (final e in episodes)
        if (e.season > 0) e,
    ];
    if (season == 1 &&
        !regular.any((e) => e.season == 1 && e.episode == number) &&
        number <= regular.length) {
      final at = regular[number - 1];
      return (at.season, at.episode);
    }
    return (season, number);
  }

  /// TheIntroDB's answer and IntroDB's, null where one has none. One of them
  /// may be away.
  Future<List<Object?>> _ask(
    String imdb,
    int season,
    int episode,
    Duration length,
  ) async {
    ServiceFailure? trouble;
    var answered = false;
    Future<Object?> from(Uri uri) async {
      try {
        final answer = await net.json(uri, absent: const {404});
        answered = true;
        return answer;
      } on ServiceFailure catch (failure) {
        trouble = failure;
        return null;
      }
    }

    final said = await Future.wait([
      from(
        Uri.https('api.theintrodb.org', '/v4/media', {
          'imdb_id': imdb,
          'season': '$season',
          'episode': '$episode',
          if (length > Duration.zero) 'duration_ms': '${length.inMilliseconds}',
        }),
      ),
      from(
        Uri.https('api.introdb.app', '/segments', {
          'imdb_id': imdb,
          'season': '$season',
          'episode': '$episode',
        }),
      ),
    ]);
    if (!answered) throw trouble!;
    return said;
  }

  static bool _saysAnything(List<Object?> said) => said.any(
    (answer) =>
        answer is Map &&
        ['intro', 'recap', 'credits', 'outro'].any(
          (part) => switch (answer[part]) {
            null => false,
            final List list => list.isNotEmpty,
            _ => true,
          },
        ),
  );

  /// An episode's id may since be another's, after a backup was restored.
  static Future<(SkipSeries, List)?> _keptIn(
    File file,
    List<String?> names,
  ) async {
    try {
      if (jsonDecode(await file.readAsString())
          case {
            'of': [final name, final episode],
            'imdb': final String imdb,
            'title': final String title,
            'said': final List said,
          }
          when name == names[0] && episode == names[1]) {
        return ((imdb: imdb, title: title), said);
      }
    } catch (_) {
      // None yet, or cut short: asked again.
    }
    return null;
  }
}
