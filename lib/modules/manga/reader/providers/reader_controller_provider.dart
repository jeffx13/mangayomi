import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_reader_settings_mixin.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_controller_mixin.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/reader/chapter_progress.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'reader_controller_provider.g.dart';

@riverpod
class CurrentIndex extends _$CurrentIndex {
  @override
  int build(Chapter chapter) {
    final incognitoMode = ref.watch(incognitoModeStateProvider);
    if (incognitoMode) return 0;
    return ref
        .read(readerControllerProvider(chapter: chapter).notifier)
        .getPageIndex();
  }

  void setCurrentIndex(int currentIndex) {
    state = currentIndex;
  }
}

BoxFit getBoxFit(ScaleType scaleType) {
  return switch (scaleType) {
    ScaleType.fitHeight => BoxFit.fitHeight,
    ScaleType.fitWidth => BoxFit.fitWidth,
    ScaleType.fitScreen => BoxFit.contain,
    ScaleType.originalSize => BoxFit.cover,
    ScaleType.smartFit => BoxFit.contain,
    _ => BoxFit.cover,
  };
}

@riverpod
class ReaderController extends _$ReaderController
    with ChapterControllerMixin, ChapterReaderSettingsMixin {
  @override
  KeepAliveLink build({required Chapter chapter}) {
    _sessionChapter = chapterRepository.resolveForReading(chapter);
    ref.onDispose(chapterRepository.retainForReading(this.chapter));
    _keepAliveLink = ref.keepAlive();
    return _keepAliveLink!;
  }

  Chapter? _sessionChapter;
  @override
  Chapter get chapter => _sessionChapter ?? super.chapter;

  KeepAliveLink? _keepAliveLink;
  KeepAliveLink? get keepAliveLink => _keepAliveLink;

  // Keep incognitoMode as a final field so it is read from Isar only once.
  @override
  final bool incognitoMode = settingsRepository.current.incognitoMode!;

  // ---------------------------------------------------------------------------
  // Reader-specific settings
  // ---------------------------------------------------------------------------

  ReaderMode getReaderMode() {
    final personalReaderModeList =
        getIsarSetting().personalReaderModeList ?? [];
    final personalReaderMode = personalReaderModeList.where(
      (element) => element.mangaId == getManga().id,
    );
    if (personalReaderMode.isNotEmpty) {
      return personalReaderMode.first.readerMode;
    }
    return ref.read(defaultReadingModeStateProvider);
  }

  /// [save] stores the mode for this series, as a pick does, unless it is the
  /// default, which clears the series' own; opening a chapter in its current
  /// mode stores nothing, so later changes to the default still apply to the
  /// series.
  void setReaderMode(ReaderMode newReaderMode, {bool save = true}) {
    if (!save) return;
    List<PersonalReaderMode>? personalReaderModeLists = [];
    for (var personalReaderMode
        in getIsarSetting().personalReaderModeList ?? []) {
      if (personalReaderMode.mangaId != getManga().id) {
        personalReaderModeLists.add(personalReaderMode);
      }
    }
    // The default itself is no override: the series follows it again.
    if (newReaderMode != ref.read(defaultReadingModeStateProvider)) {
      personalReaderModeLists.add(
        PersonalReaderMode()
          ..mangaId = getManga().id
          ..readerMode = newReaderMode,
      );
    }
    settingsRepository.update(
      (s) => s.personalReaderModeList = personalReaderModeLists,
    );
    onSettingsMutated();
  }

  // ---------------------------------------------------------------------------
  // Page tracking
  // ---------------------------------------------------------------------------

  int? _cachedPageLength;
  int getCachedPageLength([List fallback = const []]) {
    return _cachedPageLength ??= getPageLength(fallback);
  }

  // A read chapter holds its start, so only a re-read in progress resumes.
  int getPageIndex() =>
      incognitoMode ? 0 : resumePageIndex(chapter.lastPageRead);

  int getPageLength(List pages) {
    return pages.length;
  }

  int? _lastSavedIndex;

  // Once the last page has been shown, the rest of this viewing saves nothing:
  // the chapter keeps its start as the position.
  bool _viewingFinished = false;

  /// Set while nothing of the chapter but its end has been on screen, where
  /// turning back from the next chapter opened it: that says nothing of
  /// where the reader is in it, nor that it was read.
  bool onlyEndShown = false;

  void setPageIndex(
    int newIndex,
    bool save, [
    List pageUrlsFallback = const [],
  ]) {
    if (_viewingFinished || onlyEndShown || incognitoMode) return;
    final pageLength = getCachedPageLength(pageUrlsFallback);
    if (pageLength == 0 || (!save && newIndex == _lastSavedIndex)) return;
    _lastSavedIndex = newIndex;
    final isRead = reachedChapterEnd(newIndex, pageLength);
    if (isRead || save) {
      void executeSave() {
        if (_viewingFinished || incognitoMode || !ref.mounted) return;
        _viewingFinished = isRead;
        final wasRead = chapter.isRead ?? false;
        final autoReadDuplChap = ref.read(
          autoReadDuplicateChaptersStateProvider,
        );
        final now = DateTime.now().millisecondsSinceEpoch;
        final List<Chapter> siblings = [];
        if (isRead && !wasRead && autoReadDuplChap) {
          for (final c in chapter.manga.value?.copiesOf(chapter) ?? []) {
            if (c.isRead ?? false) continue;
            c.isRead = true;
            c.lastPageRead = '1';
            c.updatedAt = now;
            siblings.add(c);
          }
        }
        final chap = chapter;
        chapterRepository.writeTransaction(() {
          chap.isRead = wasRead || isRead;
          chap.lastPageRead = isRead ? '1' : (newIndex + 1).toString();
          chap.updatedAt = now;
          chapterRepository.putProgressSync(chap);
          if (siblings.isNotEmpty) chapterRepository.putAllSync(siblings);
        });
        if (isRead && !wasRead) {
          chapter.updateTrackChapterRead(ref);
          if (ref.read(deleteDownloadAfterReadingStateProvider)) {
            // Not now: the reader still shows this chapter, and may still
            // show the earlier ones it keeps loaded.
            final target = chapterToDeleteAfterReading(
              getManga().getChapterListForReading(),
              chapter,
              slot: ref.read(deleteAfterReadingSlotStateProvider),
              deleteBookmarked: ref.read(
                deleteBookmarkedAfterReadingStateProvider,
              ),
            );
            if (target != null) PendingDownloadDeletions.add(target);
          }
        }
      }

      if (save) {
        executeSave();
      } else {
        Future.microtask(executeSave);
      }
      return;
    }
  }
}
