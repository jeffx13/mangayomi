import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_match.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// A chapter or episode by its numbers; season 0 where none is named.
typedef ChapterPlace = ({int season, double number});

/// What a source's chapter list says about moving to it.
class SourceChapters {
  const SourceChapters({
    required this.count,
    required this.newest,
    required this.has,
    required this.ranges,
  });

  /// Trailers apart.
  final int count;

  /// The latest real date, in epoch milliseconds.
  final int? newest;

  /// Whether it lists the place asked about; true where none was.
  final bool has;

  /// The runs of whole numbers it lists, first to last.
  final List<(int, int)> ranges;
}

/// Reads [list], the chapters of [title] at a source, against [place].
SourceChapters readSourceChapters(
  String title,
  List<({String name, String badge, String? date, double? number})> list,
  ChapterPlace? place,
) {
  final recognition = ChapterRecognition();
  final rows = [
    for (final row in list)
      if (!ChapterRecognition.namesTrailer(title, row.name, row.badge)) row,
  ];
  final fetched = fetchedDates(rows.map((r) => r.date));
  final newest = [
    for (final row in rows)
      if (!fetched.contains(row.date)) ?int.tryParse(row.date ?? ''),
  ].where((date) => date > 0).maxOrNull;
  final read = [
    for (final row in rows)
      if (!ChapterRecognition.namesSpecial(title, row.name))
        // The source's own number, where it gives one.
        row.number != null
            ? (0, row.number)
            : recognition.rawSeasonAndNumber(title, row.name),
  ];
  final latest = read.fold(0, (most, r) => r.$1 > most ? r.$1 : most);
  final numbers = {
    for (final (_, number) in read)
      if (number != null &&
          number < ChapterRecognition.largestChapterNumber &&
          number >= 0)
        number.truncate(),
  }.sorted((a, b) => a - b);
  final ranges = <(int, int)>[];
  for (final number in numbers) {
    if (ranges.isNotEmpty && number == ranges.last.$2 + 1) {
      ranges.last = (ranges.last.$1, number);
    } else {
      ranges.add((number, number));
    }
  }
  return SourceChapters(
    count: rows.length,
    newest: newest,
    ranges: ranges,
    has:
        place == null ||
        read.any(
          (r) =>
              r.$2 == place.number &&
              (r.$1 == place.season ||
                  r.$1 == 0 ||
                  place.season == 0 && r.$1 == latest),
        ),
  );
}

/// A source that has something under the title's name.
class SourceMatch {
  const SourceMatch({
    required this.source,
    required this.title,
    required this.results,
    required this.score,
    this.detail,
    this.chapters,
  });

  final Source source;

  /// The result that matches best, and all of them, best first.
  final MManga title;
  final List<MManga> results;
  final double score;

  /// Asked for of a sure match only, with its [chapters] read.
  final MManga? detail;
  final SourceChapters? chapters;

  /// Whether it is the same title by its name.
  bool get sure => score >= massMigrationPreselectScore;

  /// [title] stored as one looked at and never added, which stands for [manga].
  Future<Manga> store(Manga manga) async {
    final stored = await mangaRepository.findOrCreate(
      Manga(
        imageUrl: title.imageUrl,
        name: title.name!.trim(),
        genre: title.genre?.map((e) => e.toString()).toList() ?? [],
        author: title.author ?? '',
        status: title.status ?? Status.unknown,
        description: title.description ?? '',
        link: title.link,
        source: source.name,
        lang: source.lang,
        lastUpdate: 0,
        itemType: source.itemType,
        artist: title.artist ?? '',
        sourceId: source.id,
      ),
      lang: source.lang!,
    );
    if (stored.favorite != true) {
      await mangaRepository.setStandsFor(stored.id!, manga.id!);
    }
    return stored;
  }
}

/// The other sources that could have [manga]: installed, of its kind and
/// language.
List<Source> otherSourcesOf(WidgetRef ref, Manga manga) {
  final adult = ref.read(showNSFWStateProvider);
  return [
    for (final source in sourceRepository.getUsableByItemType(manga.itemType))
      if (source.lang == manga.lang &&
          source.id != manga.sourceId &&
          source.name != manga.source &&
          (adult || !(source.isNsfw ?? false)) &&
          !(source.isLocal ?? false))
        source,
  ];
}

/// The chapters of the stored title [mangaId], as its source lists them now.
Future<List<Chapter>> chaptersNow(WidgetRef ref, int mangaId) async {
  await ref.read(
    updateMangaDetailProvider(
      mangaId: mangaId,
      isInit: false,
      showToast: false,
    ).future,
  );
  return chapterRepository.getAllByMangaId(mangaId);
}

/// Best first: it has the place, then how many chapters, how new, and how well
/// the name matches.
int compareSourceMatches(SourceMatch a, SourceMatch b) {
  final (x, y) = (a.chapters, b.chapters);
  int by(int Function(SourceChapters) of) =>
      (y == null ? 0 : of(y)) - (x == null ? 0 : of(x));
  for (final difference in [
    by((c) => c.has && c.count > 0 ? 1 : 0),
    by((c) => c.count),
    by((c) => c.newest ?? 0),
    b.score.compareTo(a.score),
  ]) {
    if (difference != 0) return difference;
  }
  return 0;
}

/// One title asked of many sources, a few at once.
class SourceMatches extends ChangeNotifier {
  SourceMatches({
    required this.ref,
    required this.manga,
    required this.sources,
    this.place,
    this.atOnce = 3,
  });

  final WidgetRef ref;
  final Manga manga;
  final List<Source> sources;

  /// The chapter one is at, or the one looked for.
  final ChapterPlace? place;
  final int atOnce;

  final found = <SourceMatch>[];
  final searching = <Source>[];
  final nothing = <Source>[];
  final failed = <(Source, Object)>[];

  String? _typed;
  var _round = 0;
  var _running = 0;
  final _waiting = <Source>[];

  /// Asks every source anew, for [typed] where a name was typed.
  void search({String? typed}) {
    _typed = typed;
    _round++;
    found.clear();
    nothing.clear();
    failed.clear();
    _waiting
      ..clear()
      ..addAll(sources);
    searching
      ..clear()
      ..addAll(sources);
    _running = 0;
    notifyListeners();
    _start();
  }

  void retry(Source source) {
    failed.removeWhere((f) => f.$1.id == source.id);
    searching.add(source);
    _waiting.add(source);
    notifyListeners();
    _start();
  }

  void _start() {
    while (_running < atOnce && _waiting.isNotEmpty) {
      _running++;
      unawaited(_ask(_waiting.removeAt(0), _round));
    }
  }

  Future<void> _ask(Source source, int round) async {
    SourceMatch? match;
    Object? error;
    try {
      match = await _match(source);
    } catch (e) {
      error = e;
    }
    // A new search, or the page was left.
    if (round != _round || _disposed) return;
    _running--;
    searching.removeWhere((s) => s.id == source.id);
    if (error != null) {
      failed.add((source, error));
    } else if (match == null) {
      nothing.add(source);
    } else {
      found.add(match);
    }
    notifyListeners();
    _start();
  }

  Future<SourceMatch?> _match(Source source) async {
    final result = await findBestMassMigrationMatch(
      ref: ref,
      manga: manga,
      destinationSource: source,
      typed: _typed,
    );
    final results = [
      for (final title in result.candidates)
        // Not the very entry one is moving from.
        if (source.id != manga.sourceId || title.link != manga.link) title,
    ];
    if (results.isEmpty) return null;
    final title = results.first;
    final score = scoreMassMigrationCandidate(
      manga: manga,
      candidate: title,
      trackTitles: [...massMigrationTrackTitles(manga), ?_typed],
    );
    if (score < massMigrationPreselectScore || _disposed) {
      return SourceMatch(
        source: source,
        title: title,
        results: results,
        score: score,
      );
    }
    final detail = await ref.read(
      getDetailProvider(url: title.link!, source: source).future,
    );
    return SourceMatch(
      source: source,
      title: title,
      results: results,
      score: score,
      detail: detail,
      chapters: readSourceChapters(manga.name ?? title.name ?? '', [
        for (final c in detail.chapters ?? const [])
          (
            name: c.name ?? '',
            badge: c.scanlator ?? '',
            date: c.dateUpload,
            number: c.number,
          ),
      ], place),
    );
  }

  var _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
