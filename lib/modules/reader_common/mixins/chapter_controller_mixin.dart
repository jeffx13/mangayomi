import 'package:flutter/widgets.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// Navigation and history shared by the manga, novel and anime controllers.
mixin ChapterControllerMixin {
  Chapter get chapter;

  Manga getManga() => chapter.manga.value!;

  // Declared as a getter so concrete classes can override with a `final` field
  // (which is more efficient since incognito status never changes mid-session).
  bool get incognitoMode => settingsRepository.current.incognitoMode!;

  bool get hasNextChapter {
    final idx = getChapterIndex();
    return idx.$1 < getChaptersLength(idx.$2) - 1;
  }

  bool get hasPreviousChapter => getChapterIndex().$1 > 0;

  Settings getIsarSetting() => settingsRepository.current;

  String getMangaName() => getManga().name!;
  String getChapterTitle() => chapter.name!;

  (int, bool) getChapterIndex() => _chapterIndexWithOffset(0);
  Chapter getPrevChapter() => _chapterWithOffset(-1);
  Chapter getNextChapter() => _chapterWithOffset(1);

  /// The chapters before and after this one, from one reading of the list.
  ({Chapter? previous, Chapter? next}) readNeighbours() {
    final manga = getManga();
    bool here(Chapter c) => c.id == chapter.id;
    var list = manga.getChapterListForReading(current: chapter);
    var i = list.indexWhere(here);
    if (i < 0) {
      list = manga.chapters.toList();
      i = list.indexWhere(here);
    }
    return (
      previous: i > 0 ? list[i - 1] : null,
      next: i >= 0 && i + 1 < list.length ? list[i + 1] : null,
    );
  }

  /// The index [offset] away, and whether it counts in the filtered list.
  (int, bool) _chapterIndexWithOffset(int offset) {
    final manga = getManga();

    int? findIn(List<Chapter> list) {
      for (var i = 0; i < list.length; i++) {
        if (list[i].id == chapter.id) return i + offset;
      }
      return null;
    }

    final index = findIn(manga.getChapterListForReading(current: chapter));
    if (index != null) return (index, true);
    // Fallback to raw list if chapter was filtered out.
    final all = manga.chapters.toList();
    return (findIn(all)!, false);
  }

  Chapter _chapterWithOffset(int offset) {
    final idx = _chapterIndexWithOffset(offset);
    final list = idx.$2
        ? getManga().getChapterListForReading(current: chapter)
        : getManga().chapters.toList();
    if (idx.$1 < 0 || idx.$1 >= list.length) {
      throw RangeError('No chapter at offset $offset from ${chapter.id}');
    }
    return list[idx.$1];
  }

  /// The chapter Next opens after [from], which may not be this one; null
  /// after the last.
  Chapter? chapterAfter(Chapter from) {
    final list = getManga().getChapterListForReading(current: from);
    final i = list.indexWhere((c) => c.id == from.id);
    return i >= 0 && i + 1 < list.length ? list[i + 1] : null;
  }

  int getChaptersLength(bool isInFilterList) => isInFilterList
      ? getManga().getChapterListForReading(current: chapter).length
      : getManga().chapters.length;

  /// Marks the title read now, with [elapsedSeconds] more. After a [glance]
  /// only the time is added: dated anew, this place would win over what another
  /// device has read since. [of] is another chapter, read aloud in the
  /// background.
  Future<void> setHistoryUpdate({
    int elapsedSeconds = 0,
    Chapter? of,
    bool glance = false,
  }) async {
    if (incognitoMode) return;
    if (glance) {
      return historyRepository.addTime(getManga().id!, elapsedSeconds);
    }
    final chapter = of ?? this.chapter;
    // The last one may outlive its provider.
    final release = chapterRepository.retainForReading(chapter);
    try {
      await historyRepository.readNow(
        getManga(),
        chapter,
        seconds: elapsedSeconds,
      );
    } finally {
      release();
    }
  }
}

// Another device may move on meanwhile: saving this older place would win.
class LeftPlace {
  ({int mangaId, int chapterId, Object here, String stored})? _left;

  (int?, Object)? _read;

  /// Whether the [seconds] spent [here] were only a glance: nothing was turned
  /// since it was last asked, and half a minute has not passed.
  bool glanced(Chapter chapter, Object here, int seconds) {
    final before = _read;
    _read = (chapter.id, here);
    return before == _read && seconds < 30;
  }

  /// To be called with each save: [written] is what is still being written.
  /// Only a save made while the app is off the screen counts.
  Future<void> saved(
    Chapter chapter,
    Object here, {
    Future<void>? written,
  }) async {
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == null || state == AppLifecycleState.resumed) return;
    final mangaId = chapter.mangaId, chapterId = chapter.id;
    if (mangaId == null || chapterId == null) return;
    await written;
    await dbWriteQueue.run(() {});
    _left = (
      mangaId: mangaId,
      chapterId: chapterId,
      here: here,
      stored: _stored(mangaId, chapterId),
    );
  }

  /// Whether nothing was turned here since, while what is stored changed:
  /// saving [here] would then only undo another device's progress.
  bool overtaken(Chapter chapter, Object here) {
    final left = _left;
    if (left == null) return false;
    if (left.chapterId != chapter.id || left.here != here) {
      // Turned since, so even a turn back is this device's own.
      _left = null;
      return false;
    }
    return _stored(left.mangaId, left.chapterId) != left.stored;
  }

  static String _stored(int mangaId, int chapterId) {
    final history = historyRepository.findFirstByMangaId(mangaId);
    final chapter = chapterRepository.findByIdSync(chapterId);
    return '${history?.chapterId} ${history?.date} '
        '${chapter?.updatedAt} ${chapter?.lastPageRead} ${chapter?.isRead}';
  }
}
