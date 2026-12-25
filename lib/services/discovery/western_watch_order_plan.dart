import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/trakt_models.dart';

enum WesternWatchOrderItemKind { movie, show, season, episode }

enum WesternWatchOrderItemRole { previous, current, next, neutral }

enum WesternWatchOrderSourceKind { publicList, showSeasons }

/// Where a western watch-order plan came from.
final class WesternWatchOrderSource {
  const WesternWatchOrderSource({
    required this.kind,
    required this.name,
    this.author,
    this.url,
    this.isOfficial = false,
  });

  final WesternWatchOrderSourceKind kind;
  final String name;
  final String? author;
  final String? url;
  final bool isOfficial;
}

/// A selectable, already validated Trakt list.
final class WesternWatchOrderOption {
  const WesternWatchOrderOption({
    required this.key,
    required this.name,
    required this.score,
    required this.isOfficial,
    this.author,
    this.url,
  });

  factory WesternWatchOrderOption.fromCandidate(TraktListCandidate candidate) {
    return WesternWatchOrderOption(
      key: candidate.stableKey,
      name: candidate.name,
      author: candidate.author,
      url: candidate.sourceUrl,
      score: candidate.score,
      isOfficial: candidate.isOfficial,
    );
  }

  final String key;
  final String name;
  final String? author;
  final String? url;
  final double score;
  final bool isOfficial;
}

/// A renderable row in a western watch-order hierarchy.
final class WesternWatchOrderItem {
  const WesternWatchOrderItem({
    required this.key,
    required this.title,
    required this.kind,
    required this.depth,
    required this.role,
    required this.searchTarget,
    required this.ids,
    this.image,
    this.sourceRank,
    this.year,
    this.seasonNumber,
    this.episodeNumber,
    this.episodeCount,
  });

  final String key;
  final String title;
  final WesternWatchOrderItemKind kind;

  /// Zero for a title, one for a season, and two for an episode.
  final int depth;
  final WesternWatchOrderItemRole role;
  final SearchTarget searchTarget;
  final TraktIds ids;
  final String? image;

  /// The list owner's rank, retained without release-date reordering.
  final int? sourceRank;
  final int? year;
  final int? seasonNumber;
  final int? episodeNumber;
  final int? episodeCount;

  WesternWatchOrderItem withRole(WesternWatchOrderItemRole value) {
    return WesternWatchOrderItem(
      key: key,
      title: title,
      kind: kind,
      depth: depth,
      role: value,
      searchTarget: searchTarget,
      ids: ids,
      image: image,
      sourceRank: sourceRank,
      year: year,
      seasonNumber: seasonNumber,
      episodeNumber: episodeNumber,
      episodeCount: episodeCount,
    );
  }
}

final class WesternWatchOrderPlan {
  const WesternWatchOrderPlan({
    required this.root,
    required this.source,
    required this.items,
    required this.options,
    this.selectedCandidateKey,
  });

  final TraktRootMedia root;
  final WesternWatchOrderSource source;
  final List<WesternWatchOrderItem> items;

  /// Every trusted list returned by Trakt, including the selected list.
  final List<WesternWatchOrderOption> options;
  final String? selectedCandidateKey;
}
