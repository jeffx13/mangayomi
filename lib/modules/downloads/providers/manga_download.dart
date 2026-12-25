import 'dart:io';

import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/modules/downloads/providers/chapter_download.dart';
import 'package:mangayomi/modules/downloads/providers/convert_to_cbz.dart';
import 'package:mangayomi/modules/title/providers/export_metadata.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:path/path.dart' as p;

/// The pages of a manga chapter, as image files or packed into a CBZ.
class MangaDownload extends ChapterDownload {
  MangaDownload(
    super.ref,
    super.place, {
    required super.shouldStop,
    required super.stopped,
  });

  List<PageUrl> _pages = const [];

  String get _directory => place.chapterDirectory.path;

  @override
  Future<void> prepare() async {
    final value = await ref.read(
      getChapterPagesProvider(chapter: chapter).future,
    );
    if (value.pageUrls.isEmpty) {
      throw localizedMessage((l10n) => l10n.no_pages_available);
    }
    _pages = value.pageUrls;
  }

  @override
  Future<bool> fetch() async {
    final missing = <PageUrl>[];
    if (!await _packedBefore()) {
      await keepOutOfGallery();
      final headers = ref.read(
        headersProvider(
          source: manga.source!,
          lang: manga.lang!,
          sourceId: manga.sourceId,
        ),
      );
      for (var index = 0; index < _pages.length; index++) {
        var existing = findDownloadedPageFile(place.chapterDirectory, index);
        // An empty file is a page that never arrived.
        if (existing != null && existing.lengthSync() == 0) {
          existing.deleteSync();
          existing = null;
        }
        if (existing != null) continue;
        final page = _pages[index];
        missing.add(
          await requestOf(
            page.url.trim(),
            {...headers, ...?page.headers},
            // No extension: the real one is only known once the answer is in,
            // and every later lookup goes through findDownloadedPageFile.
            fileName: p.join(_directory, padIndex(index)),
          ),
        );
      }
    }
    if (missing.isEmpty) {
      await finish();
    } else {
      await fetchFiles(missing, kept: _pages.length - missing.length);
    }
    return true;
  }

  Future<bool> _packedBefore() async {
    File cbz(String name) =>
        File(p.join(place.mangaDirectory.path, '$name.cbz'));
    return (!place.namedById && await cbz('${chapter.name}').exists() ||
            await cbz(place.name).exists()) &&
        ref.read(saveAsCBZArchiveStateProvider);
  }

  @override
  Future<void> pack() async {
    await _takeCover();
    if (!ref.read(saveAsCBZArchiveStateProvider)) return;
    try {
      final number = ChapterRecognition().parseChapterNumber(
        manga.name!,
        chapter.name!,
      );
      await ref.read(
        convertToCBZProvider(
          _directory,
          place.mangaDirectory.path,
          place.name,
          // Every page, those already there too.
          List.generate(
            _pages.length,
            (index) => p.join(_directory, padIndex(index)),
          ),
          comicInfo: ComicInfoData(
            title: chapter.name,
            series: manga.name,
            number: number.toString(),
            writer: manga.author,
            penciller: manga.artist,
            summary: manga.description,
            genre: manga.genre?.join(', '),
            translator: chapter.scanlator,
            publishingStatusStr: manga.status.name,
          ),
        ).future,
      );
    } catch (error) {
      botToast(localizedMessage((l10n) => l10n.failed_to_create_cbz(error)));
    }
  }

  /// The first page stands in for a series that has no cover yet.
  Future<void> _takeCover() async {
    if (findMangaCoverFile(place.mangaDirectory) != null) return;
    if (!await place.chapterDirectory.exists()) return;
    final images = [
      await for (final entity in place.chapterDirectory.list())
        if (entity is File && isRecognizedImageFile(entity.path)) entity,
    ]..sort((a, b) => a.path.compareTo(b.path));
    if (images.isEmpty) return;
    await exportMangaCoverFromFile(
      directory: place.mangaDirectory,
      imageFile: images.first,
      onlyIfMissing: true,
      fromPage: true,
    );
  }
}
