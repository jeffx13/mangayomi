import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/next_downloads.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// Queues what Download ahead asks for after [chapter], if the title is in the
/// library and [chapter] is downloaded.
Future<void> downloadAhead(WidgetRef ref, Chapter chapter) async {
  final settings = settingsRepository.current;
  final manga = chapter.manga.value;
  final count =
      (manga?.itemType == ItemType.anime
          ? settings.downloadAheadWhileWatching
          : settings.downloadAheadWhileReading) ??
      0;
  if (count <= 0 ||
      manga == null ||
      manga.favorite != true ||
      (manga.isLocalArchive ?? false)) {
    return;
  }
  final chapters = selectDownloadAhead(
    manga.getChapterListForReading(toDownload: true),
    chapter,
    count: count,
    downloads: downloadRepository.getAll(),
  );
  if (chapters.isEmpty) return;
  // The reader may be left before the write is done.
  final container = ProviderScope.containerOf(ref.context, listen: false);
  await downloadRepository.enqueueAll(chapters, byItself: true);
  restartQueue(container);
}
