import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/tracker_library/tracker_section_screen.dart';
import 'package:mangayomi/modules/tracker_library/discover_sections.dart';
import 'package:mangayomi/modules/widgets/about_title_sheet.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/repositories/tracker_library_cache_repository.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/mangaupdates_discovery.dart';
import 'package:mangayomi/services/discovery/recommendation.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:shiori/shiori.dart';

/// [DiscoverView] on a page of its own.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _view = GlobalKey<DiscoverViewState>();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.discover),
      actions: [
        IconButton(
          tooltip: context.l10n.refresh,
          onPressed: () => _view.currentState?.refresh(),
          icon: Icon(
            Symbols.refresh_rounded,
            color: context.shiori.color.fgMuted,
          ),
        ),
      ],
    ),
    body: DiscoverView(key: _view),
  );
}

/// The public lists, on a page of their own or inside another.
class DiscoverView extends ConsumerStatefulWidget {
  const DiscoverView({super.key, this.itemType});

  /// The kind the page around it has picked; without one the view asks.
  final ItemType? itemType;

  @override
  ConsumerState<DiscoverView> createState() => DiscoverViewState();
}

class DiscoverViewState extends ConsumerState<DiscoverView> {
  int _revision = 0;
  late ItemType _itemType;

  /// The kind picked here; the one remembered for trackers knows no novels.
  ItemType? _picked;

  Future<void> refresh() async {
    ServiceAvailability.forget();
    await trackerLibraryCacheRepository.expire(discoverCachePrefix(_itemType));
    if (mounted) setState(() => _revision++);
  }

  Future<void> _find(
    BuildContext context,
    TrackSearch track,
    ItemType itemType,
  ) async {
    if (track.syncId == mangaUpdatesSyncId) {
      return _findNovel(context, track);
    }
    final score = track.score ?? 0;
    final search = await showAboutTitleSheet(
      context,
      title: track.title ?? '',
      cover: track.coverUrl,
      facts: (
        year: null,
        // AniList's own figure, which the shelf kept out of ten.
        rating: score <= 0 ? null : '${(score * 10).round()}%',
        genres: const [],
        description: null,
      ),
      more: _factsOf(track.mediaId, itemType),
    );
    if (search && context.mounted) {
      await context.push('/findTracked', extra: (track, itemType));
    }
  }

  /// A title of MangaUpdates, which no tracker goes by: searched under its
  /// names, linked to nothing.
  Future<void> _findNovel(BuildContext context, TrackSearch track) async {
    final asked = fetchNovel(track.mediaId!);
    final names = asked.then(
      (media) => TitleNames(english: media.english, native: media.native),
    );
    // A search never opened leaves a failure unread.
    names.ignore();
    final score = track.score ?? 0;
    final rating = score <= 0 ? null : '${score.toStringAsFixed(1)}/10';
    final search = await showAboutTitleSheet(
      context,
      title: track.title ?? '',
      cover: track.coverUrl,
      facts: (
        year: int.tryParse(track.startDate ?? ''),
        rating: rating,
        genres: track.genres ?? const [],
        description: track.summary,
      ),
      // What the list said stays where this fails.
      more: asked.then<TitleFacts?>(
        (media) => (
          year: media.startYear,
          rating: rating,
          genres: media.genres,
          description: media.description,
        ),
        onError: (Object e, StackTrace stack) {
          recordError(
            e,
            stack: stack,
            source: 'discover',
            level: LogLevel.warning,
          );
          return null;
        },
      ),
    );
    if (search && context.mounted) {
      await context.push(
        '/findTitle',
        extra: (
          SearchTarget(query: track.title ?? '', itemType: ItemType.novel),
          TitleNames(later: names),
        ),
      );
    }
  }

  /// Null leaves the sheet with what the shelf knows.
  Future<TitleFacts?> _factsOf(int? id, ItemType itemType) async {
    if (id == null) return null;
    try {
      final media = await fetchMedia(id);
      return media == null
          ? null
          : titleFactsOf(
              RecommendationResult.fromDiscovery(media, itemType: itemType),
            );
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'discover', level: LogLevel.warning);
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asked = widget.itemType;
    var kinds = const <ItemType>[];
    if (asked != null) {
      _itemType = asked;
    } else {
      final manga = ref.watch(lastTrackerLibraryLocationStateProvider).$2;
      final hideItems = ref.watch(hideItemsStateProvider);
      final animeOnly = ref.watch(animeOnlyTvModeProvider);
      kinds = [
        if (!hideItems.contains("/AnimeLibrary")) ItemType.anime,
        if (!animeOnly && !hideItems.contains("/MangaLibrary")) ItemType.manga,
        if (!animeOnly && !hideItems.contains("/NovelLibrary")) ItemType.novel,
      ];
      final remembered = manga ? ItemType.manga : ItemType.anime;
      _itemType = kinds.contains(_picked)
          ? _picked!
          : kinds.contains(remembered)
          ? remembered
          : kinds.firstOrNull ?? ItemType.anime;
    }
    final itemType = _itemType;
    return Column(
      children: [
        if (kinds.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s16,
              vertical: ShioriSpace.s4,
            ),
            child: ShioriSegmentedControl<ItemType>(
              segments: [
                for (final type in kinds)
                  ShioriSegment(value: type, label: type.localized(l10n)),
              ],
              selected: itemType,
              onSelected: (type) {
                setState(() => _picked = type);
                if (type == ItemType.novel) return;
                final (tracker, _) = ref.read(
                  lastTrackerLibraryLocationStateProvider,
                );
                ref.read(lastTrackerLibraryLocationStateProvider.notifier).set((
                  tracker,
                  type == ItemType.manga,
                ));
              },
            ),
          ),
        Expanded(
          child: TrackerShelves(
            sections: buildDiscoverSections(
              itemType: itemType,
              adult: ref.watch(showNSFWStateProvider),
              find: (context, track) => _find(context, track, itemType),
            ),
            onRefresh: refresh,
            keyPrefix: '$_revision-discover-${itemType.name}',
          ),
        ),
      ],
    );
  }
}
