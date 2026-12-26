import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/book_reader/book_place.dart';
import 'package:mangayomi/modules/book_reader/book_texts.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/services/web_chapter_html.dart'
    show rewriteImageSources;

class BookInfo {
  BookInfo(Map<String, dynamic> m)
    : toc = (m['toc'] as List? ?? const []).cast<Map>(),
      ticks = ticksIn(m),
      sectionIds = (m['sectionIds'] as List? ?? const []).cast<String>(),
      sectionHrefs = (m['sectionHrefs'] as List? ?? const []).cast<String>(),
      linear = (m['linear'] as List? ?? const []).cast<bool>(),
      starts = [
        for (final f in (m['starts'] as List? ?? const []).cast<num>())
          f.toDouble(),
      ],
      title = m['title'] as String? ?? '',
      language = m['language'] as String? ?? '',
      chinese = m['chinese'] == true,
      takesVertical = m['takesVertical'] == true,
      vertical = m['vertical'] == true,
      lastPage = m['lastPage'] as String?,
      rtl = m['dir'] == 'rtl',
      fixed = m['fixedLayout'] == true;

  final List<Map> toc;

  List<BookTick> ticks;
  final List<String> sectionIds;

  /// Each section's path in the book file, empty where it has none.
  final List<String> sectionHrefs;

  /// Whether each section is in the reading order (notes are not).
  final List<bool> linear;

  final List<double> starts;
  final String title;

  final String language;

  /// Whether it is Chinese, whatever it declares.
  final bool chinese;

  /// Whether it is Chinese or Japanese, which can be written down the page.
  final bool takesVertical;

  /// Whether it is written down the page by itself.
  final bool vertical;
  final String? lastPage;
  final bool rtl;

  /// Whether its pages are laid out fixed, like a picture book's.
  final bool fixed;
}

class OpenBook {
  OpenBook(this.reading, ProviderContainer providers)
    : opened = reading.chapter,
      webTexts = WebTexts(providers) {
    if (!opened.manga.isLoaded) opened.manga.loadSync();
  }

  /// Writes History, and says whether this is read in incognito.
  final NovelReaderController reading;

  final Chapter opened;
  late final Manga manga = opened.manga.value!;

  /// What its own look is kept under.
  late final lookKey = '${manga.id}';

  /// What its story so far is kept under: each volume of a title has its own.
  late final storyKey = web ? lookKey : '$lookKey-${rows.first.id}';

  late final bool web =
      (opened.archivePath ?? '').isEmpty && manga.isLocalArchive != true;

  final WebTexts webTexts;

  /// A book file's chapters, or all of a web novel's.
  List<Chapter> rows = const [];

  String? epubPath;

  /// Where a web chapter's pictures are fetched, once the server is up.
  String? picturesAt;

  BookInfo? info;

  /// The chapter each section belongs to: its own, or the previous one.
  List<Chapter> rowOfSection = const [];

  void opens(BookInfo info) {
    final byUrl = {for (final r in rows) r.url: r};
    var current = rows.first;
    // Sections before the first chapter (a cover) count as the first chapter.
    rowOfSection = [
      for (final (i, id) in info.sectionIds.indexed)
        current = web
            ? rows[i.clamp(0, rows.length - 1)]
            : byUrl[id] ?? current,
    ];
    this.info = info;
  }

  String get title =>
      info?.title.isNotEmpty == true ? info!.title : manga.name ?? '';

  int? get webChapters => web ? rows.length : null;

  String rowName(int index) =>
      index >= 0 && index < rows.length ? rows[index].name ?? '' : '';

  Future<String> sectionHtml(int index) async {
    final row = rows[index];
    final text = await webTexts.of(row);
    final pictures = picturesAt;
    // The app sends the source's headers; downloaded pictures are inline.
    final html = pictures == null
        ? text
        : await rewriteImageSources(text, (src) async {
            final scheme = Uri.tryParse(src)?.scheme;
            return scheme == 'http' || scheme == 'https'
                ? '$pictures${Uri.encodeQueryComponent(src)}'
                : null;
          });
    final title = const HtmlEscape().convert(row.name ?? '');
    return '<!DOCTYPE html><html><head><meta charset="utf-8"><title>$title</title></head><body>$html</body></html>';
  }
}
