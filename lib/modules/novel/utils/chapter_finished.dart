import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// What reading a web chapter to its end sets off besides marking it read:
/// its copies from other groups are read too when Auto-read duplicates is on,
/// and its download is queued for Delete after reading.
void afterWebChapterFinished(Chapter finished) {
  if (settingsRepository.current.autoReadDuplicateChapters ?? false) {
    for (final c in finished.manga.value?.copiesOf(finished) ?? <Chapter>[]) {
      if (c.isRead ?? false) continue;
      c.isRead = true;
      c.lastPageRead = '1';
      c.position = null;
      chapterRepository.save(c);
    }
  }
  queueDeleteAfterReading(finished);
}
