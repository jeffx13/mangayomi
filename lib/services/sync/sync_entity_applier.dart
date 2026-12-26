// Additive only: a row absent from a page means nothing, only `tombstones`
// deletes. Categories, then titles, then what references a title.
import 'dart:math';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/services/sync/pulled_places.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/reading_day.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/reading_day_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/models/device_local_settings.dart';
import 'package:mangayomi/services/sync/host_ids.dart';
import 'package:mangayomi/services/sync/pulled_chapters.dart';
import 'package:mangayomi/services/sync/pulled_deletions.dart';
import 'package:mangayomi/services/sync/pulled_titles.dart';
import 'package:mangayomi/services/sync/sync_wire_types.dart';
import 'package:mangayomi/services/sync/untold_removals.dart';
import 'package:mangayomi/services/title_choices.dart';
import 'package:mangayomi/services/trackers/track_progress.dart';

class SyncEntityApplier {
  const SyncEntityApplier();

  /// True if the settings were written ([takeSettings]: older ones too). Rows
  /// ahead of their parent wait in [waiting]. [takeIds], for a sync that sends
  /// nothing, takes the host's ids: the host knows no other.
  Future<bool> apply(
    Map<String, dynamic> response, {
    Map<String, List<Map<String, dynamic>>>? waiting,
    bool takeSettings = false,
    bool takeIds = false,
    UntoldRemovals? removals,
  }) async {
    var settingsChanged = false;
    List<Map<String, dynamic>> rowsOf(String key) => [
      ...?waiting?.remove(key),
      for (final row
          in (response[key] as List? ?? []).cast<Map<String, dynamic>>())
        if (!(removals?.holds(key, row) ?? false)) row,
    ];
    void applyOrWait(String key, bool Function(Map<String, dynamic>) apply) {
      for (final row in rowsOf(key)) {
        if (!apply(row)) waiting?.putIfAbsent(key, () => []).add(row);
      }
    }

    final picks = <int, TitleChoice>{};
    final places = PulledPlaces();
    final tombstoned = response['tombstones'] as Map<String, dynamic>?;
    if (tombstoned != null) await deleteDownloadedFilesOf(tombstoned);
    // One synchronous transaction per page, queued behind other writes: no
    // event-loop turn lets anything overlap it.
    await mangaRepository.writeTransaction(() {
      takeHostIds(response);
      final titles = PulledTitles(takeIds: takeIds);
      rowsOf('categories').forEach(titles.applyCategory);
      rowsOf('manga').forEach(titles.applyTitle);
      final chapters = PulledChapters(takeIds: takeIds, places: places);
      applyOrWait('chapters', chapters.apply);
      applyOrWait('tracks', _applyTrack);
      applyOrWait('histories', (row) => _applyHistory(row, places));
      // Their chapters may come on a later page.
      waiting != null && response['hasMore'] == true
          ? waiting['updates'] = rowsOf('updates')
          : applyOrWait('updates', (row) => _applyUpdate(row, chapters));
      rowsOf('words').forEach(_applyWord);
      applyOrWait('picks', (row) {
        final title = mangaRepository.getByClientId(
          row['mangaClientId'] as int,
        );
        if (title == null) return false;
        picks[title.id!] = (
          data: row['data'] as String,
          at: row['updatedAt'] as int,
        );
        return true;
      });
      rowsOf('readingDays').forEach(_applyDay);
      if (response['settings'] != null) {
        settingsChanged = _applySettings(
          response['settings'] as Map<String, dynamic>,
          evenOlder: takeSettings,
        );
      }

      final tombstones = response['tombstones'] as Map<String, dynamic>?;
      if (tombstones != null) applyDeletions(tombstones);
    });
    // Told outside the transaction: whoever listens may write.
    places.publish();
    for (final MapEntry(:key, :value) in picks.entries) {
      TitleChoices.store?.take(key, value.data, value.at);
    }
    return settingsChanged;
  }

  bool _applyTrack(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final mangaLocal = mangaRepository.getByClientId(
      wire['mangaClientId'] as int,
    );
    if (mangaLocal == null) return false;

    var existing = trackRepository.getByClientId(clientId);
    var older = (existing?.updatedAt ?? 0) >= incoming;
    final unlisted = wire['unlisted'] == true;
    if (existing == null) {
      existing = trackRepository.findBySyncIdAndMangaId(
        wire['syncId'] as int?,
        mangaLocal.id,
        season: wire['season'] as int?,
      );
      // Linked on both before they met: one on the list wins over one that is
      // not, which an app may have linked by itself.
      older = existing != null && existing.onList == unlisted
          ? unlisted
          : (existing?.updatedAt ?? 0) >= incoming;
    }
    if (existing != null && older) return true;

    // What waits here to be sent goes on top of what came.
    final waiting = existing?.pendingSync == true ? existing!.copy() : null;
    // An addition stays whole.
    if (waiting?.unlisted == true && unlisted) return true;
    final track =
        existing ??
        Track(status: trackStatusFromWire(wire['status'] as String?));
    track
      ..clientId = clientId
      ..mangaId = mangaLocal.id
      ..syncId = wire['syncId'] as int?
      ..mediaId = wire['mediaId'] as int?
      ..libraryId = wire['libraryId'] as int?
      ..title = wire['title'] as String?
      ..lastChapterRead = wire['lastChapterRead'] as int?
      ..totalChapter = wire['totalChapter'] as int?
      ..score = wire['score'] as int?
      ..status = trackStatusFromWire(wire['status'] as String?)
      ..startedReadingDate = wire['startedReadingDate'] as int?
      ..finishedReadingDate = wire['finishedReadingDate'] as int?
      ..trackingUrl = wire['trackingUrl'] as String?
      ..itemType = itemTypeFromWire(wire['itemType'] as String)
      ..updatedAt = max(incoming, (existing?.updatedAt ?? 0) + 1);
    // Not in the row of an older app, host or server.
    if (wire.containsKey('unlisted')) {
      track.unlisted = wire['unlisted'] as bool?;
    }
    if (wire.containsKey('season')) track.season = wire['season'] as int?;
    // Dated as it came: it goes up once the tracker has it, or two devices that
    // both wait would send their rows in turns.
    trackRepository.putSync(
      waiting == null
          ? track
          : withWaiting(track, waiting, mangaLocal.itemType),
    );
    return true;
  }

  bool _applyHistory(Map<String, dynamic> wire, PulledPlaces places) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final mangaLocal = mangaRepository.getByClientId(
      wire['mangaClientId'] as int,
    );
    final chapterLocal = chapterRepository.getByClientId(
      wire['chapterClientId'] as int,
    );
    if (mangaLocal == null || chapterLocal == null) return false;

    var existing = historyRepository.getByClientId(clientId);
    // The app keeps one history row per title, so another device's row for a
    // different episode replaces it rather than adding a second.
    existing ??= historyRepository.findFirstByMangaId(mangaLocal.id);
    // The larger reading time wins, whichever row is the newer.
    final sent = wire['readingTimeSeconds'] as int?;
    final longer = (sent ?? 0) > (existing?.readingTimeSeconds ?? 0);
    final seconds = longer ? sent : existing?.readingTimeSeconds;
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) {
      if (longer) {
        historyRepository.putSync(existing..readingTimeSeconds = seconds);
      }
      return true;
    }
    if (existing?.chapterId != chapterLocal.id) {
      places.moved(
        PulledPlace(
          mangaId: mangaLocal.id!,
          chapterId: chapterLocal.id!,
          current: true,
          device: wire['readOn'] as String?,
          lastPageRead: chapterLocal.lastPageRead,
          position: chapterLocal.position,
          isRead: chapterLocal.isRead ?? false,
        ),
      );
    }

    final history =
        existing ??
        History(
          itemType: itemTypeFromWire(wire['itemType'] as String),
          chapterId: chapterLocal.id,
          mangaId: mangaLocal.id,
          date: null,
        );
    history
      ..clientId = clientId
      ..mangaId = mangaLocal.id
      ..chapterId = chapterLocal.id
      ..itemType = itemTypeFromWire(wire['itemType'] as String)
      // History groups and sorts by date, and can't read an empty one.
      ..date = ((wire['date'] as int?) ?? incoming).toString()
      ..readingTimeSeconds = seconds
      // A device from before the field sends none: it has read since.
      ..offContinue = wire['offContinue'] as bool?
      ..chapter.value = chapterLocal
      ..updatedAt = incoming;
    historyRepository.putSync(history);
    history.chapter.saveSync();
    for (final other in historyRepository.findAllByMangaId(mangaLocal.id!)) {
      if (other.id != history.id) historyRepository.deleteSync(other.id!);
    }
    // Reading is no edit of the title, which therefore doesn't come with it.
    final readAt = int.parse(history.date!);
    if ((mangaLocal.lastRead ?? 0) < readAt) {
      mangaRepository.putSync(mangaLocal..lastRead = readAt);
    }
    return true;
  }

  bool _applyUpdate(Map<String, dynamic> wire, PulledChapters chapters) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final mangaLocal = mangaRepository.getByClientId(
      wire['mangaClientId'] as int,
    );
    if (mangaLocal == null) return false;

    var existing = updateRepository.getByClientId(clientId);
    existing ??= updateRepository.findByMangaIdAndChapterName(
      mangaLocal.id,
      wire['chapterName'] as String?,
    );
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) return true;

    final update =
        existing ??
        Update(
          mangaId: mangaLocal.id,
          chapterName: wire['chapterName'] as String?,
          date: null,
        );
    update
      ..clientId = clientId
      ..mangaId = mangaLocal.id
      ..chapterName = wire['chapterName'] as String?
      ..date = ((wire['date'] as int?) ?? incoming).toString()
      ..updatedAt = incoming;
    final chapterLocal = chapters.named(mangaLocal, update.chapterName);
    if (chapterLocal == null) {
      updateRepository.putSync(update);
    } else {
      updateRepository.putSync(update..chapter.value = chapterLocal);
      update.chapter.saveSync();
    }
    return true;
  }

  void _applyWord(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final word = wire['word'] as String;
    final sentence = wire['sentence'] as String? ?? '';
    // Saved on two devices it is one word, with the lower id on both, as for
    // a category.
    final existing =
        vocabularyRepository.getByClientId(clientId) ??
        vocabularyRepository.find(word, sentence);
    final previous = existing?.clientId;
    final id = previous == null ? clientId : min(previous, clientId);
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) {
      final taken = existing.takeProgress(wire, newer: false);
      if (id != previous || taken) {
        vocabularyRepository.putSync(existing..clientId = id);
      }
      return;
    }
    vocabularyRepository.putSync(
      (existing ?? VocabularyWord(word: ''))
        ..clientId = id
        ..word = word
        ..base = wire['base'] as String?
        ..lang = wire['lang'] as String? ?? ''
        ..reading = wire['reading'] as String?
        ..meaning = wire['meaning'] as String? ?? ''
        // A host or app without the field sends none.
        ..dictionary = wire['dictionary'] as String? ?? existing?.dictionary
        ..note = wire['note'] as String? ?? existing?.note
        ..sentence = sentence
        ..bookTitle = wire['bookTitle'] as String? ?? ''
        ..source = wire['source'] as String?
        ..link = wire['link'] as String?
        ..chapterUrl = wire['chapterUrl'] as String?
        ..archivePath = wire['archivePath'] as String? ?? existing?.archivePath
        ..cfi = wire['cfi'] as String?
        ..createdAt = (wire['createdAt'] as num?)?.toInt() ?? incoming
        ..updatedAt = incoming
        ..takeProgress(wire, newer: true),
    );
  }

  void _applyDay(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final existing = readingDayRepository.getByClientId(
      wire['clientId'] as int,
    );
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) return;
    final row = ReadingDay.fromJson({
      ...wire,
      'itemType': itemTypeFromWire(wire['itemType'] as String).index,
    });
    readingDayRepository.putSync(
      row
        ..id = existing?.id ?? Isar.autoIncrement
        ..own = existing?.own ?? false,
    );
  }

  /// Returns true if the incoming settings were newer than the local copy,
  /// or taken [evenOlder], and therefore actually applied.
  bool _applySettings(Map<String, dynamic> wire, {required bool evenOlder}) {
    final incomingUpdatedAt = wire['updatedAt'] as int;
    final oldSettings = settingsRepository.current;
    if (!evenOlder && (oldSettings.updatedAt ?? 0) >= incomingUpdatedAt) {
      return false;
    }
    final settings = Settings.fromJson({
      // Missing there: never set, or a setting the sender's app does not have.
      ...oldSettings.toJson(),
      ...Map<String, dynamic>.from(wire['data'] as Map),
      'updatedAt': incomingUpdatedAt,
    });
    settingsRepository.putSync(
      keepLocalSettings(settings, oldSettings, syncLocalSettingsKeys)
        ..cookiesList = oldSettings.cookiesList,
    );
    return true;
  }
}
