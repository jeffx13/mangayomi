import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/services/isolate_service.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/archive_reader/providers/archive_reader_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'get_chapter_pages.g.dart';

/// The chapter's source is not among the installed extensions.
class SourceNotInstalled implements Exception {
  const SourceNotInstalled();

  @override
  String toString() => localizedMessage((l) => l.source_not_added);
}

class GetChapterPagesModel {
  Directory? path;
  List<PageUrl> pageUrls = [];
  List<bool> isLocaleList = [];
  List<Uint8List?> archiveImages = [];
  // Parallel to archiveImages: the real on-disk path for pages that are
  // standalone files (local image-folder chapters), so they never have to be
  // read into memory just to get a path back out. Null for every page that
  // isn't a plain folder page (archive entries, downloaded/remote pages).
  List<String?> localImagePaths = [];
  List<UChapDataPreload> uChapDataPreload;
  GetChapterPagesModel({
    required this.path,
    required this.pageUrls,
    required this.isLocaleList,
    required this.archiveImages,
    required this.uChapDataPreload,
    required this.localImagePaths,
  });
}

/// Where readers unpack archive pages; [clearArchivePages] leaves it alone.
Future<Directory> _archivePagesRoot() async => Directory(
  p.join((await getTemporaryDirectory()).path, 'archive_pages', 'live'),
);

/// Moves the last run's unpacked pages out of the readers' way, at once.
/// Called before the app starts, so no reader is using them yet.
Future<void> setAsideArchivePages() async {
  try {
    final live = await _archivePagesRoot();
    if (await live.exists()) {
      await live.rename(
        p.join(
          live.parent.path,
          'old-${DateTime.now().microsecondsSinceEpoch}',
        ),
      );
    }
  } catch (_) {
    // Cleared on a later start.
  }
}

/// Deletes the unpacked pages set aside, which Windows never purges from its
/// temp folder. A reader opening an archive meanwhile is left alone.
Future<void> clearArchivePages() async {
  try {
    final all = (await _archivePagesRoot()).parent;
    if (!await all.exists()) return;
    await for (final entry in all.list()) {
      if (p.basename(entry.path) == 'live') continue;
      try {
        await entry.delete(recursive: true);
      } catch (_) {
        // A file still held open goes on a later start.
      }
    }
  } catch (_) {}
}

/// A folder for the pages of one archive, named for the file and its state so
/// a replaced archive never reads the old pages.
Future<Directory> _archivePagesDirectory(String archivePath) async {
  final stat = await FileStat.stat(archivePath);
  final key =
      '$archivePath|${stat.size}|${stat.modified.millisecondsSinceEpoch}';
  final directory = Directory(
    p.join((await _archivePagesRoot()).path, keyToMd5(key)),
  );
  await directory.create(recursive: true);
  return directory;
}

@riverpod
Future<GetChapterPagesModel> getChapterPages(
  Ref ref, {
  required Chapter chapter,
}) async {
  final keepAlive = ref.keepAlive();
  try {
    Directory? path;
    List<PageUrl> pageUrls = [];
    List<bool> isLocaleList = [];
    final incognitoMode = ref.read(incognitoModeStateProvider);
    final storageProvider = StorageProvider();
    final mangaDirectory = await storageProvider.getMangaMainDirectory(chapter);
    path = await storageProvider.getMangaChapterDirectory(
      chapter,
      mangaMainDirectory: mangaDirectory,
    );

    List<Uint8List?> archiveImages = [];
    bool pagesFromCache = false;
    final isLocalArchive = (chapter.archivePath ?? '').isNotEmpty;
    final resolvedArchivePath = isLocalArchive
        ? await resolveLocalArchivePath(chapter.archivePath!)
        : null;
    // A file iCloud Drive keeps off the device is downloaded first; a failure
    // shows as the file not being read, below.
    if (resolvedArchivePath != null) await bringLocalFile(resolvedArchivePath);

    // A downloaded chapter has to open from disk, not from its source. Finding
    // the local copy before any network call is what lets it open with the
    // extension uninstalled, the site down, or no connection at all: getPageList
    // used to run first and its failure took the whole chapter down even though
    // every page was already on disk.
    final downloaded = isLocalArchive
        ? null
        : await findDownloadedChapter(chapter);
    if (downloaded?.pagesDirectory != null) path = downloaded!.pagesDirectory;

    if (!chapter.manga.value!.isLocalArchive!) {
      final chapterCache = ChapterCache();
      final cachedPages = downloaded == null
          ? await chapterCache.getPageListFromCache(chapter)
          : null;

      if (cachedPages != null && cachedPages.isNotEmpty) {
        pagesFromCache = true;
        pageUrls = cachedPages;
      } else if (downloaded == null) {
        // Only ask the source when there is nothing on disk to read. The
        // extension is also resolved here rather than above, so a missing one
        // can't take down a chapter that never needed it.
        final source = getSource(
          chapter.manga.value!.lang!,
          chapter.manga.value!.source!,
          chapter.manga.value!.sourceId,
          installedOnly: true,
        );
        if (source == null) throw const SourceNotInstalled();
        pageUrls = await getIsolateService.get<List<PageUrl>>(
          url: chapter.url!,
          source: source,
          serviceType: 'getPageList',
          proxyServer: ref.read(androidProxyServerStateProvider),
        );
      }
    }

    final chapterModel = GetChapterPagesModel(
      path: path,
      pageUrls: pageUrls,
      isLocaleList: isLocaleList,
      archiveImages: archiveImages,
      uChapDataPreload: [],
      localImagePaths: <String?>[],
    );

    final archivePath = isLocalArchive
        ? resolvedArchivePath
        : downloaded?.archive?.path;

    if (pageUrls.isNotEmpty || archivePath != null || downloaded != null) {
      if (archivePath != null) {
        final local = await ref.read(
          getArchiveDataFromFileProvider(archivePath).future,
        );
        // Archive entries are written to files once, so the extracted bytes
        // are not held for the whole reading session; archiveImages and
        // localImagePaths stay parallel to isLocaleList, so index i always
        // refers to the same page across all three lists.
        final pagesDirectory = await _archivePagesDirectory(archivePath);
        final images = local.images!;
        for (var i = 0; i < images.length; i++) {
          final image = images[i];
          final bytes = image.image;
          final file = bytes == null
              ? null
              : await cacheImageBytesToTempFile(
                  directory: pagesDirectory,
                  baseName: padIndex(i),
                  extension: detectImageExtension(bytes),
                  bytesProvider: () => bytes,
                );
          archiveImages.add(null);
          chapterModel.localImagePaths.add(image.path ?? file?.path);
          isLocaleList.add(true);
        }
      } else {
        // With no urls from the cache and none from the source, the folder on
        // disk is the only thing that knows how many pages there are. Each
        // page on disk carries its file, found here once, so that nothing
        // looks it up again while the reader builds the page.
        final pageFiles = downloaded?.pageFiles ?? const <File>[];
        final pageCount = pageUrls.isNotEmpty
            ? pageUrls.length
            : pageFiles.length;
        for (var i = 0; i < pageCount; i++) {
          archiveImages.add(null);
          final file = i < pageFiles.length
              ? pageFiles[i]
              : path == null
              ? null
              : await findDownloadedPageFileAsync(path, i);
          chapterModel.localImagePaths.add(file?.path);
          isLocaleList.add(file != null);
        }
      }
      // The reader indexes pageUrls, isLocaleList and archiveImages together,
      // so the three have to agree: local pages carry no url, and an archive
      // is the authority on how many pages the chapter actually has.
      if (pageUrls.length > isLocaleList.length) {
        pageUrls.removeRange(isLocaleList.length, pageUrls.length);
      } else {
        for (var i = pageUrls.length; i < isLocaleList.length; i++) {
          pageUrls.add(PageUrl(""));
        }
      }
      if (!incognitoMode &&
          !pagesFromCache &&
          downloaded == null &&
          pageUrls.isNotEmpty) {
        await ChapterCache().putPageListToCache(chapter, pageUrls);
      }
      for (var i = 0; i < pageUrls.length; i++) {
        chapterModel.uChapDataPreload.add(
          UChapDataPreload(
            chapter,
            path,
            pageUrls[i],
            isLocaleList[i],
            archiveImages[i],
            i,
            chapterModel,
            i,
            localImagePath: i < chapterModel.localImagePaths.length
                ? chapterModel.localImagePaths[i]
                : null,
          ),
        );
      }
    }
    keepAlive.close();
    return chapterModel;
  } catch (e) {
    keepAlive.close();
    rethrow;
  }
}
