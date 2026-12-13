import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/tracker_library_cache_repository.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/trackers/anilist.dart';
import 'package:mangayomi/services/trackers/base_tracker.dart';
import 'package:mangayomi/services/trackers/kitsu.dart';
import 'package:mangayomi/services/trackers/local_tracker.dart';
import 'package:mangayomi/services/trackers/myanimelist.dart';
import 'package:mangayomi/services/trackers/simkl.dart';
import 'package:mangayomi/services/trackers/tracker_response.dart';
import 'package:mangayomi/services/trackers/trakt_tv.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'track_state_providers.g.dart';

/// Sends what was read or watched to the trackers, on a Ref that lives as
/// long as the app. A tracker answers over the network, by when the reader or
/// player that asked may have closed: its Ref, which the answer used to be
/// written through, was gone by then (#1079).
///
/// A failed update is kept, with its progress, marked to be sent again
/// (Track.pendingSync), and reported once per run: it used to fail
/// silently.
@Riverpod(keepAlive: true)
class TrackerSync extends _$TrackerSync {
  @override
  void build() {}

  bool _told = false;
  final _inFlight = <(int?, int?), Future<void>>{};

  /// One update at a time per tracked entry, so a slow older update cannot
  /// land after, or be stored over, a newer one.
  Future<void> update(Track track, ItemType itemType) {
    final key = (track.syncId, track.mangaId);
    final run = (_inFlight[key] ?? Future<void>.value()).then(
      (_) => _send(track, itemType),
    );
    _inFlight[key] = run;
    return run.whenComplete(() {
      if (identical(_inFlight[key], run)) _inFlight.remove(key);
    });
  }

  Future<void> _send(Track track, ItemType itemType) async {
    // Progress only moves forward here, so a stored row ahead of this one
    // holds the newer state.
    final stored = trackRepository
        .getBySyncIdAndMangaId(track.syncId, track.mangaId)
        .firstOrNull;
    if (stored != null &&
        (stored.lastChapterRead ?? 0) > (track.lastChapterRead ?? 0)) {
      track = stored;
    }
    try {
      await ref
          .read(
            trackStateProvider(
              track: track,
              itemType: itemType,
              widgetRef: ref,
            ).notifier,
          )
          .updateManga();
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'tracker', level: LogLevel.warning);
      final syncId = track.syncId;
      if (syncId == null ||
          trackRepository.findPreferenceBySyncId(syncId) == null) {
        return;
      }
      // Permanently rejected (a deleted entry, an invalid request): report it,
      // and don't send it again at every launch.
      if (e is TrackerHttpException && e.isRefusal) {
        toastError(e, stack: stack, source: 'tracker');
        return;
      }
      ref
          .read(tracksProvider(syncId: syncId).notifier)
          .updateTrackManga(track..pendingSync = true, itemType);
      if (!_told) {
        _told = true;
        botToast(
          localizedMessage(
            (l10n) => l10n.tracker_update_pending(trackInfos(syncId).$2),
          ),
          second: 5,
        );
      }
    } finally {
      if (track.syncId != null) {
        await trackerLibraryCacheRepository.deleteByTracker(track.syncId!);
      }
    }
  }

  Future<void>? _retrying;

  /// Resends what didn't reach the trackers before; one run at a time, as
  /// launch and a network change can both request it at once.
  Future<void> retryPending() => _retrying ??= () async {
    try {
      for (final track in trackRepository.getPendingSync()) {
        await update(track, track.itemType);
      }
    } finally {
      _retrying = null;
    }
  }();
}

@riverpod
class TrackState extends _$TrackState {
  @override
  Track build({
    Track? track,
    required ItemType? itemType,
    required dynamic widgetRef,
  }) {
    return track!;
  }

  BaseTracker getNotifier(int syncId) {
    return switch (syncId) {
      1 => widgetRef.read(
        myAnimeListProvider(
          syncId: syncId,
          itemType: itemType,
          widgetRef: widgetRef,
        ).notifier,
      ),
      2 => widgetRef.read(
        anilistProvider(
          syncId: syncId,
          itemType: itemType,
          widgetRef: widgetRef,
        ).notifier,
      ),
      3 => widgetRef.read(
        kitsuProvider(
          syncId: syncId,
          itemType: itemType,
          widgetRef: widgetRef,
        ).notifier,
      ),
      4 => widgetRef.read(
        simklProvider(
          syncId: syncId,
          itemType: itemType,
          widgetRef: widgetRef,
        ).notifier,
      ),
      5 => widgetRef.read(
        traktTvProvider(
          syncId: syncId,
          itemType: itemType,
          widgetRef: widgetRef,
        ).notifier,
      ),
      6 => widgetRef.read(
        localTrackerProvider(
          syncId: syncId,
          itemType: itemType,
          widgetRef: widgetRef,
        ).notifier,
      ),
      _ => throw Exception('Unsupported syncId: $syncId'),
    };
  }

  void writeBack(Track t) {
    widgetRef
        .read(tracksProvider(syncId: t.syncId!).notifier)
        .updateTrackManga(t, itemType!);
  }

  Future updateManga() async {
    final syncId = track!.syncId!;
    // Sent now: a later update that succeeds is no longer "not sent".
    Track updateTrack = await getNotifier(syncId)
        .update(track!..pendingSync = false, _isManga);
    writeBack(updateTrack);
  }

  int getScoreMaxValue() {
    final syncId = track!.syncId!;
    if (syncId == 2) {
      final tracker = getNotifier(syncId);
      return tracker.getScoreValue().$1;
    } else {
      return 10;
    }
  }

  String getTextMapper(String numberText) {
    final syncId = track!.syncId!;
    if (syncId == 2) {
      final tracker = getNotifier(syncId);
      return tracker.displayScore(int.parse(numberText));
    } else {
      return numberText;
    }
  }

  int getScoreStep() {
    final syncId = track!.syncId!;
    if (syncId == 2) {
      final tracker = getNotifier(syncId);
      return tracker.getScoreValue().$2;
    } else {
      return 1;
    }
  }

  String displayScore(int score) {
    final syncId = track!.syncId!;
    if (syncId == 2) {
      final tracker = getNotifier(syncId);
      return tracker.displayScore(score);
    } else {
      return score.toString();
    }
  }

  // A novel is tracked as a manga: the trackers list novels with them.
  bool get _isManga => itemType != null && itemType != ItemType.anime;

  Future setTrackSearch(
    TrackSearch trackSearch,
    int mangaId,
    int syncId,
  ) async {
    Track? findManga;
    final newTrack = Track(
      mangaId: mangaId,
      score: 0,
      syncId: syncId,
      mediaId: trackSearch.mediaId,
      trackingUrl: trackSearch.trackingUrl,
      title: trackSearch.title,
      lastChapterRead: 0,
      totalChapter: trackSearch.totalChapter,
      status: _isManga ? TrackStatus.planToRead : TrackStatus.planToWatch,
      startedReadingDate: 0,
      finishedReadingDate: 0,
    );
    final tracker = getNotifier(syncId);

    if (syncId == TrackerProviders.myAnimeList.syncId) {
      findManga = await tracker.findLibItem(newTrack, _isManga);
    } else if (syncId == TrackerProviders.anilist.syncId) {
      findManga = await tracker.findLibItem(newTrack, _isManga);
      findManga ??= await tracker.update(newTrack, _isManga);
    } else if (syncId == TrackerProviders.kitsu.syncId) {
      findManga = await tracker.update(newTrack, _isManga);
    } else if (syncId == TrackerProviders.simkl.syncId) {
      findManga = await tracker.findLibItem(newTrack, _isManga);
    } else if (syncId == TrackerProviders.trakt.syncId) {
      findManga = await tracker.findLibItem(newTrack, _isManga);
    }
    writeBack(findManga!);
  }

  /// Starts tracking [manga] on the local tracker: there is nothing to
  /// search for, the entry is the series itself.
  Future<void> trackLocally(Manga manga) async {
    final track = newLocalTrack(manga, await manga.chapters.count());
    writeBack(await getNotifier(track.syncId!).update(track, _isManga));
  }

  List<TrackStatus> getStatusList() {
    List<TrackStatus> list = [];
    final syncId = track!.syncId!;
    final tracker = getNotifier(syncId);
    List<TrackStatus> statusList = tracker.statusList(_isManga);
    for (var element in TrackStatus.values) {
      if (statusList.contains(element)) {
        list.add(element);
      }
    }
    return list;
  }

  Future<Track?> findManga() async {
    final syncId = track!.syncId!;
    final tracker = getNotifier(syncId);
    return await tracker.findLibItem(track!, _isManga);
  }

  Future<List<TrackSearch>?> search(String query) async {
    final syncId = track!.syncId!;
    final tracker = getNotifier(syncId);
    return await tracker.search(query, _isManga);
  }

  Future<List<TrackSearch>?> fetchGeneralData({String? rankingType}) async {
    final syncId = track!.syncId!;
    final tracker = getNotifier(syncId);
    return rankingType != null
        ? await tracker.fetchGeneralData(
            isManga: _isManga,
            rankingType: rankingType,
          )
        : await tracker.fetchGeneralData(isManga: _isManga);
  }

  Future<List<TrackSearch>?> fetchUserData() async {
    final syncId = track!.syncId!;
    final tracker = getNotifier(syncId);
    return await tracker.fetchUserData(isManga: _isManga);
  }

  // AniList exclusive: Plan to read / Plan to watch
  Future<List<TrackSearch>?> fetchPlanningData() async {
    final syncId = track!.syncId!;
    if (syncId != TrackerProviders.anilist.syncId) return [];
    final tracker = widgetRef.read(
      anilistProvider(
        syncId: syncId,
        itemType: itemType,
        widgetRef: widgetRef,
      ).notifier,
    );
    return await tracker.fetchPlanningData(isManga: _isManga);
  }

  // Trakt exclusive: Watchlist
  Future<List<TrackSearch>?> fetchWatchlistData() async {
    final syncId = track!.syncId!;
    if (syncId != TrackerProviders.trakt.syncId) return [];
    final tracker = widgetRef.read(
      traktTvProvider(
        syncId: syncId,
        itemType: itemType,
        widgetRef: widgetRef,
      ).notifier,
    );
    return await tracker.fetchWatchlistData(isManga: _isManga);
  }

  Future<bool> checkRefresh() async {
    final syncId = track!.syncId!;
    final tracker = getNotifier(syncId);
    return await tracker.checkRefresh();
  }
}

@riverpod
class LastTrackerLibraryLocationState
    extends _$LastTrackerLibraryLocationState {
  @override
  (int, bool) build() {
    final value = settingsRepository.current.lastTrackerLibraryLocation;
    if (value != null) {
      final data = value.split(",");
      return (int.parse(data[0]), bool.parse(data[1]));
    }
    return (TrackerProviders.myAnimeList.syncId, false);
  }

  void set((int, bool) value) {
    final val = "${value.$1},${value.$2}";
    state = value;
    settingsRepository.update((s) => s.lastTrackerLibraryLocation = val);
  }
}

/// Refreshes every connected tracker's account, then resends updates that
/// failed before.
Future<void> refreshTrackers(
  WidgetRef ref, {
  required bool Function() mounted,
}) async {
  final prefs = await trackRepository.getAllPreferencesWithSyncId();
  for (final pref in prefs) {
    final temp = Track(syncId: pref.syncId, status: TrackStatus.completed);
    ref
        .read(
          trackStateProvider(
            track: temp,
            itemType: null,
            widgetRef: ref,
          ).notifier,
        )
        .checkRefresh();
  }
  // Retry tracker updates that failed before, with refreshed tokens.
  await Future<void>.delayed(const Duration(seconds: 3));
  if (mounted()) {
    unawaited(ref.read(trackerSyncProvider.notifier).retryPending());
  }
}
