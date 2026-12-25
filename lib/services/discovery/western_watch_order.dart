import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/media_lookup_context.dart';
import 'package:mangayomi/services/discovery/trakt_discovery.dart';
import 'package:mangayomi/services/discovery/trakt_models.dart';
import 'package:mangayomi/services/discovery/western_watch_order_plan.dart';
import 'package:mangayomi/services/discovery/western_watch_order_rows.dart';

/// Similar titles are never used: likeness is no viewing order.
final class WesternWatchOrderPlanner {
  WesternWatchOrderPlanner({
    TraktDiscovery? discovery,
    this.maxRenderedItems = 80,
  }) : _discovery = discovery ?? TraktDiscovery();

  final TraktDiscovery _discovery;
  final int maxRenderedItems;
  static const _maxLists = 5;
  final Map<String, Future<List<TraktListCandidate>>> _candidateCache = {};
  final Map<String, Future<List<TraktSeason>>> _seasonCache = {};

  Future<WesternWatchOrderPlan?> build(
    MediaLookupContext context, {
    String? selectedCandidateKey,
    TraktRootMedia? resolvedRoot,
  }) async {
    final type = _rootType(context.kind);
    if (type == null || maxRenderedItems <= 0) return null;

    final root = resolvedRoot ?? await _resolveRoot(context, type);
    if (root == null) return null;
    if (root.type != type) return null;

    final candidates = await _loadCandidates(root);
    if (candidates.isNotEmpty) {
      final selected = candidates.firstWhere(
        (candidate) => candidate.stableKey == selectedCandidateKey,
        orElse: () => candidates.first,
      );
      final items = await _buildListItems(
        selected.items,
        root: root,
        itemType: context.itemType,
      );
      if (items.isNotEmpty) {
        return WesternWatchOrderPlan(
          root: root,
          source: WesternWatchOrderSource(
            kind: WesternWatchOrderSourceKind.publicList,
            name: selected.name,
            author: selected.author,
            url: selected.sourceUrl,
            isOfficial: selected.isOfficial,
          ),
          items: items,
          options: List.unmodifiable(
            candidates.map(WesternWatchOrderOption.fromCandidate),
          ),
          selectedCandidateKey: selected.stableKey,
        );
      }
    }

    if (root.type != TraktMediaType.show) return null;
    return _buildShowFallback(root, context.itemType);
  }

  Future<List<TraktListCandidate>> _loadCandidates(TraktRootMedia root) {
    final key = root.stableKey;
    final cached = _candidateCache[key];
    if (cached != null) return cached;

    final request = () async {
      try {
        final candidates = (await _discovery.findWatchOrderLists(
          root,
          limit: _maxLists,
        )).toList()..sort(compareTraktListCandidates);
        return List<TraktListCandidate>.unmodifiable(candidates);
      } catch (_) {
        _candidateCache.remove(key);
        rethrow;
      }
    }();
    _candidateCache[key] = request;
    return request;
  }

  Future<TraktRootMedia?> _resolveRoot(
    MediaLookupContext context,
    TraktMediaType type,
  ) async {
    if (context.tmdbId case final int tmdbId when tmdbId > 0) {
      final exact = await _discovery.resolveByTmdbId(
        tmdbId: tmdbId,
        type: type,
      );
      if (exact != null) return exact;
    }
    if (context.traktId case final int traktId when traktId > 0) {
      final exact = await _discovery.resolveByTraktId(
        traktId: traktId,
        type: type,
      );
      if (exact != null) return exact;
    }
    return _discovery.resolveByTitle(
      title: context.title,
      year: context.year,
      type: type,
    );
  }

  Future<List<WesternWatchOrderItem>> _buildListItems(
    List<TraktListItem> sourceItems, {
    required TraktRootMedia root,
    required ItemType itemType,
  }) async {
    final sorted = sourceItems.indexed.toList()
      ..sort((a, b) {
        final byRank = a.$2.rank.compareTo(b.$2.rank);
        return byRank == 0 ? a.$1.compareTo(b.$1) : byRank;
      });
    final explicitChildren = <String>{
      for (final entry in sorted)
        if (entry.$2.parentShow case final TraktRootMedia show) show.stableKey,
    };
    final rows = <WesternWatchOrderItem>[];
    final expansions = <String, ({TraktRootMedia show, int? sourceRank})>{};
    String? activeShowKey;
    int? activeSeasonNumber;

    for (final entry in sorted) {
      final item = entry.$2;
      switch (item.type) {
        case TraktMediaType.movie:
          final media = item.media;
          if (media == null) continue;
          rows.add(
            titleRow(
              media,
              itemType,
              sourceRank: item.rank,
              keySuffix: 'item:${entry.$1}',
            ),
          );
          activeShowKey = null;
          activeSeasonNumber = null;
        case TraktMediaType.show:
          final media = item.media;
          if (media == null) continue;
          final row = titleRow(
            media,
            itemType,
            sourceRank: item.rank,
            keySuffix: 'item:${entry.$1}',
          );
          rows.add(row);
          activeShowKey = media.stableKey;
          activeSeasonNumber = null;
          if (explicitChildren.contains(activeShowKey)) continue;
          expansions[row.key] = (show: media, sourceRank: item.rank);
        case TraktMediaType.season:
          final parent = item.parentShow;
          final number = item.seasonNumber;
          if (parent == null || number == null) continue;
          final parentKey = parent.stableKey;
          if (activeShowKey != parentKey) {
            rows.add(
              titleRow(
                parent,
                itemType,
                sourceRank: item.rank,
                keySuffix: 'group:${entry.$1}',
              ),
            );
            activeShowKey = parentKey;
          }
          activeSeasonNumber = number;
          rows.add(explicitSeasonRow(item, parent: parent, itemType: itemType));
        case TraktMediaType.episode:
          final parent = item.parentShow;
          final seasonNumber = item.seasonNumber;
          final episodeNumber = item.episodeNumber;
          if (parent == null || seasonNumber == null || episodeNumber == null) {
            continue;
          }
          final parentKey = parent.stableKey;
          if (activeShowKey != parentKey) {
            rows.add(
              titleRow(
                parent,
                itemType,
                sourceRank: item.rank,
                keySuffix: 'group:${entry.$1}',
              ),
            );
            activeShowKey = parentKey;
            activeSeasonNumber = null;
          }
          if (activeSeasonNumber != seasonNumber) {
            rows.add(
              syntheticSeasonRow(
                parent,
                seasonNumber,
                itemType: itemType,
                sourceRank: item.rank,
                keySuffix: 'group:${entry.$1}',
              ),
            );
            activeSeasonNumber = seasonNumber;
          }
          rows.add(episodeRow(item, parent: parent, itemType: itemType));
      }
    }

    final capped = rootCenteredRows(
      assignTopLevelRoles(rows, root),
      maxRenderedItems,
    );
    if (capped.isEmpty) return const [];

    var remaining = maxRenderedItems - capped.length;
    if (remaining <= 0 || expansions.isEmpty) return capped;

    final currentIndex = capped.indexWhere(
      (row) => row.role == WesternWatchOrderItemRole.current,
    );
    final expansionKeys =
        expansions.keys
            .where((key) => capped.any((row) => row.key == key))
            .toList()
          ..sort((a, b) {
            final aIndex = capped.indexWhere((row) => row.key == a);
            final bIndex = capped.indexWhere((row) => row.key == b);
            final aCurrent =
                capped[aIndex].role == WesternWatchOrderItemRole.current;
            final bCurrent =
                capped[bIndex].role == WesternWatchOrderItemRole.current;
            if (aCurrent != bCurrent) return aCurrent ? -1 : 1;
            return (aIndex - currentIndex).abs().compareTo(
              (bIndex - currentIndex).abs(),
            );
          });
    final expanded = <String, List<WesternWatchOrderItem>>{};
    final loaded = await Future.wait([
      for (final key in expansionKeys) _loadSeasons(expansions[key]!.show),
    ]);
    for (final (i, key) in expansionKeys.indexed) {
      if (remaining <= 0) break;
      final expansion = expansions[key]!;
      final children = seasonRows(
        loaded[i],
        itemType: itemType,
        sourceRank: expansion.sourceRank,
        anchorKey: key,
      ).take(remaining).toList(growable: false);
      if (children.isEmpty) continue;
      expanded[key] = children;
      remaining -= children.length;
    }

    return List.unmodifiable([
      for (final row in capped) ...[row, ...?expanded[row.key]],
    ]);
  }

  Future<WesternWatchOrderPlan> _buildShowFallback(
    TraktRootMedia root,
    ItemType itemType,
  ) async {
    final rows = <WesternWatchOrderItem>[titleRow(root, itemType)];
    final seasons = await _loadSeasons(root);
    _appendSeasons(rows, seasons, itemType: itemType);
    return WesternWatchOrderPlan(
      root: root,
      source: WesternWatchOrderSource(
        kind: WesternWatchOrderSourceKind.showSeasons,
        name: '${root.title} seasons',
      ),
      items: assignTopLevelRoles(rows, root),
      options: const [],
    );
  }

  void _appendSeasons(
    List<WesternWatchOrderItem> rows,
    List<TraktSeason> seasons, {
    required ItemType itemType,
    int? sourceRank,
  }) {
    final available = maxRenderedItems - rows.length;
    if (available <= 0) return;
    for (final row in seasonRows(
      seasons,
      itemType: itemType,
      sourceRank: sourceRank,
      anchorKey: rows.first.key,
    ).take(available)) {
      if (rows.length >= maxRenderedItems) break;
      rows.add(row);
    }
  }

  Future<List<TraktSeason>> _loadSeasons(TraktRootMedia show) {
    final key = show.stableKey;
    final cached = _seasonCache[key];
    if (cached != null) return cached;

    final request = () async {
      try {
        return await _discovery.fetchSeasons(show);
      } catch (_) {
        _seasonCache.remove(key);
        rethrow;
      }
    }();
    _seasonCache[key] = request;
    return request;
  }
}

TraktMediaType? _rootType(MediaKind kind) {
  return switch (kind) {
    MediaKind.movie => TraktMediaType.movie,
    MediaKind.show => TraktMediaType.show,
    MediaKind.unknown || MediaKind.anime => null,
  };
}
