import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' show Request;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/title/providers/export_metadata.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/download_manager/download_live.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/download_manager/m_downloader.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/http/request_headers.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:path/path.dart' as p;

/// Where a chapter's download goes, and what its series is asked with.
class DownloadPlace {
  DownloadPlace._({
    required this.chapter,
    required this.manga,
    required this.mangaDirectory,
    required this.chapterDirectory,
    required this.name,
    required this.namedById,
    required this.headers,
    required this.storage,
  });

  final Chapter chapter;
  final Manga manga;
  final Directory mangaDirectory;

  /// The chapter's pages, or an episode's subtitles.
  final Directory chapterDirectory;

  /// What the chapter's files are named.
  final String name;

  /// Whether [name] holds the id, another chapter having the plain one.
  final bool namedById;

  /// The source's headers; none for a local title.
  final Map<String, String>? headers;

  final StorageProvider storage;

  /// Makes the folders of [chapter]'s download and writes its series' details
  /// there.
  static Future<DownloadPlace> of(Ref ref, Chapter chapter) async {
    final storage = StorageProvider();
    await storage.requestPermission();
    final manga = chapter.manga.value!;
    final mangaDirectory = (await storage.getMangaMainDirectory(chapter))!;
    await storage.createDirectorySafely(mangaDirectory.path);
    final headers = (manga.isLocalArchive ?? false)
        ? null
        : ref.read(
            headersProvider(
              source: manga.source!,
              lang: manga.lang!,
              sourceId: manga.sourceId,
            ),
          );
    await exportMangaMetadata(
      manga: manga,
      directory: mangaDirectory,
      headers: headers,
      onlyIfMissing: true,
      // A remote cover must not hold the download slot: it is fetched once
      // the chapter is done, with a page standing in for it until then.
      fetchCover: false,
    );
    // Stored on the record, so a retry or resume keeps the name.
    final record = downloadRepository.getById(chapter.id!);
    if (record != null && record.namedById == null) {
      record.namedById = downloadNamedById(chapter);
      await downloadRepository.save(record);
    }
    final name = downloadName(chapter);
    final Directory chapterDirectory;
    if (manga.itemType == ItemType.anime) {
      chapterDirectory = Directory(p.join(mangaDirectory.path, name));
    } else {
      chapterDirectory = (await storage.getMangaChapterDirectory(
        chapter,
        mangaMainDirectory: mangaDirectory,
      ))!;
      await storage.createDirectorySafely(chapterDirectory.path);
    }
    return DownloadPlace._(
      chapter: chapter,
      manga: manga,
      mangaDirectory: mangaDirectory,
      chapterDirectory: chapterDirectory,
      name: name,
      namedById: record?.namedById ?? false,
      headers: headers,
      storage: storage,
    );
  }
}

/// One chapter's download once it has its slot: what its kind of title asks
/// the source for, and how that is saved.
abstract class ChapterDownload {
  ChapterDownload(
    this.ref,
    this.place, {
    required this.shouldStop,
    required this.stopped,
  });

  final Ref ref;
  final DownloadPlace place;

  /// Asked while files are written: paused, cancelled or off Wi-Fi.
  final bool Function() shouldStop;

  /// Asked between steps: also whether the connection is gone.
  final Future<bool> Function() stopped;

  Chapter get chapter => place.chapter;
  Manga get manga => place.manga;

  /// Asks the source what there is to fetch.
  Future<void> prepare();

  /// Saves it; false where it was stopped on the way, and stays queued.
  Future<bool> fetch();

  /// What is done with the files once all of them are there.
  Future<void> pack() async {}

  Future<void> _writes = Future.value();
  int _percent = -1;
  var _writtenAt = DateTime.fromMillisecondsSinceEpoch(0);

  /// Over once every progress [report] has been written.
  Future<void> get written => _writes;

  /// Writes [progress] after those before it.
  void report(DownloadProgress progress) {
    if (!progress.isCompleted) noteDownloadProgress(chapter.id!, progress);
    _writes = _writes.then((_) => setProgress(progress));
  }

  Future<void> setProgress(DownloadProgress progress) async {
    if (progress.isCompleted) await pack();
    final percent = progress.completed == 0 || progress.total == 0
        ? 0
        : (progress.completed / progress.total * 100).toInt();
    // Progress comes with every network chunk: writing each one floods the UI
    // isolate with transactions.
    final now = DateTime.now();
    if (!progress.isCompleted &&
        (percent == _percent ||
            now.difference(_writtenAt).inMilliseconds < 500)) {
      return;
    }
    _percent = percent;
    _writtenAt = now;
    if (progress.total != 0) {
      await downloadRepository.change(
        chapter.id!,
        (record) => record
          ..succeeded = percent
          ..total = 100
          ..failed = 0
          ..isDownload = progress.isCompleted,
      );
    }
  }

  Future<void> finish() =>
      setProgress(DownloadProgress(1, 1, manga.itemType, isCompleted: true));

  /// Saves [files], counting the [kept] ones an earlier attempt left, so a
  /// resumed chapter goes on from where it was.
  Future<void> fetchFiles(
    List<PageUrl> files, {
    int kept = 0,
    List<Track>? subtitles,
    Map<String, String>? subtitleHeaders,
  }) async {
    await MDownloader(
      chapter: chapter,
      pageUrls: files,
      subtitles: subtitles,
      headers: subtitleHeaders,
      subDownloadDir: place.chapterDirectory.path,
      shouldStop: shouldStop,
    ).download(
      (progress) => report(
        DownloadProgress(
          kept + progress.completed,
          kept + progress.total,
          manga.itemType,
          isCompleted: progress.isCompleted,
          bytes: progress.bytes,
          totalBytes: progress.totalBytes,
        ),
      ),
    );
    await written;
  }

  /// Keeps what is downloaded out of Android's gallery.
  Future<void> keepOutOfGallery() async {
    final downloads = (await place.storage.getDirectory())!;
    await place.storage.createDirectorySafely(downloads.path);
    final mark = File(p.join(downloads.path, '.nomedia'));
    if (isAndroid && !await mark.exists()) await mark.create();
  }
}

/// [url], to be saved as [fileName], with what reading it would send, cookies
/// too.
Future<PageUrl> requestOf(
  String url,
  Map<String, String> headers, {
  required String fileName,
}) async {
  final request = Request('GET', Uri.parse(url))..headers.addAll(headers);
  await MCookieManager(null).interceptRequest(request: request);
  return PageUrl(url, headers: Map.of(request.headers), fileName: fileName);
}
