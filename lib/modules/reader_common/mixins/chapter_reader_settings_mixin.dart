import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_controller_mixin.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

/// Bookmarks, auto-scroll and page mode of the manga and novel readers.
mixin ChapterReaderSettingsMixin on ChapterControllerMixin {
  @protected
  void onSettingsMutated() {}

  // In incognito too: the reader's own mark, not a trace of what was read.
  bool toggleBookmark() {
    final bookmarked = !getChapterBookmarked();
    chapter.isBookmarked = bookmarked;
    chapterRepository.setBookmarked(chapter.id!, bookmarked);
    return bookmarked;
  }

  bool getChapterBookmarked() {
    return chapterRepository.getById(chapter.id!).isBookmarked!;
  }

  /// Whether it is on and its speed, `(false, 10)` for a title never set.
  (bool, double) autoScrollValues() {
    final autoScrollPagesList = getIsarSetting().autoScrollPages ?? [];
    final autoScrollPages = autoScrollPagesList.where(
      (element) => element.mangaId == getManga().id,
    );
    if (autoScrollPages.isNotEmpty) {
      return (
        autoScrollPages.first.autoScroll ?? false,
        autoScrollPages.first.pageOffset ?? 10,
      );
    }
    return (false, 10);
  }

  void setAutoScroll(bool value, double offset) {
    List<AutoScrollPages>? autoScrollPagesList = [];
    for (var autoScrollPages in getIsarSetting().autoScrollPages ?? []) {
      if (autoScrollPages.mangaId != getManga().id) {
        autoScrollPagesList.add(autoScrollPages);
      }
    }
    autoScrollPagesList.add(
      AutoScrollPages()
        ..mangaId = getManga().id
        ..pageOffset = offset
        ..autoScroll = value,
    );
    settingsRepository.update((s) => s.autoScrollPages = autoScrollPagesList);
    onSettingsMutated();
  }

  PageMode getPageMode() {
    final personalPageModeList = getIsarSetting().personalPageModeList ?? [];
    final personalPageMode = personalPageModeList.where(
      (element) => element.mangaId == getManga().id,
    );
    if (personalPageMode.isNotEmpty) {
      return personalPageMode.first.pageMode;
    }
    return PageMode.onePage;
  }

  void setPageMode(PageMode newPageMode) {
    List<PersonalPageMode>? personalPageModeLists = [];
    for (var personalPageMode in getIsarSetting().personalPageModeList ?? []) {
      if (personalPageMode.mangaId != getManga().id) {
        personalPageModeLists.add(personalPageMode);
      }
    }
    personalPageModeLists.add(
      PersonalPageMode()
        ..mangaId = getManga().id
        ..pageMode = newPageMode,
    );
    settingsRepository.update(
      (s) => s.personalPageModeList = personalPageModeLists,
    );
    onSettingsMutated();
  }
}
