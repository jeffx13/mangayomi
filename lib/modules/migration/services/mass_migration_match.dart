import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/models/mass_migration_models.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/search.dart';

Future<MassMigrationSearchResult> findBestMassMigrationMatch({
  required WidgetRef ref,
  required Manga manga,
  required Source destinationSource,
}) async {
  final queries = buildMassMigrationQueries(manga);

  MassMigrationSearchResult? best;
  for (final query in queries) {
    final pages = await ref.read(
      searchProvider(
        source: destinationSource,
        page: 1,
        query: query,
        filterList: const [],
      ).future,
    );
    // A copy: the search provider caches this list for other screens.
    final candidates = [...?pages?.list];
    if (candidates.isEmpty) continue;
    final (selected, score) = _selectBestCandidate(
      manga: manga,
      queries: queries,
      candidates: candidates,
    );
    if (best == null || score > best.selectedScore) {
      best = MassMigrationSearchResult(
        usedQuery: query,
        candidates: candidates,
        selected: selected,
        selectedScore: score,
      );
    }
    // A shorter query is only worth trying while the match is a weak one.
    if (score >= massMigrationPreselectScore) break;
  }

  return best ?? const MassMigrationSearchResult(candidates: []);
}

Future<MassMigrationResolvedItem> resolveMassMigrationItem({
  required WidgetRef ref,
  required Manga manga,
  required Source destinationSource,
}) async {
  try {
    final searchResult = await findBestMassMigrationMatch(
      ref: ref,
      manga: manga,
      destinationSource: destinationSource,
    );
    return await _resolveMatchedPreview(
      ref: ref,
      manga: manga,
      destinationSource: destinationSource,
      searchResult: searchResult,
    );
  } catch (error) {
    return MassMigrationResolvedItem(
      sourceItem: manga,
      searchResult: const MassMigrationSearchResult(candidates: []),
      errorMessage: error.toString(),
    );
  }
}

Future<MassMigrationResolvedItem> _resolveMatchedPreview({
  required WidgetRef ref,
  required Manga manga,
  required Source destinationSource,
  required MassMigrationSearchResult searchResult,
}) async {
  final selectedCandidate = searchResult.selected;
  if (selectedCandidate == null) {
    return MassMigrationResolvedItem(
      sourceItem: manga,
      searchResult: searchResult,
    );
  }

  try {
    final preview = await ref.read(
      getDetailProvider(
        url: selectedCandidate.link!,
        source: destinationSource,
      ).future,
    );
    return MassMigrationResolvedItem(
      sourceItem: manga,
      searchResult: searchResult,
      selectedCandidate: selectedCandidate,
      destinationPreview: preview,
      // A weak match is offered but not ticked.
      shouldMigrate: searchResult.selectedScore >= massMigrationPreselectScore,
    );
  } catch (error) {
    return MassMigrationResolvedItem(
      sourceItem: manga,
      searchResult: searchResult,
      selectedCandidate: selectedCandidate,
      errorMessage: error.toString(),
    );
  }
}

List<String> buildMassMigrationQueries(Manga manga) {
  final queries = <String>{};

  void addQuery(String? value) {
    final cleaned = value?.trim();
    if (cleaned == null || cleaned.isEmpty) return;
    queries.add(cleaned);
  }

  addQuery(manga.name);
  for (final track in trackRepository.getAllByMangaId(manga.id)) {
    addQuery(track.title);
  }

  final name = manga.name?.trim();
  if (name != null && name.isNotEmpty) {
    addQuery(name.split(RegExp(r'\s*[:\-|/]\s*')).first);
    final beforeParenthesis = name.split('(').first.trim();
    if (beforeParenthesis.isNotEmpty && beforeParenthesis != name) {
      addQuery(beforeParenthesis);
    }
    final matches = RegExp(r'\(([^)]+)\)').allMatches(name);
    for (final match in matches) {
      addQuery(match.group(1));
    }
  }

  return queries.toList();
}

/// The score at which a match is ticked for migration: the same title, a
/// near match, or most of its words with the same author.
const massMigrationPreselectScore = 60.0;

(MManga, double) _selectBestCandidate({
  required Manga manga,
  required List<String> queries,
  required List<MManga> candidates,
}) {
  final scores = {
    for (final candidate in candidates)
      candidate: scoreMassMigrationCandidate(
        manga: manga,
        queries: queries,
        candidate: candidate,
      ),
  };
  candidates.sort((left, right) => scores[right]!.compareTo(scores[left]!));
  return (candidates.first, scores[candidates.first]!);
}

/// How well [candidate] matches [manga]: 100 for the same title, less for
/// part of it or some of its words, more for the same author or artist.
@visibleForTesting
double scoreMassMigrationCandidate({
  required Manga manga,
  required List<String> queries,
  required MManga candidate,
}) {
  final candidateName = _normalizeTitle(candidate.name);
  if (candidateName.isEmpty) return 0;

  var score = 0.0;
  for (final query in queries) {
    final normalizedQuery = _normalizeTitle(query);
    if (normalizedQuery.isEmpty) continue;
    if (normalizedQuery == candidateName) {
      score = score < 100 ? 100 : score;
      continue;
    }
    if (candidateName.contains(normalizedQuery) ||
        normalizedQuery.contains(candidateName)) {
      final ratio = normalizedQuery.length < candidateName.length
          ? normalizedQuery.length / candidateName.length
          : candidateName.length / normalizedQuery.length;
      score = score < (80 * ratio) ? 80 * ratio : score;
    }
    final tokenScore = _tokenOverlapScore(normalizedQuery, candidateName);
    score = score < tokenScore ? tokenScore : score;
  }

  final sourceAuthor = _normalizeTitle(manga.author);
  final sourceArtist = _normalizeTitle(manga.artist);
  final candidateAuthor = _normalizeTitle(candidate.author);
  final candidateArtist = _normalizeTitle(candidate.artist);
  if (sourceAuthor.isNotEmpty &&
      (sourceAuthor == candidateAuthor || sourceAuthor == candidateArtist)) {
    score += 15;
  }
  if (sourceArtist.isNotEmpty &&
      (sourceArtist == candidateArtist || sourceArtist == candidateAuthor)) {
    score += 10;
  }

  return score;
}

double _tokenOverlapScore(String left, String right) {
  final leftTokens = left.split(' ').where((token) => token.isNotEmpty).toSet();
  final rightTokens = right
      .split(' ')
      .where((token) => token.isNotEmpty)
      .toSet();
  if (leftTokens.isEmpty || rightTokens.isEmpty) return 0;
  final overlap = leftTokens.intersection(rightTokens).length;
  return (overlap / leftTokens.union(rightTokens).length) * 70;
}

/// Keeps letters and digits of any script, lowercased, with single spaces.
String _normalizeTitle(String? value) {
  return value
          ?.toLowerCase()
          .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
          .replaceAll(RegExp(r'\b(the|a|an)\b'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim() ??
      '';
}
