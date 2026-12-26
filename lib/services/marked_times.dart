import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/cinemeta.dart';
import 'package:mangayomi/services/subtitles/picked_title.dart';

/// Which series or film a title is, its episodes there and how many [minutes]
/// it takes; once per title and season.
typedef _Place = ({
  SkipSeries series,
  List<CinemetaEpisode> episodes,
  int? minutes,
});

/// What is kept of an answer: whose it is, and what the two services [said].
typedef _Kept = ({SkipSeries series, int? minutes, List said});

/// Openings and endings of series that are no anime, and of films: which one a
/// title is, Cinemeta knows, and TheIntroDB and IntroDB what viewers marked.
class MarkedTimes {
  MarkedTimes(this.net, {required this.keptIn});

  final ServiceNet net;

  /// Where answers are kept, so that an episode is asked for once and a
  /// downloaded one plays with no connection.
  final Directory keptIn;

  static final _places = <Object, Future<_Place?>>{};

  /// The series or film [episode] is of, by hand [picked] or found by its name,
  /// and what is marked in it; an empty [length] only keeps the answer.
  Future<(SkipSeries?, List<SkipSpan>)> of(
    Chapter episode,
    Duration length, {
    SkipSeries? picked,
  }) async {
    final names = [episode.manga.value?.name, episode.name];
    final file = File('${keptIn.path}/episode-${episode.id}.json');
    if (await _keptIn(file, names) case final kept?
        when picked == null || picked.imdb == kept.series.imdb) {
      return (kept.series, _read(kept, length));
    }
    final playing = await episodeQueryOf(episode);
    final known = pickedTitleOf(playing);
    final series =
        picked ??
        (known == null
            ? null
            : (imdb: known.imdb, title: known.title, film: known.film));
    final asked = known != null && known.imdb == series?.imdb
        ? known.episode
        : playing;
    final number = asked.episode;
    if (number == null && !(series?.film ?? asked.film)) {
      return (picked, const <SkipSpan>[]);
    }
    final key = (playing.seriesId, asked.season, series?.imdb);
    final place = await (_places[key] ??= _placeOf(asked, length, series)
        .onError<Object>((error, stack) {
          _places.remove(key);
          Error.throwWithStackTrace(error, stack);
        }));
    if (place == null) return (null, const <SkipSpan>[]);
    final said = await _ask(
      place.series.imdb,
      place.series.film ? null : _in(place.episodes, asked.season, number ?? 1),
      length,
    );
    final kept = (series: place.series, minutes: place.minutes, said: said);
    if (_saysAnything(said)) {
      try {
        await keptIn.create(recursive: true);
        await file.writeAsString(
          jsonEncode({
            'of': names,
            'imdb': place.series.imdb,
            'title': place.series.title,
            'film': place.series.film,
            'minutes': place.minutes,
            'said': said,
          }),
        );
      } on FileSystemException {
        // A full disk keeps nothing, and the times are still good.
      }
    }
    return (place.series, _read(kept, length));
  }

  static List<SkipSpan> _read(_Kept kept, Duration length) => readMarkedTimes(
    kept.said[0],
    kept.said[1],
    length,
    film: switch (kept) {
      (series: (film: true, imdb: _, title: _), :final minutes?, said: _) =>
        Duration(minutes: minutes),
      _ => null,
    },
  );

  Future<_Place?> _placeOf(
    EpisodeQuery asked,
    Duration length,
    SkipSeries? known,
  ) async {
    if (known != null) {
      final (:episodes, drawn: _, :minutes) = await Cinemeta(net)
          .about(known.imdb, film: known.film);
      return (series: known, episodes: episodes, minutes: minutes);
    }
    if (asked.film) return _filmOf(asked, length);
    // Some sources call a film's only row an episode.
    final film = asked.alone ? await _filmOf(asked, length) : null;
    if (film != null && _off(film.minutes, length) <= _same) return film;
    return await _seriesOf(asked, length) ?? film;
  }

  /// How much longer or shorter than [minutes] a video is, of 1, at the most
  /// for the [_same] film and for another cut of it.
  static const _same = 0.05, _cut = 0.35;
  static double _off(int? minutes, Duration length) =>
      length <= Duration.zero || minutes == null
      ? _cut
      : (length.inSeconds / 60 / minutes - 1).abs();

  /// Films often share a name: the first of them as long as the video, else
  /// the first this can be a longer cut of.
  Future<_Place?> _filmOf(EpisodeQuery asked, Duration length) async {
    final cinemeta = Cinemeta(net);
    final some = (await cinemeta.search(
      asked.title,
      film: true,
    )).take(5).toList();
    final all = await Future.wait([
      for (final title in some) cinemeta.about(title.imdb, film: true),
    ]);
    for (final near in const [_same, _cut]) {
      for (final (i, (episodes: _, :drawn, :minutes)) in all.indexed) {
        if (_off(minutes, length) > near || (asked.isAnime ?? drawn) != drawn) {
          continue;
        }
        return (
          series: (imdb: some[i].imdb, title: some[i].label, film: true),
          episodes: const <CinemetaEpisode>[],
          minutes: minutes,
        );
      }
    }
    return null;
  }

  /// Found by name alone, a series has to be like the title: drawn or not,
  /// with as many episodes, as long as the video. A short drama can share its
  /// name with a long one.
  Future<_Place?> _seriesOf(EpisodeQuery asked, Duration length) async {
    final cinemeta = Cinemeta(net);
    final listed = chapterRepository.getAllByMangaId(asked.seriesId).length;
    final found = await cinemeta.search(asked.title, film: false);
    final some = found.take(3).toList();
    final all = await Future.wait([
      for (final title in some) cinemeta.about(title.imdb, film: false),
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
        series: (imdb: some[i].imdb, title: some[i].label, film: false),
        episodes: episodes,
        minutes: minutes,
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
  /// may be away. A film has no season and episode to ask [at], and IntroDB
  /// has no films.
  Future<List<Object?>> _ask(
    String imdb,
    (int, int)? at,
    Duration length,
  ) async {
    final about = {
      'imdb_id': imdb,
      if (at case (final season, final episode)) ...{
        'season': '$season',
        'episode': '$episode',
      },
    };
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
          ...about,
          if (length > Duration.zero) 'duration_ms': '${length.inMilliseconds}',
        }),
      ),
      at == null
          ? Future<Object?>.value()
          : from(Uri.https('api.introdb.app', '/segments', about)),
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
  static Future<_Kept?> _keptIn(File file, List<String?> names) async {
    try {
      if (jsonDecode(await file.readAsString())
          case {
                'of': [final name, final episode],
                'imdb': final String imdb,
                'title': final String title,
                'said': final List said,
              } &&
              final kept
          when name == names[0] && episode == names[1]) {
        return (
          series: (imdb: imdb, title: title, film: kept['film'] == true),
          minutes: kept['minutes'] as int?,
          said: said,
        );
      }
    } catch (_) {
      // None yet, or cut short: asked again.
    }
    return null;
  }
}
