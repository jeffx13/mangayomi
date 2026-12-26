/// A download whose video is here and whose subtitles or comments are not:
/// what its row says, and fetching them without the video.
library;

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/danmaku_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/subtitle_download.dart';
import 'package:mangayomi/services/download_manager/video_choice.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/services/subtitles/subtitle_file.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';

/// What [chapters]' downloads lack, in words; null where they lack nothing.
String? missingExtras(AppLocalizations l10n, Iterable<Chapter> chapters) {
  final records = [
    for (final chapter in chapters) ?downloadRepository.getById(chapter.id!),
  ];
  return switch ((
    records.any((r) => r.subtitlesMissing ?? false),
    records.any((r) => r.commentsMissing ?? false),
  )) {
    (true, true) => l10n.download_extras_missing,
    (true, false) => l10n.download_subtitles_missing,
    (false, true) => l10n.download_danmaku_missing,
    _ => null,
  };
}

/// The episodes being fetched for.
final _fetching = ValueNotifier<Set<int>>(const {});

/// Fetches again what the downloads of [chapters] lack.
class FetchMissingButton extends ConsumerWidget {
  const FetchMissingButton(this.chapters, {super.key});

  final List<Chapter> chapters;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ValueListenableBuilder(
    valueListenable: _fetching,
    builder: (context, fetching, _) =>
        chapters.any((c) => fetching.contains(c.id))
        ? const Padding(
            padding: EdgeInsets.all(ShioriSpace.s12),
            child: ShioriLoading.inline(),
          )
        : IconButton(
            tooltip: context.l10n.retry,
            icon: const Icon(Symbols.refresh_rounded),
            onPressed: () async {
              final container = ProviderScope.containerOf(
                context,
                listen: false,
              );
              for (final chapter in chapters) {
                await fetchMissingExtras(container, chapter);
              }
            },
          ),
  );
}

Future<void> fetchMissingExtras(
  ProviderContainer container,
  Chapter chapter,
) async {
  final record = downloadRepository.getById(chapter.id!);
  final subtitles = record?.subtitlesMissing ?? false;
  final comments = record?.commentsMissing ?? false;
  if (!subtitles && !comments || _fetching.value.contains(chapter.id)) return;
  _fetching.value = {..._fetching.value, chapter.id!};
  try {
    final name = downloadName(chapter);
    Directory? folder;
    for (final directory in await downloadDirectories(chapter)) {
      if (File(p.join(directory.path, '$name.mp4')).existsSync()) {
        folder = directory;
        break;
      }
    }
    if (folder == null) return;
    final proxy = container.read(androidProxyServerStateProvider);
    if (subtitles &&
        await _fetchSubtitles(
          chapter,
          proxy,
          p.join(folder.path, '${name}_subtitles'),
        )) {
      await downloadRepository.change(
        chapter.id!,
        (record) => record.subtitlesMissing = null,
      );
    }
    if (comments) {
      final found = await danmakuToKeep(
        chapter,
        proxy,
        container.read(danmakuSearchFactoryProvider),
      );
      // A retry cut short again must not take away what is there.
      final had = found.failed
          ? await readSavedDanmaku(folder, name).catchError((_) => null)
          : null;
      if (found.comments.length >= (had?.length ?? 0)) {
        await saveDanmaku(found.comments, folder, name);
      }
      if (!found.failed) {
        await downloadRepository.change(
          chapter.id!,
          (record) => record.commentsMissing = null,
        );
      }
    }
  } catch (e, stack) {
    toastError(e, stack: stack, source: 'download extras');
  } finally {
    _fetching.value = {..._fetching.value}..remove(chapter.id);
  }
}

/// Asks the source for the video's subtitle files anew: its links may be old.
Future<bool> _fetchSubtitles(
  Chapter chapter,
  String proxy,
  String directory,
) async {
  final manga = chapter.manga.value!;
  final videos = await sourceWorkers.getVideoList(
    source: getSource(
      manga.lang!,
      manga.source!,
      manga.sourceId,
      installedOnly: true,
    )!,
    url: chapter.url!,
    proxyServer: proxy,
  );
  final choice = VideoDownloadChoice.fromIndex(
    settingsRepository.current.downloadVideoQuality,
  );
  final watched = videosInLanguageOf(videos, pickedQualityOf?.call(manga.id));
  final video =
      chooseVideoToDownload(watched, choice) ??
      chooseVideoToDownload(videos, choice) ??
      videos.first;
  final client = MClient.downloadClient(MClient.dohProvider);
  return downloadSubtitles(
    video.subtitles ?? const [],
    directory,
    (file) =>
        fetchSubtitle(file, client, video: video.url, headers: video.headers),
    (_) {},
  );
}
