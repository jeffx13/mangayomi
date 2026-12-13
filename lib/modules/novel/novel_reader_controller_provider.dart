import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/novel/utils/chapter_finished.dart';
import 'package:mangayomi/modules/novel/utils/novel_progress.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_reader_settings_mixin.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_controller_mixin.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'novel_reader_controller_provider.g.dart';

@riverpod
class NovelReaderController extends _$NovelReaderController
    with ChapterControllerMixin, ChapterReaderSettingsMixin {
  @override
  void build({required Chapter chapter}) {
    _sessionChapter = chapterRepository.resolveForReading(chapter);
    ref.onDispose(chapterRepository.retainForReading(this.chapter));
  }

  Chapter? _sessionChapter;
  bool _finished = false;
  @override
  Chapter get chapter => _sessionChapter ?? super.chapter;

  // Keep incognitoMode as a final field (read once, not on every access).
  @override
  final bool incognitoMode = settingsRepository.current.incognitoMode!;

  // ---------------------------------------------------------------------------
  // Reader mode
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
    return settingsRepository.current.novelPagedByDefault == true
        ? ReaderMode.ltr
        : ReaderMode.verticalContinuous;
  }

  void setReaderMode(ReaderMode newReaderMode) {
    List<PersonalReaderMode>? personalReaderModeLists = [];
    for (var personalReaderMode
        in getIsarSetting().personalReaderModeList ?? []) {
      if (personalReaderMode.mangaId != getManga().id) {
        personalReaderModeLists.add(personalReaderMode);
      }
    }
    personalReaderModeLists.add(
      PersonalReaderMode()
        ..mangaId = getManga().id
        ..readerMode = newReaderMode,
    );
    settingsRepository.updateLocalState(
      (s) => s.personalReaderModeList = personalReaderModeLists,
    );
    onSettingsMutated();
  }

  // ---------------------------------------------------------------------------
  // Scroll-position tracking
  // ---------------------------------------------------------------------------

  /// [of] is another chapter than this one, when read-aloud continues in the
  /// background.
  void setChapterOffset(
    double newOffset,
    double maxOffset,
    bool save, {
    Chapter? of,
  }) {
    if (incognitoMode || (of == null && _finished)) return;
    final finished = readToEnd(newOffset, maxOffset);
    if (!finished && !save) return;
    final ch = of ?? chapter;
    final wasRead = ch.isRead == true;
    if (finished) {
      // Read to its end: it reopens at the start, and this viewing stops
      // saving places.
      if (of == null) _finished = true;
      ch.isRead = true;
      ch.lastPageRead = '0';
    } else {
      ch.lastPageRead = savedPosition(newOffset, maxOffset);
    }
    chapterRepository.save(ch);
    if (!finished) return;
    if (!wasRead) ch.updateTrackChapterRead(ref);
    afterWebChapterFinished(ch);
  }
}
