import 'dart:async';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/tracker_ids.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/tracker_library_cache_repository.dart';
import 'package:mangayomi/services/after_undo.dart';
import 'package:mangayomi/services/trackers/anilist.dart';
import 'package:mangayomi/services/trackers/base_tracker.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/services/trackers/track_progress.dart';
import 'package:mangayomi/services/trackers/tracker_response.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'tracker_sync.g.dart';

/// What one link is told apart by.
typedef _Key = (int?, int?, int?);

_Key _keyOf(Track track) => (track.syncId, track.mangaId, track.season);

/// Sends progress to the trackers on a Ref that outlives the reader and player.
/// Stored first (Track.pendingSync): an unreachable tracker gets it later.
@Riverpod(keepAlive: true)
class TrackerSync extends _$TrackerSync {
  /// The links, by id, whose change is on its way. Any other marked to be sent
  /// waits for the network, as its card then says.
  @override
  Set<int> build() => const {};

  bool _told = false;

  /// The trackers whose cards are on screen, which say what still waits.
  final cardsShown = <int>[];
  final _inFlight = <_Key, Future<void>>{};

  /// Links the title to [entry] without touching the list on the tracker:
  /// returns what the list holds of it, or the entry marked as not on it.
  Future<Track> link(
    TrackSearch entry,
    int mangaId,
    ItemType itemType,
    int syncId, {
    int? season,
  }) {
    final key = (syncId, mangaId, season);
    _flush(key);
    return _queued(key, () async {
      final local = syncId == TrackerProviders.local.syncId;
      var track = _trackOf(entry, mangaId, syncId, itemType)
        ..season = season
        ..unlisted = local ? null : true;
      // Asked with a copy, as asking writes into the row it is given.
      final asked = track.copy();
      final held = await _state(asked, itemType).findManga();
      if (held != null) {
        track = held..unlisted = null;
      } else {
        track
          ..totalChapter = asked.totalChapter
          ..trackingUrl = asked.trackingUrl;
      }
      await ref
          .read(tracksProvider(syncId: syncId).notifier)
          .updateTrackManga(track, itemType);
      await _takeOff(mangaId, syncId, false);
      return track;
    });
  }

  /// Entries whose removal or counted one waits for its Undo to be gone.
  final _waiting = <_Key, ({void Function() stop, void Function() run})>{};

  /// Does what waits: something newer is about to happen to the entry.
  void _flush(_Key key) {
    final waiting = _waiting[key];
    if (waiting == null) return;
    waiting.stop();
    waiting.run();
  }

  /// Starts tracking [manga] on the local tracker.
  Future<void> trackLocally(Manga manga) => _state(
    Track(
      syncId: TrackerProviders.local.syncId,
      mangaId: manga.id,
      status: TrackStatus.planToRead,
    ),
    manga.itemType,
  ).trackLocally(manga);

  /// Moves [row] on to the chapter or episode [to], or by one, and sends it,
  /// which puts it on the list if it isn't. It never goes back.
  Future<void> advance(Track row, ItemType itemType, {int? to}) =>
      _change(row, itemType, (track) {
        if (to == null || to > (track.lastChapterRead ?? 0)) {
          final now = DateTime.now().millisecondsSinceEpoch;
          advanceTrack(track, itemType, now, to: to);
        }
      });

  /// Counts one more on each of [rows] at once, and tells the trackers once
  /// the returned Undo can no longer be called.
  Future<void Function()> countOne(List<Track> rows, ItemType itemType) async {
    final undos = <void Function()>[];
    for (final row in rows) {
      final key = _keyOf(row);
      _flush(key);
      final old = _linked(row)?.copy();
      if (old == null) continue;
      final changed = await trackRepository.change(row, (track) {
        final before = track.copy();
        advanceTrack(track, itemType, DateTime.now().millisecondsSinceEpoch);
        if (track.differencesTo(before).isEmpty) return false;
        track.pendingSync = true;
        // Not "not sent yet" on its card meanwhile.
        state = {...state, track.id!};
        return true;
      });
      if (!changed) continue;
      void run() {
        _waiting.remove(key);
        unawaited(_queued(key, () => _send(row.id!, itemType)));
      }

      final waiting = (stop: afterUndo(run), run: run);
      _waiting[key] = waiting;
      undos.add(() {
        if (_waiting[key] != waiting) return;
        _waiting.remove(key);
        waiting.stop();
        state = {...state}..remove(old.id);
        unawaited(
          trackRepository.saveIfLinked(old).then((_) async {
            if (old.pendingSync ?? false) {
              await _queued(key, () => _send(old.id!, itemType));
            }
          }),
        );
      });
    }
    return () {
      for (final undo in undos) {
        undo();
      }
    };
  }

  /// Applies what was changed on the card to [row] and sends it.
  Future<void> change(
    Track row,
    ItemType itemType,
    void Function(Track track) apply,
  ) => _change(row, itemType, apply, byHand: true);

  /// Sets the progress as its card does: forward as reading would move it,
  /// else to that very number, which takes a completed entry up again.
  Future<void> setProgress(Track row, ItemType itemType, int to) {
    final read = row.lastChapterRead ?? 0;
    final completed = row.status == TrackStatus.completed;
    return to > read && !completed
        ? advance(row, itemType, to: to)
        : change(row, itemType, (track) {
            track.lastChapterRead = to;
            if (completed && to < read) {
              track.status = itemType == ItemType.anime
                  ? TrackStatus.watching
                  : TrackStatus.reading;
            }
          });
  }

  /// Stores what [apply] makes of [row], at once, and sends it.
  Future<void> _change(
    Track row,
    ItemType itemType,
    void Function(Track track) apply, {
    bool byHand = false,
  }) async {
    final changed = await _keep(row, (track) {
      apply(track);
      return true;
    }, byHand: byHand);
    if (changed) await _queued(_keyOf(row), () => _send(row.id!, itemType));
  }

  /// Stores what [apply] makes of [row], to be sent; false where nothing is.
  Future<bool> _keep(
    Track row,
    bool Function(Track track) apply, {
    required bool byHand,
  }) {
    _flush(_keyOf(row));
    return trackRepository.change(row, (track) {
      final before = track.copy();
      if (!apply(track)) return false;
      final changes = track.differencesTo(before);
      // Added to the list as it is.
      final added = byHand && !before.onList;
      if (changes.isEmpty && !added) return false;
      // An entry to add goes whole.
      if (byHand && before.onList) {
        track.changedByHand = {...?track.changedByHand, ...changes}.toList();
      }
      track.pendingSync = true;
      state = {...state, track.id!};
      return true;
    });
  }

  /// Puts [row] on the list as [status], at [progress].
  Future<void> add(
    Track row,
    ItemType itemType,
    TrackStatus status,
    int progress,
  ) => change(row, itemType, (track) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final planned =
        status == TrackStatus.planToRead || status == TrackStatus.planToWatch;
    track
      ..lastChapterRead = progress
      ..startedReadingDate = progress > 0 && !planned ? now : 0
      ..finishedReadingDate = 0;
    setStatus(track, status, now);
  });

  /// Takes [row] off the list on the site once the returned Undo can no longer
  /// be called; the row says so at once.
  void Function() removeFromList(Track row, ItemType itemType) {
    final key = _keyOf(row);
    _flush(key);
    final old = (_linked(row) ?? row).copy();
    unawaited(trackRepository.saveIfLinked(_offList(old, itemType)));
    void run() {
      _waiting.remove(key);
      unawaited(
        _queued(key, () async {
          try {
            final held = await _state(old.copy(), itemType).findManga();
            if (held != null) {
              await _tracker(
                held,
                itemType,
              ).remove(held, itemType != ItemType.anime);
            }
          } catch (e, stack) {
            recordError(
              e,
              stack: stack,
              source: 'tracker',
              level: LogLevel.warning,
            );
            if (_linked(old) case final now? when !now.onList) {
              await trackRepository.saveIfLinked(old);
            }
            botToast(
              localizedMessage(
                (l10n) =>
                    l10n.tracker_remove_failed(trackInfos(old.syncId!).$2),
              ),
              second: 5,
            );
          } finally {
            await trackerLibraryCacheRepository.deleteByTracker(old.syncId!);
          }
        }),
      );
    }

    final waiting = (stop: afterUndo(run), run: run);
    _waiting[key] = waiting;
    return () {
      if (_waiting[key] != waiting) return;
      _waiting.remove(key);
      waiting.stop();
      unawaited(
        trackRepository
            .saveIfLinked(old)
            .then((_) => _queued(key, () => _send(old.id!, itemType))),
      );
    };
  }

  /// Takes the link off this app only; returns what puts it back.
  void Function() stopTracking(Track row) {
    final key = _keyOf(row);
    _flush(key);
    final old = (_linked(row) ?? row).copy();
    unawaited(trackRepository.delete(row));
    unawaited(_takeOff(old.mangaId!, old.syncId!, true));
    return () {
      unawaited(_takeOff(old.mangaId!, old.syncId!, false));
      unawaited(
        trackRepository
            .restore(old)
            .then((_) => _queued(key, () => _send(old.id!, old.itemType))),
      );
    };
  }

  /// Keeps with the title whether the tracker [syncId] was taken off by hand,
  /// which holds on every device.
  Future<void> _takeOff(int mangaId, int syncId, bool off) async {
    final manga = mangaRepository.findById(mangaId);
    if (manga == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final ids = withTrackerTakenOff(manga.trackerIds, syncId, off, now);
    if (ids == manga.trackerIds) return;
    await mangaRepository.save(
      manga
        ..trackerIds = ids
        ..updatedAt = now,
    );
  }

  /// Brings [row] up to what the tracker's list holds, which may be nothing by
  /// now, or sends what waits. Throws where the tracker could not be asked.
  Future<void> look(Track row, ItemType itemType) =>
      _look(row, itemType, (asked) => _state(asked, itemType).findManga());

  /// [look] for the seasons of a show, which AniList tells in one answer.
  Future<void> lookAll(List<Track> rows) async {
    const itemType = ItemType.anime;
    // What waits is laid over the list as it is sent.
    final waiting = [
      for (final row in rows)
        if (_linked(row)?.pendingSync ?? false) row,
    ];
    await _sendAll(waiting, itemType);
    rows = rows.whereNot(waiting.contains).toList();
    if (rows.isEmpty) return;
    final tracker = _tracker(rows.first, itemType);
    if (rows.length == 1 || tracker is! Anilist) {
      for (final row in rows) {
        await look(row, itemType);
      }
      return;
    }
    final asOf = [for (final row in rows) _linked(row)?.updatedAt];
    final held = await tracker.findLibItems([
      for (final row in rows) row.copy(),
    ]);
    for (final (i, row) in rows.indexed) {
      // The one answer is old for an entry changed since: asked about again.
      await _look(
        row,
        itemType,
        (asked) async => _linked(row)?.updatedAt == asOf[i]
            ? held[i]
            : await _state(asked, itemType).findManga(),
      );
    }
  }

  Future<void> _look(
    Track row,
    ItemType itemType,
    Future<Track?> Function(Track asked) ask,
  ) => _queued(_keyOf(row), () async {
    final stored = _linked(row);
    if (stored == null || _waiting.containsKey(_keyOf(row))) return;
    if (stored.pendingSync ?? false) return _send(stored.id!, itemType);
    final asked = stored.copy();
    final held = await ask(asked);
    await trackRepository.replace(
      stored,
      held != null
          ? (held..unlisted = null)
          : (_offList(stored, itemType)
              ..totalChapter = asked.totalChapter
              ..trackingUrl = asked.trackingUrl),
    );
  });

  /// [keepSeasons], then asks what the tracker's list has of them.
  Future<void> linkSeasons(
    Manga manga,
    List<ListedSeason> seasons,
    int syncId, {
    int watched = 0,
    bool edited = false,
  }) async => lookAll(
    await keepSeasons(manga, seasons, syncId, watched: watched, edited: edited),
  );

  /// Keeps [seasons] with [manga] and links it with their entries on the
  /// tracker [syncId], the only ones there from now on. The first [watched] of
  /// them were watched to the end at some time, of which no day is known.
  /// [edited] ones are the title's own, changed by hand. Nothing is asked yet:
  /// the app may be left at any moment.
  Future<List<Track>> keepSeasons(
    Manga manga,
    List<ListedSeason> seasons,
    int syncId, {
    int watched = 0,
    bool edited = false,
  }) async {
    if (!edited) {
      seasons = seasons.keeping(
        mangaRepository.findById(manga.id!)?.listedSeasons ?? const [],
        syncId,
      );
    }
    // Before the rows: what watches them reads the seasons of the title.
    await mangaRepository.setSeasons(manga.id!, seasons);
    final rows = await trackRepository.setLinks(manga.id!, syncId, [
      for (final (i, season) in seasons.indexed)
        if (season.idOn(syncId) != null) seasonRow(manga, season, i, syncId),
    ]);
    for (final row in rows.where((row) => row.season! <= watched)) {
      await _keep(row, (track) {
        if (track.status == TrackStatus.completed) return false;
        final total = track.totalChapter ?? 0;
        track.status = TrackStatus.completed;
        if (total > 0) track.lastChapterRead = total;
        // Laid over what the list may hold of it, without a day.
        track.changedByHand = [
          TrackField.status,
          if (total > 0) TrackField.progress,
        ];
        return true;
      }, byHand: true);
    }
    await _takeOff(manga.id!, syncId, false);
    return rows;
  }

  /// The row of [track], unless it was taken off or given another entry.
  Track? _linked(Track track) {
    final row = trackRepository.getById(track.id!);
    return row?.mediaId == track.mediaId ? row : null;
  }

  /// Once what is on its way to the trackers has been answered or given up.
  Future<void> settled() async {
    // A change is stored before it is sent.
    await dbWriteQueue.run(() {});
    while (_inFlight.isNotEmpty) {
      await Future.wait([..._inFlight.values]);
    }
  }

  /// One thing at a time per tracked entry, so a slow older update cannot
  /// land after, or be stored over, a newer one.
  Future<T> _queued<T>(_Key key, Future<T> Function() act) =>
      _queuedAll([key], act);

  Future<T> _queuedAll<T>(List<_Key> keys, Future<T> Function() act) {
    final run = Future.wait([for (final key in keys) ?_inFlight[key]])
        .then((_) => act());
    final done = run.then<void>((_) {}, onError: (_) {});
    for (final key in keys) {
      _inFlight[key] = done;
    }
    return run.whenComplete(() {
      for (final key in keys) {
        if (identical(_inFlight[key], done)) _inFlight.remove(key);
      }
    });
  }

  TrackState _state(Track track, ItemType itemType) => ref.read(
    trackStateProvider(
      track: track,
      itemType: itemType,
      widgetRef: ref,
    ).notifier,
  );

  /// Sends what waits of [rows], all of one tracker. AniList is asked about a
  /// show's seasons once and takes them all at once: it lets only some 30
  /// requests a minute through.
  Future<void> _sendAll(List<Track> rows, ItemType itemType) async {
    for (final some in rows.slices(50)) {
      final keys = [for (final row in some) _keyOf(row)];
      await _queuedAll(keys, () async {
        final waiting = [
          for (final row in some)
            if (!_waiting.containsKey(_keyOf(row)))
              if (_linked(row) case final now? when now.pendingSync ?? false)
                now,
        ];
        final entries = {for (final row in waiting) row.mediaId};
        if (waiting.length > 1 &&
            // Two titles of one entry: the second goes by what the first left.
            entries.length == waiting.length &&
            itemType == ItemType.anime &&
            await _sendTogether(waiting)) {
          return;
        }
        for (final row in waiting) {
          await _send(row.id!, itemType);
        }
      });
    }
  }

  /// False where each has to go by itself: the tracker takes no more than one
  /// at a time, or refuses one of them.
  Future<bool> _sendTogether(List<Track> rows) async {
    const itemType = ItemType.anime;
    final tracker = _tracker(rows.first, itemType);
    if (tracker is! Anilist) return false;
    try {
      // Copies, as asking writes into the row it is given.
      final looked = [for (final row in rows) row.copy()];
      final held = await tracker.findLibItems(looked);
      final entries = [
        for (final (i, row) in rows.indexed)
          _entryOf(row, held[i], held[i] ?? looked[i], itemType),
      ];
      await tracker.updateAll([
        for (final (i, row) in rows.indexed)
          if (!_isThere(row, held[i], entries[i]))
            (track: entries[i], before: held[i]),
      ], false);
      for (final (i, row) in rows.indexed) {
        await _keepSent(row, _sent(entries[i]), itemType);
      }
      return true;
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'tracker', level: LogLevel.warning);
      if (e is TrackerHttpException && (e.isRefusal || e.statusCode == 200)) {
        return false;
      }
      _keptForLater(rows);
      return true;
    } finally {
      await trackerLibraryCacheRepository.deleteByTracker(rows.first.syncId!);
    }
  }

  /// [rows] of one tracker stay stored, also for a sign-in that ran out, and go
  /// later.
  void _keptForLater(List<Track> rows) {
    final syncId = rows.first.syncId!;
    state = {...state}..removeAll(rows.map((row) => row.id!));
    if (_told ||
        cardsShown.contains(syncId) ||
        trackRepository.findPreferenceBySyncId(syncId) == null ||
        rows.every((row) => trackRepository.getById(row.id!) == null)) {
      return;
    }
    _told = true;
    botToast(
      localizedMessage(
        (l10n) => l10n.tracker_update_pending(trackInfos(syncId).$2),
      ),
      second: 5,
    );
  }

  static bool _rated(Track row) =>
      row.changedByHand?.contains(TrackField.score) ?? false;

  /// Whether the list [held] what [row] is to become before it was sent.
  static bool _isThere(Track row, Track? held, Track wanted) =>
      held != null && !_rated(row) && wanted.differencesTo(held).isEmpty;

  static Track _sent(Track entry) => entry
    ..unlisted = null
    ..pendingSync = false
    ..changedByHand = null;

  /// Stores [next] in the place of [row]. A sync may have changed it meanwhile:
  /// what waits in it goes again, but one counted since goes once its Undo is
  /// gone.
  Future<void> _keepSent(Track row, Track next, ItemType itemType) async {
    if (!await trackRepository.replace(row, next) &&
        !_waiting.containsKey(_keyOf(row))) {
      await _send(row.id!, itemType);
    }
  }

  /// Sends what waits of the link [id]: laid over what the tracker's list holds
  /// by now, since another device or the site may be further on.
  Future<void> _send(int id, ItemType itemType) async {
    final row = trackRepository.getById(id);
    // Gone, or sent with the change before.
    if (row == null || !(row.pendingSync ?? false)) return;
    final syncId = row.syncId!;
    final isManga = itemType != ItemType.anime;
    var asked = false;
    Track? held, next;
    try {
      final Track entry;
      if (syncId == TrackerProviders.local.syncId) {
        entry = await _tracker(row, itemType).update(row.copy(), isManga);
      } else {
        // A copy, as asking writes into the row it is given.
        final looked = row.copy();
        held = await _state(looked, itemType).findManga();
        asked = true;
        final wanted = _entryOf(row, held, held ?? looked, itemType);
        entry = _isThere(row, held, wanted)
            ? wanted
            : await _tracker(
                wanted,
                itemType,
              ).update(wanted, isManga, before: held, rated: _rated(row));
      }
      next = _sent(entry);
    } catch (e, stack) {
      recordError(e, stack: stack, source: 'tracker', level: LogLevel.warning);
      final signedIn = trackRepository.findPreferenceBySyncId(syncId) != null;
      // Permanently rejected (an invalid request): report it, and don't send
      // it again at every launch.
      if (signedIn && e is TrackerHttpException && e.isRefusal) {
        toastError(e, stack: stack, source: 'tracker');
        next = held != null
            ? _sent(held)
            : asked || row.unlisted == true
            ? _offList(row, itemType)
            : _sent(row.copy());
      } else {
        _keptForLater([row]);
      }
    } finally {
      await trackerLibraryCacheRepository.deleteByTracker(syncId);
    }
    if (next != null) await _keepSent(row, next, itemType);
  }

  /// The entry [row] is to become: what waits in it over what the list [held],
  /// or a new one. [site] is what the tracker says of the series.
  Track _entryOf(Track row, Track? held, Track site, ItemType itemType) {
    final total = site.totalChapter ?? 0;
    final known = row.totalChapter ?? 0;
    var read = row.lastChapterRead ?? 0;
    if (total > 0 && total != known) {
      final manga = mangaRepository.findById(row.mangaId!);
      if (manga != null) {
        read = TitleSeasons.of(manga).recount(row, read, total);
      }
    }
    final wanted = row.copy()..lastChapterRead = read;
    // Completed before its length was known.
    if (row.status == TrackStatus.completed && known <= 0 && total > 0) {
      wanted
        ..lastChapterRead = total
        ..changedByHand = {...?row.changedByHand, TrackField.progress}.toList();
    }
    if (held != null) return withWaiting(held, wanted, itemType);
    wanted
      ..libraryId = null
      ..totalChapter = total
      ..trackingUrl = site.trackingUrl;
    final goingOn =
        row.status == TrackStatus.reading || row.status == TrackStatus.watching;
    // Its length may not have been known when it was completed or read.
    if (row.status == TrackStatus.completed) {
      if (total > 0) wanted.lastChapterRead = total;
    } else if (goingOn && known <= 0 && total > 0 && read >= total) {
      setStatus(wanted, TrackStatus.completed, row.updatedAt ?? 0);
    }
    return wanted;
  }

  BaseTracker _tracker(Track track, ItemType itemType) =>
      _state(track, itemType).getNotifier(track.syncId!);

  Future<void>? _retrying;

  /// Resends what didn't reach the trackers before; one run at a time, as
  /// launch and a network change can both request it at once.
  Future<void> retryPending() => _retrying ??= () async {
    try {
      final waiting = [
        for (final row in trackRepository.getPendingSync())
          // Signed out, it waits for the next sign-in.
          if (trackRepository.findPreferenceBySyncId(row.syncId) != null) row,
      ];
      for (final MapEntry(key: (_, itemType), value: rows)
          in waiting
              .groupListsBy((row) => (row.syncId, row.itemType))
              .entries) {
        await _sendAll(rows, itemType);
      }
    } finally {
      _retrying = null;
    }
  }();
}

/// The link of [manga] with [season], the one at [place], as an entry that is
/// on no list as far as anyone knows.
Track seasonRow(Manga manga, ListedSeason season, int place, int syncId) =>
    Track(
      mangaId: manga.id,
      syncId: syncId,
      mediaId: season.idOn(syncId),
      season: place + 1,
      title: '${manga.name} · ${season.name}',
      trackingUrl: entryUrl(syncId, season.idOn(syncId)!, manga.itemType),
      lastChapterRead: 0,
      totalChapter: season.episodes ?? 0,
      score: 0,
      startedReadingDate: 0,
      finishedReadingDate: 0,
      status: TrackStatus.planToWatch,
      itemType: manga.itemType,
      unlisted: true,
    );

/// [track] linked but on no list: nothing of a list entry is left.
Track _offList(Track track, ItemType itemType) => track.copy()
  ..unlisted = true
  ..libraryId = null
  ..lastChapterRead = 0
  ..score = 0
  ..startedReadingDate = 0
  ..finishedReadingDate = 0
  ..pendingSync = false
  ..changedByHand = null
  ..status = itemType == ItemType.anime
      ? TrackStatus.planToWatch
      : TrackStatus.planToRead;

/// A new entry matched to [found], planned until something is read.
Track _trackOf(
  TrackSearch found,
  int mangaId,
  int syncId,
  ItemType? itemType,
) => Track(
  mangaId: mangaId,
  score: 0,
  syncId: syncId,
  mediaId: found.mediaId,
  trackingUrl: found.trackingUrl,
  title: found.title,
  lastChapterRead: 0,
  totalChapter: found.totalChapter,
  status: itemType == ItemType.anime
      ? TrackStatus.planToWatch
      : TrackStatus.planToRead,
  startedReadingDate: 0,
  finishedReadingDate: 0,
);
