import 'dart:async';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/tracker_ids.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/after_undo.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/discovery/show_search.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/trackers/line_up.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shiori/shiori.dart' show ShioriToastAction, ShioriToastTone;
part 'tracker_links.g.dart';

@Riverpod(keepAlive: true)
TrackerLinks trackerLinks(Ref ref) => TrackerLinks(ref);

/// Makes the links nobody picked on a title's card: to the entry a title was
/// looked for from, and to a later season's entry.
class TrackerLinks {
  TrackerLinks(this._ref);

  final Ref _ref;

  TrackerSync get _sync => _ref.read(trackerSyncProvider.notifier);

  /// Titles looked for from a tracker's list, by their row: each is linked to
  /// its entry once it is added to the library.
  final _found = <int, TrackSearch>{};

  /// Lets an entry be searched for, where none was found by itself; set by the
  /// app, which has the screens.
  Future<TrackSearch?> Function(Track query, ItemType itemType)? askForEntry;

  void found(int mangaId, TrackSearch entry) => _found[mangaId] = entry;

  /// Links [manga] to the entry it was found from and offers to take it back.
  /// [added], [change] take over the add's message; [foundAs] is a folded row.
  /// [loaded] ends once a title just added has had its chapters asked for.
  Future<void> linkFound(
    Manga manga, {
    int? foundAs,
    String? added,
    ShioriToastAction? change,
    ShioriToastAction? Function(Track held)? offer,
    Future<void>? loaded,
  }) async {
    final entry = _found.remove(foundAs ?? manga.id);
    final syncId = entry?.syncId;
    final mangaId = manga.id!;
    if (entry == null ||
        syncId == null ||
        trackRepository.findPreferenceBySyncId(syncId) == null ||
        // What was picked here beats an entry the source's id linked.
        (trackRepository.findBySyncIdAndMangaId(syncId, mangaId)?.onList ??
            false)) {
      return;
    }
    try {
      final track = await _sync.link(entry, mangaId, manga.itemType, syncId);
      // Without its chapters there is nothing to offer to mark.
      if (track.onList && chapterRepository.countByMangaId(mangaId) == 0) {
        await loaded;
      }
      botToast(
        [
          ?added,
          localizedMessage(
            (l10n) => l10n.tracker_linked(trackInfos(syncId).$2),
          ),
        ].join('\n'),
        tone: ShioriToastTone.success,
        actions: [
          ShioriToastAction(
            localizedMessage((l10n) => l10n.tracker_unlink),
            () {
              final row = trackRepository.findBySyncIdAndMangaId(
                syncId,
                mangaId,
              );
              if (row != null) _sync.stopTracking(row);
            },
          ),
          if (track.onList) ?offer?.call(track),
          ?change,
        ],
      );
    } catch (e, stack) {
      toastError(
        e,
        stack: stack,
        source: 'tracker link',
        message: failureInWords(e),
      );
    }
  }

  /// Sends the [episode] just watched of [manga], which counts through several
  /// entries of each of the trackers [syncIds], to the one it is of: linked now
  /// where it was not yet. One gone on from is completed.
  Future<void> watched(
    Manga manga,
    Chapter episode,
    TitleSeasons seasons,
    Set<int> syncIds,
  ) async {
    final number = seasons.through(episode);
    if (number == null) return;
    var end = seasons.listed.endOf(seasons.listed.length - 1);
    // One lined up while it aired has no length yet; its link may by now.
    if (end == null) {
      final last = seasons.listed.last;
      for (final syncId in syncIds) {
        final total = trackRepository
            .getBySyncIdAndMangaId(syncId, manga.id)
            .firstWhereOrNull((row) => last.isEntry(syncId, row.mediaId))
            ?.totalChapter;
        if (total != null && total > 0) end = last.begins + total - 1;
      }
    }
    if (end != null && number > end) {
      // A block body: whenComplete would wait for the future remove returns.
      await (_linedUp[manga.id!] ??= _lineUpAgain(manga, seasons.listed.last)
          .whenComplete(() {
            _linedUp.remove(manga.id);
          }));
      seasons = TitleSeasons.of(mangaRepository.findById(manga.id!) ?? manga);
    }
    final listed = seasons.listed;
    final place = listed.placeOf(number);
    if (place < 0) return;
    for (final syncId in syncIds) {
      final now = listed[place];
      if (now.idOn(syncId) == null) continue;
      var rows = trackRepository.getBySyncIdAndMangaId(syncId, manga.id);
      Track? rowOf(ListedSeason season) =>
          rows.firstWhereOrNull((row) => season.isEntry(syncId, row.mediaId));
      if (rowOf(now) == null) {
        rows = await trackRepository.setLinks(manga.id!, syncId, [
          for (final (i, season) in listed.indexed)
            if (season.idOn(syncId) != null)
              rowOf(season) ?? seasonRow(manga, season, i, syncId),
        ]);
      }
      final to = (number - now.begins + 1).toInt();
      await _sync.advance(rowOf(now)!, manga.itemType, to: to);
      for (var before = 0; before < place; before++) {
        final row = rowOf(listed[before]);
        if (row == null ||
            !row.onList ||
            row.status != TrackStatus.watching ||
            !seasons.isWatched(before)) {
          continue;
        }
        await _sync.advance(row, manga.itemType, to: row.totalChapter ?? 0);
      }
    }
  }

  /// By title, as several episodes may be told of at once.
  final _linedUp = <int, Future<void>>{};

  /// Stores how the show of [manga], whose [last] season known is over, is
  /// listed by now.
  Future<void> _lineUpAgain(Manga manga, ListedSeason last) async {
    final tracker = last.aniListId != null
        ? TrackerProviders.anilist
        : last.malId != null
        ? TrackerProviders.myAnimeList
        : TrackerProviders.bangumi;
    try {
      final now = await lineUpTitle(
        manga,
        syncId: tracker.syncId,
        mediaId: last.idOn(tracker.syncId)!,
      );
      if (now.isNotEmpty) {
        await mangaRepository.setSeasons(
          manga.id!,
          now.keeping(manga.listedSeasons, tracker.syncId),
        );
      }
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'tracker', level: LogLevel.warning);
    }
  }

  /// Says once that [season] has an entry of its own on the trackers
  /// [syncIds], with a button that links it.
  void offerSeason(Manga manga, int season, List<int> syncIds) {
    final stored = mangaRepository.findById(manga.id!);
    if (_offering ||
        stored == null ||
        seasonAsked(stored.trackerIds, season) ||
        !_offered.add((manga.id!, season))) {
      return;
    }
    _offering = true;
    afterUndo(() => _offering = false);
    unawaited(
      mangaRepository.save(
        stored
          ..trackerIds = withSeasonAsked(stored.trackerIds, season)
          ..updatedAt = DateTime.now().millisecondsSinceEpoch,
      ),
    );
    botToast(
      localizedMessage(
        (l10n) =>
            l10n.tracker_season_entry(season, trackInfos(syncIds.first).$2),
      ),
      actions: [
        ShioriToastAction(
          localizedMessage((l10n) => l10n.tracker_link),
          () => unawaited(linkSeason(manga.id!, season, syncIds)),
        ),
      ],
    );
  }

  /// One message shows at a time: another season's waits for its next episode.
  bool _offering = false;

  /// Before the title's row says so: its write takes a moment.
  final _offered = <(int, int)>{};

  /// Finds the entry of [season] on each of [syncIds], or lets it be searched
  /// for, links it for that season and sends what is watched of it.
  Future<void> linkSeason(int mangaId, int season, List<int> syncIds) async {
    final manga = mangaRepository.findById(mangaId);
    if (manga == null) return;
    final name = '${manga.name} Season $season';
    DiscoveryMedia? show;
    try {
      show = await findShow(name);
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'tracker', level: LogLevel.warning);
    }
    for (final syncId in syncIds) {
      try {
        final query = Track(
          syncId: syncId,
          title: name,
          status: TrackStatus.planToWatch,
        );
        final id = switch (syncId) {
          1 => show?.idMal,
          2 => show?.source == DiscoveryService.anilist ? show?.id : null,
          _ => null,
        };
        var entry = id != null
            ? TrackSearch(
                syncId: syncId,
                mediaId: id,
                title: show!.title,
                totalChapter: show.episodes,
                trackingUrl: entryUrl(syncId, id, manga.itemType),
              )
            : null;
        if (entry == null && syncId > 2) {
          final results = await _ref
              .read(
                trackStateProvider(
                  track: query,
                  itemType: manga.itemType,
                  widgetRef: _ref,
                ).notifier,
              )
              .search(name);
          entry = results
              ?.where(
                (r) => [
                  ?r.title,
                  ...r.names,
                ].any((other) => showKey(other) == showKey(name)),
              )
              .firstOrNull;
        }
        entry ??= await askForEntry?.call(query, manga.itemType);
        if (entry == null) continue;
        final row = await _sync.link(
          entry,
          mangaId,
          manga.itemType,
          syncId,
          season: season,
        );
        await _sync.advance(
          row,
          manga.itemType,
          to: TitleSeasons.of(manga).readOn(row),
        );
      } catch (e, stack) {
        toastError(
          e,
          stack: stack,
          source: 'tracker season',
          message: failureInWords(e),
        );
      }
    }
  }
}
