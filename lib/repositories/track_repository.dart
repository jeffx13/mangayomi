import 'dart:async';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

class TrackRepository {
  TrackPreference? getPreferenceById(int id) =>
      isar.trackPreferences.getSync(id);

  List<Track> getBySyncIdAndMangaId(int? syncId, int? mangaId) => isar.tracks
      .filter()
      .syncIdEqualTo(syncId)
      .mangaIdEqualTo(mangaId)
      .findAllSync();

  /// With several seasons linked, the last one's.
  Map<int, int> mediaIdsBySyncId(int syncId) => {
    for (final track
        in isar.tracks
            .filter()
            .syncIdEqualTo(syncId)
            .sortBySeason()
            .findAllSync())
      if (track case Track(:final mangaId?, :final mediaId?)) mangaId: mediaId,
  };

  Stream<List<TrackPreference>> watchAllWithSyncId() =>
      isar.trackPreferences.filter().syncIdIsNotNull().live();

  /// The trackers list novels with manga.
  Stream<List<Track>> watchByItemTypeWithMangaId(ItemType itemType) => isar
      .tracks
      .filter()
      .anyOf(_listedAs(itemType), (q, type) => q.itemTypeEqualTo(type))
      .mangaIdIsNotNull()
      .live();

  Stream<List<Track>> watchByItemTypeAndSyncId(ItemType itemType, int syncId) =>
      isar.tracks
          .filter()
          .idIsNotNull()
          .itemTypeEqualTo(itemType)
          .syncIdEqualTo(syncId)
          .live();

  Stream<List<Track>> watchByMediaIdAndItemType(
    int mediaId,
    ItemType itemType,
  ) => isar.tracks
      .filter()
      .idIsNotNull()
      .mediaIdEqualTo(mediaId)
      .itemTypeEqualTo(itemType)
      .live();

  Stream<List<Track>> watchByMangaId(int mangaId) =>
      isar.tracks.filter().idIsNotNull().mangaIdEqualTo(mangaId).live();

  /// The tracks whose last update didn't reach their tracker.
  List<Track> getPendingSync() =>
      isar.tracks.filter().pendingSyncEqualTo(true).findAllSync();

  List<Track> getAllByMangaIdItemType(int mangaId, ItemType itemType) => isar
      .tracks
      .where()
      .mangaIdItemTypeEqualTo(mangaId, itemType)
      .findAllSync();

  Future<TrackPreference?> findPreferenceBySyncIdAsync(int? syncId) =>
      isar.trackPreferences.filter().syncIdEqualTo(syncId).findFirst();

  TrackPreference? findPreferenceBySyncId(int? syncId) => isar.trackPreferences
      .filter()
      .syncIdIsNotNull()
      .syncIdEqualTo(syncId)
      .findFirstSync();

  List<Track> getAllByMangaId(int? mangaId) => mangaId == null
      ? const []
      : isar.tracks.where().mangaIdEqualToAnyItemType(mangaId).findAllSync();

  List<Track> getByMedia(int syncId, int mediaId) => isar.tracks
      .filter()
      .syncIdEqualTo(syncId)
      .mediaIdEqualTo(mediaId)
      .findAllSync();

  List<Track> getBySyncIdAndItemType(int syncId, ItemType itemType) => isar
      .tracks
      .filter()
      .syncIdEqualTo(syncId)
      .anyOf(_listedAs(itemType), (q, type) => q.itemTypeEqualTo(type))
      .findAllSync();

  static List<ItemType> _listedAs(ItemType itemType) =>
      itemType == ItemType.manga
      ? [ItemType.manga, ItemType.novel]
      : [itemType];

  Set<int> mangaIdsBySyncId(int syncId) => {
    for (final track in isar.tracks.where().syncIdEqualTo(syncId).findAllSync())
      ?track.mangaId,
  };

  List<Track> getAll() => isar.tracks.filter().idIsNotNull().findAllSync();

  int countBySyncId(int syncId) => isar.tracks
      .where()
      .syncIdEqualTo(syncId)
      .filter()
      .not()
      .unlistedEqualTo(true)
      .countSync();

  Track? getById(int id) => isar.tracks.getSync(id);

  /// False where the link was taken off or given another entry meanwhile.
  Future<bool> change(Track link, bool Function(Track stored) change) =>
      dbWriteQueue.run(
        () => isar.writeTxnSync(() {
          final stored = isar.tracks.getSync(link.id!);
          if (stored == null ||
              stored.mediaId != link.mediaId ||
              !change(stored)) {
            return false;
          }
          isar.tracks.putSync(
            stored..updatedAt = DateTime.now().millisecondsSinceEpoch,
          );
          return true;
        }),
      );

  Future<void> saveIfLinked(Track track) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      if (isar.tracks.getSync(track.id!)?.mediaId != track.mediaId) return;
      track.updatedAt = DateTime.now().millisecondsSinceEpoch;
      isar.tracks.putSync(track);
    });
  });

  /// False, and nothing stored, where the row changed since [seen].
  Future<bool> replace(Track seen, Track next) => dbWriteQueue.run(
    () => isar.writeTxnSync(() {
      final stored = isar.tracks.getSync(seen.id!);
      if (stored == null || !_same(stored, seen)) return false;
      if (!_same(stored, next)) {
        isar.tracks.putSync(
          next..updatedAt = DateTime.now().millisecondsSinceEpoch,
        );
      }
      return true;
    }),
  );

  static bool _same(Track a, Track b) =>
      a.mediaId == b.mediaId &&
      a.libraryId == b.libraryId &&
      a.title == b.title &&
      a.totalChapter == b.totalChapter &&
      a.trackingUrl == b.trackingUrl &&
      a.unlisted == b.unlisted &&
      (a.pendingSync ?? false) == (b.pendingSync ?? false) &&
      a.differencesTo(b).isEmpty;

  List<Track> getChangedSince(int since) => isar.tracks
      .where()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  Track? getByClientId(int clientId) =>
      isar.tracks.where().clientIdEqualTo(clientId).findFirstSync();

  /// [season] null is the plain link.
  Track? findBySyncIdAndMangaId(int? syncId, int? mangaId, {int? season}) =>
      isar.tracks
          .filter()
          .syncIdEqualTo(syncId)
          .mangaIdEqualTo(mangaId)
          .seasonEqualTo(season)
          .findFirstSync();

  Stream<List<Track>> watchAll() => isar.tracks.where().live();

  List<TrackPreference> getAllPreferences() =>
      isar.trackPreferences.filter().syncIdIsNotNull().findAllSync();

  Future<List<TrackPreference>> getAllPreferencesWithSyncId() =>
      isar.trackPreferences.filter().syncIdIsNotNull().findAll();

  int? getMediaIdBySyncAndManga(int syncId, int mangaId) => isar.tracks
      .filter()
      .syncIdEqualTo(syncId)
      .mangaIdEqualTo(mangaId)
      // The plain link first.
      .sortBySeason()
      .findFirstSync()
      ?.mediaId;

  Future<void> savePreference(TrackPreference preference) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.trackPreferences.putSync(preference)),
  );

  Future<void> putAllPreferences(List<TrackPreference> preferences) =>
      dbWriteQueue.run(
        () => isar.writeTxn(() => isar.trackPreferences.putAll(preferences)),
      );

  Future<void> deletePreference(int syncId) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.trackPreferences.deleteSync(syncId)),
  );

  // Stamps updatedAt.
  Future<void> save(Track track) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      track.updatedAt = DateTime.now().millisecondsSinceEpoch;
      isar.tracks.putSync(track);
    });
  });

  Future<void> delete(Track track) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      isar.tracks.deleteSync(track.id!);
      changedPartRepository.recordRemoval(
        ActionType.removeTrack,
        track.id,
        track.clientId,
      );
    });
  });

  /// Makes [links] all that the title [mangaId] has with the tracker [syncId].
  /// An entry linked already keeps its row.
  Future<List<Track>> setLinks(int mangaId, int syncId, List<Track> links) =>
      dbWriteQueue.run(
        () => isar.writeTxnSync(() {
          final old = {
            for (final row in getBySyncIdAndMangaId(syncId, mangaId))
              row.mediaId: row,
          };
          final now = DateTime.now().millisecondsSinceEpoch;
          final rows = [
            for (final link in links)
              (old.remove(link.mediaId)?..season = link.season) ?? link,
          ];
          for (final gone in old.values) {
            isar.tracks.deleteSync(gone.id!);
            changedPartRepository.recordRemoval(
              ActionType.removeTrack,
              gone.id,
              gone.clientId,
            );
          }
          isar.tracks.putAllSync([
            for (final row in rows) row..updatedAt = now,
          ]);
          return rows;
        }),
      );

  /// Puts back a link [delete] took, unless there is one again.
  Future<void> restore(Track track) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      if (findBySyncIdAndMangaId(
            track.syncId,
            track.mangaId,
            season: track.season,
          ) !=
          null) {
        return;
      }
      track.updatedAt = DateTime.now().millisecondsSinceEpoch;
      isar.tracks.putSync(track);
    });
  });

  // For callers already inside a write transaction: these don't queue.
  int putSync(Track track) => isar.tracks.putSync(track);

  void deleteSync(int id) => isar.tracks.deleteSync(id);

  void putAllSync(List<Track> tracks) => isar.tracks.putAllSync(tracks);

  void clearSync() => isar.tracks.clearSync();

  void putAllPreferencesSync(List<TrackPreference> preferences) =>
      isar.trackPreferences.putAllSync(preferences);

  void clearPreferencesSync() => isar.trackPreferences.clearSync();

  // For transactions too specific to name.
  Future<T> transaction<T>(FutureOr<T> Function() body) =>
      dbWriteQueue.run(body);

  Future<T> writeTransaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSync(body));

  Future<T> writeTransactionAsync<T>(Future<T> Function() body) =>
      dbWriteQueue.run(() => isar.writeTxn(body));
}

final trackRepository = TrackRepository();
