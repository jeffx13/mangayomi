import 'package:isar_community/isar.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/tracker_library_cache.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

class TrackerLibraryCacheRepository {
  Future<List<TrackSearch>?> get(String key) async =>
      (await isar.trackerLibraryCaches.get(fastHash(key)))?.tracks;

  Future<TrackerLibraryCache?> find(String key) =>
      isar.trackerLibraryCaches.get(fastHash(key));

  Future<void> put(String key, List<TrackSearch> tracks) => dbWriteQueue.run(
    () => isar.writeTxn(
      () => isar.trackerLibraryCaches.put(
        TrackerLibraryCache()
          ..key = key
          ..tracks = tracks
          ..savedAt = DateTime.now(),
      ),
    ),
  );

  /// Kept to show should the next fetch fail.
  Future<void> expire(String prefix) => dbWriteQueue.run(
    () => isar.writeTxn(() async {
      final entries = await isar.trackerLibraryCaches
          .filter()
          .keyStartsWith(prefix)
          .findAll();
      await isar.trackerLibraryCaches.putAll([
        for (final entry in entries) entry..savedAt = null,
      ]);
    }),
  );

  // Keys start with the tracker's syncId.
  Future<void> deleteByTracker(int syncId) => deleteByPrefix('$syncId-');

  Future<void> deleteByPrefix(String prefix) => dbWriteQueue.run(
    () => isar.writeTxn(
      () =>
          isar.trackerLibraryCaches.filter().keyStartsWith(prefix).deleteAll(),
    ),
  );
}

final trackerLibraryCacheRepository = TrackerLibraryCacheRepository();
