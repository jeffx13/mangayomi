import 'dart:math';

import 'package:collection/collection.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/modules/title/mark_read_offer.dart';
import 'package:mangayomi/modules/title/widgets/tracker_facts.dart';
import 'package:mangayomi/modules/title/widgets/tracker_pickers.dart';
import 'package:mangayomi/modules/title/widgets/tracker_search_widget.dart';
import 'package:mangayomi/modules/title/widgets/tracker_widget.dart';
import 'package:mangayomi/modules/settings/track/widgets/track_listile.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/show_info.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// [entries] are the signed-in trackers.
void openTrackingMenu({
  required BuildContext context,
  required Manga manga,
  required List<TrackPreference> entries,
}) {
  final linked = {
    for (final row in trackRepository.getAllByMangaId(manga.id)) row.syncId,
  };
  final offered = [
    for (final entry in entries)
      if (linked.contains(entry.syncId) ||
          tracksKind(entry.syncId!, manga.itemType))
        entry,
  ];
  if (offered.isEmpty) {
    context.push('/track');
    return;
  }
  showShioriSheet<void>(
    context,
    title: context.l10n.tracking,
    scrollable: false,
    builder: (_) => _TrackingList(manga: manga, entries: offered),
  );
}

class _TrackingList extends ConsumerStatefulWidget {
  const _TrackingList({required this.manga, required this.entries});

  final Manga manga;
  final List<TrackPreference> entries;

  @override
  ConsumerState<_TrackingList> createState() => _TrackingListState();
}

class _TrackingListState extends ConsumerState<_TrackingList> {
  late final _rows = trackRepository.watchByMangaId(widget.manga.id!);

  /// The one look at each tracker's list for the seasons of a show.
  final _looked = <int, Future<void>>{};

  @override
  void initState() {
    super.initState();
    final seasons = TitleSeasons.of(_title);
    final sync = ref.read(trackerSyncProvider.notifier);
    for (final entry in widget.entries) {
      final rows = [
        for (final row in trackRepository.getAllByMangaId(widget.manga.id))
          if (row.syncId == entry.syncId && seasons.listedFor(row) != null) row,
      ];
      // After this frame, so no provider changes during the build.
      if (rows.isNotEmpty) {
        _looked[entry.syncId!] = Future(() => sync.lookAll(rows))..ignore();
      }
    }
    final online = [
      for (final entry in widget.entries)
        if (entry.syncId != TrackerProviders.local.syncId) entry.syncId!,
    ];
    // One account and nothing linked yet: there is nothing else to choose.
    if (online.length == 1 &&
        trackRepository.getAllByMangaId(widget.manga.id).isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) pickEntry(context, widget.manga, online.single);
      });
    }
  }

  /// As it is stored by now: linking all seasons writes them to it.
  Manga get _title =>
      mangaRepository.findById(widget.manga.id!) ?? widget.manga;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _rows,
      initialData: trackRepository.getAllByMangaId(widget.manga.id),
      builder: (context, snapshot) {
        final rows = snapshot.data!
          ..sort((a, b) => (a.season ?? 0).compareTo(b.season ?? 0));
        final cards = <Widget>[];
        final manga = _title;
        final seasons = TitleSeasons.of(manga);
        for (final entry in widget.entries) {
          final own = [
            for (final row in rows)
              if (row.syncId == entry.syncId) row,
          ];
          final lined = [
            for (final row in own)
              if (seasons.listedFor(row) != null) row,
          ];
          if (lined.isNotEmpty) {
            cards.add(
              _SeasonCards(
                key: ValueKey('seasons ${entry.syncId}'),
                manga: manga,
                seasons: seasons,
                rows: lined,
                looked: _looked[entry.syncId],
              ),
            );
            continue;
          }
          // Without the plain link there is still one to add.
          if (own.every((row) => row.season != null)) {
            cards.add(
              TrackListile(
                text: context.l10n.add_tracker,
                onTap: () => pickEntry(context, widget.manga, entry.syncId!),
                id: entry.syncId!,
                entries: const [],
              ),
            );
          }
          final unlinked = own.any(countsAllSeasons)
              ? const <int>[]
              : seasons.all
                    .skip(1)
                    .where((season) => own.every((row) => row.season != season))
                    .toList();
          for (final row in own) {
            cards.add(
              TrackerWidget(
                key: ValueKey(row.id),
                mangaId: widget.manga.id!,
                syncId: row.syncId!,
                trackRes: row,
                itemType: widget.manga.itemType,
                season:
                    row.season ??
                    (countsAllSeasons(row) ? null : seasons.all.firstOrNull),
                unlinkedSeason: unlinked.firstOrNull,
                begins: _begins(context, manga, seasons, row),
                onLinkAll: _isShort(manga, seasons, row)
                    ? () => pickEntry(
                        context,
                        manga,
                        row.syncId!,
                        current: row,
                        allSeasons: true,
                      )
                    : null,
              ),
            );
          }
        }
        return ListView.separated(
          // So the last tracker is not behind the system navigation bar.
          padding: EdgeInsets.fromLTRB(
            ShioriSpace.s8,
            0,
            ShioriSpace.s8,
            ShioriSpace.s8 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          primary: false,
          shrinkWrap: true,
          itemCount: cards.length,
          itemBuilder: (_, index) => cards[index],
          separatorBuilder: (_, _) => const SizedBox(height: ShioriSpace.s8),
        );
      },
    );
  }
}

/// The card of the season one is in, and the other seasons behind a line.
class _SeasonCards extends StatefulWidget {
  const _SeasonCards({
    super.key,
    required this.manga,
    required this.seasons,
    required this.rows,
    required this.looked,
  });

  final Manga manga;
  final TitleSeasons seasons;

  /// The linked seasons of one tracker.
  final List<Track> rows;

  /// Null where they were linked here: each card then looks by itself.
  final Future<void>? looked;

  @override
  State<_SeasonCards> createState() => _SeasonCardsState();
}

class _SeasonCardsState extends State<_SeasonCards> {
  bool _open = false;

  List<ListedSeason> get _listed => widget.seasons.listed;

  int _placeOf(Track row) => _listed.indexOf(widget.seasons.listedFor(row)!);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = widget.rows.sortedBy<num>(_placeOf);
    final now = widget.seasons.placeNow;
    final current =
        rows.lastWhereOrNull((row) => _placeOf(row) <= now) ?? rows.first;
    final at = _placeOf(current);
    final others = rows
        .where((row) => row != current)
        .sortedBy<num>(
          (row) =>
              (_placeOf(row) - at).abs() * 2 + (_placeOf(row) > at ? 1 : 0),
        );
    final count = others.every((row) => _placeOf(row) < at)
        ? l10n.tracker_earlier_seasons
        : others.every((row) => _placeOf(row) > at)
        ? l10n.tracker_later_seasons
        : l10n.tracker_other_seasons;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SeasonCard(
          key: ValueKey(current.id),
          manga: widget.manga,
          seasons: widget.seasons,
          row: current,
          looked: widget.looked,
        ),
        if (others.isNotEmpty)
          ShioriSettingRow(
            title: count(others.length),
            arrow: false,
            trailing: Icon(
              _open ? Symbols.expand_less_rounded : Symbols.expand_more_rounded,
            ),
            onTap: () => setState(() => _open = !_open),
          ),
        if (_open)
          FutureBuilder(
            future: widget.looked,
            builder: (context, look) => Column(
              children: [
                for (final row in others)
                  ShioriSettingRow(
                    key: ValueKey(row.id),
                    title: seasonLabel(l10n, _listed[_placeOf(row)]),
                    subtitle: _range(l10n, _listed, _placeOf(row)),
                    value: row.onList
                        ? getTrackStatus(
                            toTrackStatus(
                              row.status,
                              widget.manga.itemType,
                              row.syncId!,
                            ),
                            context,
                          )
                        : widget.looked != null &&
                              look.connectionState != ConnectionState.done
                        ? l10n.tracker_checking
                        : look.hasError
                        ? l10n.tracker_check_failed
                        : l10n.tracker_not_on_list,
                    arrow: false,
                    onTap: () => _openCard(row),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _openCard(Track season) {
    final manga = widget.manga;
    final rows = trackRepository.watchByMangaId(manga.id!);
    return showShioriSheet<void>(
      context,
      title: context.l10n.tracking,
      builder: (_) => StreamBuilder(
        stream: rows,
        initialData: trackRepository.getAllByMangaId(manga.id),
        builder: (context, snapshot) {
          // Another entry picked for it has a row of its own.
          final row = snapshot.data!.firstWhereOrNull(
            (r) => r.syncId == season.syncId && r.season == season.season,
          );
          final title = mangaRepository.findById(manga.id!) ?? manga;
          final seasons = TitleSeasons.of(title);
          if (row == null || seasons.listedFor(row) == null) {
            final sheet = ModalRoute.of(context)!;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (sheet.isActive) sheet.navigator!.removeRoute(sheet);
            });
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.all(ShioriSpace.s8),
            child: _SeasonCard(
              key: ValueKey(row.id),
              manga: title,
              seasons: seasons,
              row: row,
              looked: widget.looked,
            ),
          );
        },
      ),
    );
  }
}

class _SeasonCard extends StatelessWidget {
  const _SeasonCard({
    super.key,
    required this.manga,
    required this.seasons,
    required this.row,
    required this.looked,
  });

  final Manga manga;
  final TitleSeasons seasons;
  final Track row;
  final Future<void>? looked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final listed = seasons.listed;
    final place = listed.indexOf(seasons.listedFor(row)!);
    final watched = seasons.watched;
    final tracker = trackInfos(row.syncId!).$2;
    return TrackerWidget(
      mangaId: manga.id!,
      syncId: row.syncId!,
      trackRes: row,
      itemType: manga.itemType,
      headline: listed.length > 1
          ? '$tracker · ${seasonLabel(l10n, listed[place])}'
          : tracker,
      line: watched > 0 && listed.placeOf(watched) == place
          ? l10n.tracker_your_number(
              watched,
              watched - listed[place].begins + 1,
            )
          : _range(l10n, listed, place),
      looked: looked,
      allSeasons: true,
      begins: _begins(context, manga, seasons, row),
    );
  }
}

String _range(AppLocalizations l10n, List<ListedSeason> seasons, int place) {
  final begins = seasons[place].begins;
  final end = seasons.endOf(place);
  return end == null
      ? l10n.tracker_begins_at(begins)
      : l10n.tracker_episode_range(begins, end);
}

/// Whether entries of the tracker [syncId] can be seasons the episodes of
/// [manga] count through.
bool _countsOn(Manga manga, TitleSeasons seasons, int? syncId) =>
    manga.itemType == ItemType.anime &&
    (syncId == TrackerProviders.anilist.syncId ||
        syncId == TrackerProviders.myAnimeList.syncId) &&
    seasons.all.isEmpty &&
    seasons.here.isNotEmpty;

/// Whether [row] is one entry, shorter than what is here, linked by itself.
bool _isShort(Manga manga, TitleSeasons seasons, Track row) {
  final total = row.totalChapter ?? 0;
  return _countsOn(manga, seasons, row.syncId) &&
      seasons.listedFor(row) == null &&
      total > 0 &&
      total < seasons.here.reduce(max);
}

({int episode, VoidCallback pick})? _begins(
  BuildContext context,
  Manga manga,
  TitleSeasons seasons,
  Track row,
) {
  final season = seasons.listedFor(row);
  if (!_countsOn(manga, seasons, row.syncId) ||
      row.mediaId == null ||
      season == null && (row.season != null || seasons.listed.isNotEmpty)) {
    return null;
  }
  return (
    episode: season?.begins ?? 1,
    pick: () => _pickBegins(context, manga, row),
  );
}

/// Asks which of the episodes here the entry of [row] begins at, and keeps it.
Future<void> _pickBegins(BuildContext context, Manga manga, Track row) async {
  final sync = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(trackerSyncProvider.notifier);
  final title = mangaRepository.findById(manga.id!) ?? manga;
  final seasons = TitleSeasons.of(title);
  final rows = trackRepository.getAllByMangaId(manga.id);
  int? linked(TrackerProviders tracker) => rows
      .firstWhereOrNull((r) => r.syncId == tracker.syncId && r.season == null)
      ?.mediaId;
  final listed = seasons.listed.isNotEmpty
      ? seasons.listed
      : [
          ListedSeason(
            aniListId: linked(TrackerProviders.anilist),
            malId: linked(TrackerProviders.myAnimeList),
            name: title.name ?? '',
            begins: 1,
            episodes: (row.totalChapter ?? 0) > 0 ? row.totalChapter : null,
          ),
        ];
  final place = listed.indexWhere((s) => s.isEntry(row.syncId, row.mediaId));
  if (place < 0) return;
  final picked = await pickEpisode(
    context,
    selected: listed[place].begins,
    first: place == 0 ? 1 : listed[place - 1].begins + 1,
    last: max(seasons.here.reduce(max), listed[place].begins),
  );
  if (picked == null) return;
  final moved = listed.beginningAt(place, picked);
  try {
    for (final tracker in [
      TrackerProviders.anilist,
      TrackerProviders.myAnimeList,
    ]) {
      // A link of its own to something else stays as it is.
      if (rows.any(
        (r) =>
            r.syncId == tracker.syncId &&
            listed.any((s) => s.isEntry(r.syncId, r.mediaId)),
      )) {
        await sync.linkSeasons(title, moved, tracker.syncId);
      }
    }
  } catch (e, stack) {
    toastError(e, stack: stack, source: 'tracker seasons');
  }
}

/// The linking goes on where the sheet that asked is closed meanwhile.
/// [allSeasons] offers those of the show that [current] is one entry of.
Future<void> pickEntry(
  BuildContext context,
  Manga manga,
  int syncId, {
  Track? current,
  bool allSeasons = false,
}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final sync = container.read(trackerSyncProvider.notifier);
  try {
    if (syncId == TrackerProviders.local.syncId) {
      await sync.trackLocally(manga);
      return;
    }
    // A source's name often finds nothing on a tracker.
    final show = current == null ? await _foundShow(manga) : null;
    if (!context.mounted) return;
    var sure = false;
    ({List<ListedSeason> seasons, int watched})? all;
    final title = mangaRepository.findById(manga.id!) ?? manga;
    // A season's card changes that season's entry alone.
    final changed = current == null
        ? null
        : TitleSeasons.of(title).listedFor(current);
    final picked = await trackersSearchDraggableMenu(
      context,
      itemType: manga.itemType,
      track:
          (current?.copy()?..title ??= manga.name) ??
          Track(
            status: TrackStatus.planToRead,
            syncId: syncId,
            title: show?.title ?? manga.name!,
          ),
      fallback: show == null ? null : manga.name,
      firstId: syncId == TrackerProviders.myAnimeList.syncId
          ? show?.malId
          : syncId == TrackerProviders.anilist.syncId
          ? show?.aniListId
          : null,
      onSure: current == null ? () => sure = true : null,
      manga: changed == null ? title : null,
      onAll: (seasons, watched) => all = (seasons: seasons, watched: watched),
      entry: allSeasons
          ? TrackSearch(
              syncId: syncId,
              mediaId: current!.mediaId,
              title: current.title ?? manga.name,
              totalChapter: current.totalChapter,
              trackingUrl: current.trackingUrl,
            )
          : null,
    );
    if (picked == null) return;
    if (changed != null) {
      await sync.linkSeasons(title, [
        for (final season in title.listedSeasons)
          season.isEntry(syncId, changed.idOn(syncId))
              ? season.withEntry(syncId, picked.mediaId!, picked.totalChapter)
              : season,
      ], syncId);
      return;
    }
    if (all case final all?) {
      await _linkAll(container, title, all, syncId, andOther: sure);
      return;
    }
    final other = sure ? _sibling(picked, show, manga) : null;
    final linked = await sync.link(
      picked,
      manga.id!,
      manga.itemType,
      syncId,
      season: current?.season,
    );
    offerMarkingRead(container, manga, linked);
    if (other != null) {
      await sync.link(other, manga.id!, manga.itemType, other.syncId!);
    }
  } catch (e, stack) {
    toastError(e, stack: stack, source: 'tracker match');
  }
}

/// [andOther] also links them on the other of AniList and MyAnimeList, as a
/// sure match links its sibling.
Future<void> _linkAll(
  ProviderContainer container,
  Manga manga,
  ({List<ListedSeason> seasons, int watched}) all,
  int syncId, {
  bool andOther = false,
}) async {
  final sync = container.read(trackerSyncProvider.notifier);
  final other = syncId == TrackerProviders.anilist.syncId
      ? TrackerProviders.myAnimeList.syncId
      : TrackerProviders.anilist.syncId;
  final both = andOther && _free(manga, [syncId, other]);
  await sync.linkSeasons(manga, all.seasons, syncId, watched: all.watched);
  final furthest = trackRepository
      .getBySyncIdAndMangaId(syncId, manga.id)
      .where((row) => (row.lastChapterRead ?? 0) > 0)
      .sortedBy<num>((row) => row.season ?? 0)
      .lastOrNull;
  if (furthest != null) {
    offerMarkingRead(
      container,
      mangaRepository.findById(manga.id!) ?? manga,
      furthest,
    );
  }
  if (both && all.seasons.any((season) => season.idOn(other) != null)) {
    await sync.linkSeasons(manga, all.seasons, other, watched: all.watched);
  }
}

/// Whether all of [syncIds] are signed in to and have nothing linked.
bool _free(Manga manga, List<int> syncIds) => syncIds.every(
  (id) =>
      trackRepository.findPreferenceBySyncId(id) != null &&
      trackRepository.getBySyncIdAndMangaId(id, manga.id).isEmpty,
);

typedef _Show = ({String title, int? malId, int? aniListId});

Future<_Show?> _foundShow(Manga manga) async {
  if (!hasWebShow(manga)) return null;
  if (airingStore.pickOf(manga.id!) case final pick?) {
    return (title: pick.title, malId: pick.malId, aniListId: null);
  }
  final info = await showInfoStore.load(manga);
  final title = info?.showTitle;
  return title == null
      ? null
      : (title: title, malId: info?.malId, aniListId: info?.aniListId);
}

/// Only where both are signed in to and neither is linked.
TrackSearch? _sibling(TrackSearch picked, _Show? show, Manga manga) {
  final mal = TrackerProviders.myAnimeList.syncId;
  final aniList = TrackerProviders.anilist.syncId;
  final (other, mediaId) = picked.syncId == aniList
      ? (
          mal,
          picked.malId ??
              (show?.aniListId == picked.mediaId ? show?.malId : null),
        )
      : (
          aniList,
          picked.syncId == mal && show?.malId == picked.mediaId
              ? show?.aniListId
              : null,
        );
  if (mediaId == null || !_free(manga, [mal, aniList])) {
    return null;
  }
  return TrackSearch(
    syncId: other,
    mediaId: mediaId,
    title: picked.title,
    totalChapter: picked.totalChapter,
    trackingUrl: entryUrl(other, mediaId, manga.itemType),
  );
}
