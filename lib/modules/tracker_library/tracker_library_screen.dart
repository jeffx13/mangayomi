import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/modules/widgets/search_in_bar.dart';
import 'package:mangayomi/modules/widgets/tracker_logo.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/modules/tracker_library/tracker_library_title.dart';
import 'package:mangayomi/modules/tracker_library/tracker_section_screen.dart';
import 'package:mangayomi/modules/tracker_library/tracker_sections_builder.dart';
import 'package:mangayomi/modules/tracker_library/tracker_switch_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/tracker_library_cache_repository.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:shiori/shiori.dart';

export 'package:mangayomi/models/track.dart' show TrackerProviders;

/// What the signed-in trackers list.
class TrackerLibraryScreen extends ConsumerStatefulWidget {
  const TrackerLibraryScreen({super.key});

  @override
  ConsumerState<TrackerLibraryScreen> createState() =>
      _TrackerLibraryScreenState();
}

class _TrackerLibraryScreenState extends ConsumerState<TrackerLibraryScreen> {
  late final _textEditingController = TextEditingController();
  late String _query = "";
  late bool _isSearch = false;
  List<TrackPreference> _preferences = [];
  int _revision = 0;
  final _trackers = trackRepository.watchAllWithSyncId();

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _trackers,
    initialData: trackRepository.getAllPreferences(),
    builder: (context, snapshot) {
      _preferences = snapshot.data!;
      return _page(context);
    },
  );

  Widget _page(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final lastLocation = ref.watch(lastTrackerLibraryLocationStateProvider);
    final hideItems = ref.watch(hideItemsStateProvider);
    final animeOnly = ref.watch(animeOnlyTvModeProvider);
    final showManga = !animeOnly && !hideItems.contains("/MangaLibrary");
    final showAnime = !hideItems.contains("/AnimeLibrary");

    final connected = _preferences.map((p) => p.syncId).toSet();
    final accounts = [
      for (final tracker in TrackerProviders.values)
        if (connected.contains(tracker.syncId)) tracker,
    ];
    if (accounts.isEmpty) return _signedOut(context);
    // The one looked at last, while it can show a kind of the tabs.
    bool showsNothing(TrackerProviders tracker) =>
        !showAnime &&
        showManga &&
        (tracker == TrackerProviders.simkl ||
            tracker == TrackerProviders.trakt);
    final usable = accounts.where((t) => !showsNothing(t));
    final trackerProvider =
        usable.firstWhereOrNull((t) => t.syncId == lastLocation.$1) ??
        usable.firstOrNull ??
        accounts.first;
    final isSimklOrTrakt =
        trackerProvider.syncId == TrackerProviders.simkl.syncId ||
        trackerProvider.syncId == TrackerProviders.trakt.syncId;
    final itemType = isSimklOrTrakt
        ? ItemType.anime
        : !showManga && showAnime
        ? ItemType.anime
        : showManga && !showAnime
        ? ItemType.manga
        : (lastLocation.$2 ? ItemType.manga : ItemType.anime);

    final sections = buildTrackerSections(
      context: context,
      ref: ref,
      trackerProvider: trackerProvider,
      itemType: itemType,
      searchQuery: _isSearch ? _query : null,
    );

    final page = Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: TrackerLibraryTitle(
          syncId: trackerProvider.syncId,
          kind: isSimklOrTrakt ? null : itemType.localized(l10n),
        ),
        leading: !_isSearch ? null : Container(),
        actions: [
          _isSearch
              ? SearchInBar(
                  onSubmitted: (submit) => setState(() => _query = submit),
                  onCleared: () => setState(() => _query = ""),
                  onBack: () {
                    setState(() {
                      _isSearch = false;
                      _query = "";
                      _textEditingController.clear();
                    });
                  },
                  controller: _textEditingController,
                )
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).searchFieldLabel,
                  splashRadius: 20,
                  onPressed: () {
                    setState(() {
                      _isSearch = true;
                    });
                  },
                  icon: Icon(
                    Symbols.search_rounded,
                    fill: 1,
                    color: context.shiori.color.fgMuted,
                  ),
                ),
          IconButton(
            tooltip: context.l10n.refresh,
            splashRadius: 20,
            onPressed: () async => await _resetData(trackerProvider, itemType),
            icon: Icon(
              Symbols.refresh_rounded,
              color: context.shiori.color.fgMuted,
            ),
          ),
          IconButton(
            tooltip: l10n.switch_tracker,
            splashRadius: 20,
            onPressed: () {
              showTrackerSwitchProviderDialog(
                context,
                ref,
                preferences: _preferences,
                l10n: l10n,
              );
            },
            icon: TrackerLogo(syncId: trackerProvider.syncId, size: 24),
          ),
          // The logo fills its square to the edge, unlike an icon.
          const SizedBox(width: ShioriSpace.s4),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s4),
        child: TrackerShelves(
          sections: sections,
          onRefresh: () => _resetData(trackerProvider, itemType),
          keyPrefix: '$_revision-${trackerProvider.syncId}-${itemType.name}',
          query: _query,
        ),
      ),
    );
    return PageKeys(
      find: () => setState(() => _isSearch = true),
      close: () {
        if (!_isSearch) return false;
        setState(() {
          _isSearch = false;
          _query = "";
          _textEditingController.clear();
        });
        return true;
      },
      child: page,
    );
  }

  Widget _signedOut(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tracking)),
      body: ShioriEmptyState(
        // As the page of trackers shows the same.
        mood: ShioriMood.asleep,
        title: l10n.no_tracker_connected,
        message: l10n.no_tracker_connected_message,
        actionLabel: l10n.login,
        onAction: () => context.push('/track'),
      ),
    );
  }

  Future<void> _resetData(
    TrackerProviders trackerProvider,
    ItemType itemType,
  ) async {
    ServiceAvailability.forget();
    final temp = Track(
      syncId: trackerProvider.syncId,
      status: TrackStatus.completed,
    );
    await ref
        .read(
          trackStateProvider(
            track: temp,
            itemType: null,
            widgetRef: ref,
          ).notifier,
        )
        .checkRefresh();
    await trackerLibraryCacheRepository.expire(
      "${trackerProvider.syncId}-${itemType.name}-",
    );
    if (mounted) setState(() => _revision++);
  }
}
