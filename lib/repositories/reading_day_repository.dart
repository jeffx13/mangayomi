import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/reading_day.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/utils/client_id.dart';

class ReadingDayRepository {
  Stream<List<ReadingDay>> watchAll() => isar.readingDays.where().live();

  List<ReadingDay> getAll() => isar.readingDays.where().findAllSync();

  List<ReadingDay> getChangedSince(int since) => isar.readingDays
      .where()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  ReadingDay? getByClientId(int clientId) =>
      isar.readingDays.where().clientIdEqualTo(clientId).findFirstSync();

  // For sync and restore, inside a transaction they already opened.
  void putSync(ReadingDay row) => isar.readingDays.putSync(row);

  /// Adds to today's row of this device for [manga].
  Future<void> add(
    Manga manga, {
    required int seconds,
    int characters = 0,
    int words = 0,
    String? episode,
    bool audio = false,
    DateTime? now,
  }) => dbWriteQueue.run(() {
    final time = now ?? DateTime.now();
    final day = ReadingDay.dayOf(time);
    isar.writeTxnSync(() {
      final row =
          isar.readingDays
              .where()
              .dayEqualTo(day)
              .filter()
              .ownEqualTo(true)
              .itemTypeEqualTo(manga.itemType)
              .audioEqualTo(audio)
              .nameEqualTo(manga.name ?? '')
              .sourceEqualTo(manga.source)
              .linkEqualTo(manga.link)
              .findFirstSync() ??
          ReadingDay(
            clientId: generateClientId(),
            day: day,
            itemType: manga.itemType,
            name: manga.name ?? '',
            source: manga.source,
            link: manga.link,
            lang: manga.lang ?? '',
            audio: audio,
            own: true,
          );
      row
        ..seconds += seconds
        ..characters += characters
        ..words += words
        ..updatedAt = time.millisecondsSinceEpoch;
      if (episode != null && !row.episodes.contains(episode)) {
        row.episodes = [...row.episodes, episode];
      }
      isar.readingDays.putSync(row);
    });
  });
}

/// Replaced in widget tests, which run without a database.
ReadingDayRepository readingDayRepository = ReadingDayRepository();
