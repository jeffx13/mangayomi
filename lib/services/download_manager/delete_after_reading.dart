import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// The chapter whose download goes once [current] is read: the one [slot]
/// chapters before it in [readingOrder], 0 being [current] itself. Keeping a
/// few read chapters around leaves room to go back to them offline.
///
/// None when there is no such chapter, it is not read, or it is bookmarked
/// and [deleteBookmarked] is off.
Chapter? chapterToDeleteAfterReading(
  List<Chapter> readingOrder,
  Chapter current, {
  required int slot,
  required bool deleteBookmarked,
}) {
  final Chapter target;
  if (slot <= 0) {
    target = current;
  } else {
    final index = readingOrder.indexWhere((c) => c.id == current.id);
    if (index - slot < 0) return null;
    target = readingOrder[index - slot];
    if (target.isRead != true) return null;
  }
  if (!deleteBookmarked && (target.isBookmarked ?? false)) return null;
  return target;
}

/// Queues the download Delete after reading asks for, once [finished] is
/// read or watched, when that setting is on.
void queueDeleteAfterReading(Chapter finished) {
  final settings = settingsRepository.current;
  final manga = finished.manga.value;
  if (settings.deleteDownloadAfterReading != true || manga == null) return;
  final target = chapterToDeleteAfterReading(
    manga.getChapterListForReading(),
    finished,
    slot: settings.deleteAfterReadingSlot ?? 0,
    deleteBookmarked: settings.deleteBookmarkedAfterReading ?? false,
  );
  if (target != null) PendingDownloadDeletions.add(target);
}

/// Downloads read in the open reader or watched in the open player, deleted
/// once it closes.
///
/// They used to go the moment a chapter counted as read, which is two pages
/// before its end: the reader had not loaded those last pages yet, and found
/// their files gone. Retry could not bring them back.
///
/// Those waiting are also kept in a file ([load]), as iOS may end the app with
/// the reader or the player open.
class PendingDownloadDeletions {
  PendingDownloadDeletions._();

  static final Map<int, Chapter> _chapters = {};
  static File? _file;

  /// Takes up what waited in [file] when the app last ended, and keeps there
  /// what waits from now on. A chapter no longer read stays.
  static void load(File file) {
    _file = file;
    try {
      for (final id in jsonDecode(file.readAsStringSync()) as List) {
        final chapter = chapterRepository.findByIdSync(id as int);
        if (chapter?.isRead == true) add(chapter!);
      }
    } on PathNotFoundException {
      return;
    } catch (error) {
      AppLogger.log('pending deletions: $error', logLevel: LogLevel.warning);
    }
  }

  static void _keep() {
    try {
      _file?.writeAsStringSync(jsonEncode(_chapters.keys.toList()));
    } catch (error) {
      AppLogger.log('pending deletions: $error', logLevel: LogLevel.warning);
    }
  }

  /// The chapters waiting, in the order they were read.
  static Iterable<Chapter> get chapters => _chapters.values;

  /// Deletes [chapter]'s download when the reader closes.
  static void add(Chapter chapter) {
    final id = chapter.id;
    if (id == null || _chapters.containsKey(id)) return;
    _chapters[id] = chapter;
    _keep();
  }

  /// Deletes every download waiting, with [delete] for each.
  static Future<void> flush([
    Future<void> Function(Chapter chapter)? delete,
  ]) async {
    final chapters = _chapters.values.toList();
    if (chapters.isEmpty) return;
    _chapters.clear();
    for (final chapter in chapters) {
      try {
        await (delete ?? (c) => c.deleteDownloadedFiles())(chapter);
      } catch (error) {
        // One chapter failing must not keep the others on disk.
        AppLogger.log(
          'Deleting the download of chapter ${chapter.id} failed: $error',
          logLevel: LogLevel.warning,
        );
      }
    }
    _keep();
  }
}
