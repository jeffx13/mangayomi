import 'dart:convert';

import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart'
    show isBookFile;
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;

/// Only the page can read a Kindle or FB2 book's title, author and cover.
Future<void> takeBookDetails(
  OpenBook book,
  BookPage page,
  String title,
  String author,
) async {
  if (book.web || book.epubPath != null) return;
  List<int>? cover;
  if (book.manga.customCoverImage == null) {
    try {
      final result = await page.web?.callAsyncJavaScript(
        functionBody: 'return await globalThis.reader.details()',
      );
      final data = (result?.value as Map?)?['cover'];
      if (data is String && data.isNotEmpty) cover = base64Decode(data);
    } catch (e) {
      AppLogger.log('book reader: cover: $e', logLevel: LogLevel.warning);
    }
  }
  // On the title as stored now: a scan or a sync may have changed it.
  final id = book.manga.id;
  final manga = id == null ? null : mangaRepository.findById(id);
  if (manga == null) return;
  var changed = false;
  // A book on its own in the folder that the scan named after its file.
  final link = manga.link ?? '';
  if (title.isNotEmpty &&
      isBookFile(link) &&
      manga.name == p.basenameWithoutExtension(link)) {
    manga.name = title;
    changed = true;
  }
  if ((manga.author ?? '').isEmpty && author.isNotEmpty) {
    manga.author = author;
    changed = true;
  }
  if (manga.customCoverImage == null && cover != null) {
    manga.customCoverImage = cover;
    changed = true;
  }
  if (changed) await mangaRepository.save(manga);
}
