import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/show_info.dart';
import 'package:mangayomi/services/show_issue.dart';
import 'package:mangayomi/services/show_kind.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// Which episode of which show is looked for: all the names the app knows it
/// by, and the ids trackers have for it.
class EpisodeQuery {
  const EpisodeQuery({
    required this.names,
    this.season = 1,
    this.episode,
    this.issue,
    this.kind,
    this.film = false,
    this.alone = false,
    this.malId,
    this.aniListId,
    this.seriesId,
    this.fileName = '',
  });

  /// The title as the source names it first.
  final List<String> names;
  final int season;

  /// Null for a film, for a show's [issue] and where the number can't be told.
  final int? episode;

  /// What an issue of a variety show says of itself.
  final ShowIssue? issue;

  /// What the source calls the title, null where it doesn't.
  final ShowKind? kind;
  final bool film;

  /// Whether the title has no other episode: it may be a film.
  final bool alone;
  final int? malId, aniListId;

  /// The library title, under which what is found is remembered.
  final int? seriesId;

  /// The video's own name, for telling releases apart.
  final String fileName;

  String get title => names.isEmpty ? '' : names.first;

  /// Null where neither the source nor a tracker says.
  bool? get isAnime => switch (kind) {
    ShowKind.anime => true,
    ShowKind.series || ShowKind.variety || ShowKind.documentary => false,
    _ => malId != null || aniListId != null ? true : null,
  };

  /// The same with its number [by] further on, of [season] where another list
  /// has it there.
  EpisodeQuery shifted(int by, {int? season}) =>
      episode == null || by == 0 && (season ?? this.season) == this.season
      ? this
      : EpisodeQuery(
          names: names,
          season: season ?? this.season,
          episode: episode! + by,
          issue: issue,
          kind: kind,
          film: film,
          alone: alone,
          malId: malId,
          aniListId: aniListId,
          seriesId: seriesId,
          fileName: fileName,
        );
}

/// What the app knows about [episode], from the device alone.
Future<EpisodeQuery> episodeQueryOf(Chapter episode) async {
  final manga = episode.manga.value!;
  final title = manga.name ?? '';
  final recognition = ChapterRecognition();
  final (_, number) = recognition.seasonAndNumberOf(title, episode);
  final (said, _) = recognition.rawSeasonAndNumber(title, episode.name ?? '');
  final info = await showInfoStore.load(manga);
  final show = airingStore.peek(manga)?.show;
  int? linked(int sync) =>
      trackRepository.getMediaIdBySyncAndManga(sync, manga.id!) ??
      manga.idsOnTrackers[sync];
  final name = episode.name ?? '';
  final uploaded = int.tryParse(episode.dateUpload ?? '') ?? 0;
  final kind = showKindOf(manga.genre ?? const []);
  final issue =
      kind == ShowKind.variety && !ShowIssue.namesEpisode(name) ||
          kind != ShowKind.anime && ShowIssue.names(name)
      ? ShowIssue.read(
          name,
          show: title,
          day: uploaded > 0 ? ShowIssue.dayOf(uploaded) : null,
        )
      : null;
  final rows = chapterRepository.getAllByMangaId(manga.id).length;
  // An extra's number is its place in the list, unless its name says it.
  final counted = !(episode.isExtra ?? false) || ShowIssue.namesEpisode(name);
  final whole =
      issue == null &&
          counted &&
          number != null &&
          number >= 1 &&
          number == number.roundToDouble() &&
          !_quality.hasMatch(name)
      ? number.toInt()
      : null;
  // A film can stand there once in each language.
  final film =
      issue == null &&
      (kind == ShowKind.film
          ? rows <= 4
          : rows == 1 && (whole == null || title.contains('剧场版')));
  return EpisodeQuery(
    names: {
      title,
      ?info?.showTitle,
      ?show?.title,
      ...?info?.names,
    }.where((name) => name.trim().isNotEmpty).toList(),
    season: said > 0 ? said : showKey(title).season,
    // A special counts apart from the episodes that share its number.
    episode: film || ChapterRecognition.namesSpecial(title, name)
        ? null
        : whole,
    issue: issue,
    kind: kind,
    film: film,
    alone: rows == 1,
    malId: linked(1) ?? info?.malId,
    aniListId: linked(2) ?? info?.aniListId,
    seriesId: manga.id,
    fileName: name,
  );
}

/// 1080P and HD: what a film's only row is called by some sources.
final _quality = RegExp(
  r'^\s*(?:(?:hd|bd|web|uhd|超清|高清|蓝光)[\s-]*)*(?:[0-9]{3,4}\s*[pi]|[248]k)',
  caseSensitive: false,
);
