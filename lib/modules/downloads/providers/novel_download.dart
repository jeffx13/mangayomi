import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/downloads/providers/chapter_download.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/services/web_chapter_files.dart';
import 'package:mangayomi/services/web_chapter_html.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:path/path.dart' as p;

/// A novel chapter's text, saved with the pictures it shows.
class NovelDownload extends ChapterDownload {
  NovelDownload(
    super.ref,
    super.place, {
    required super.shouldStop,
    required super.stopped,
  });

  Source? _source() => getSource(
    manga.lang!,
    manga.source!,
    manga.sourceId,
    installedOnly: true,
  );

  @override
  Future<void> prepare() async {
    if (chapter.url == null) {
      throw localizedMessage((l10n) => l10n.no_pages_available);
    }
    // Reported as such, not as a failed null check.
    if (_source() == null) {
      throw localizedMessage((l10n) => l10n.source_not_added);
    }
  }

  @override
  Future<bool> fetch() async {
    final file = File(
      p.join(place.chapterDirectory.path, '${place.name}.html'),
    );
    if (!file.existsSync()) {
      final source = _source()!;
      final fetched = await sourceWorkers.getHtmlContent(
        source: source,
        name: manga.name!,
        url: chapter.url!,
        proxyServer: ref.read(androidProxyServerStateProvider),
      );
      // Marked failed, so it can be retried, rather than queued forever.
      if (fetched.trim().isEmpty) {
        throw localizedMessage((l10n) => l10n.download_empty_chapter);
      }
      if (shouldStop()) return false;
      final html = jsonEncode(
        await keepChapterImages(
          await resolveImageSources(
            fetched,
            chapterPageUrl(source.baseUrl, chapter.url),
          ),
          place.chapterDirectory,
          pictureFetcher(
            (url) => MClient.init().get(url, headers: place.headers),
            offline: () async => await connectionWait(false) != null,
          ),
        ),
      );
      if (shouldStop()) return false;
      // Moved into place whole, so a cut-off write never counts as done.
      final part = File('${file.path}.part');
      await part.writeAsString(html, flush: true);
      await part.rename(file.path);
    }
    await finish();
    return true;
  }
}
