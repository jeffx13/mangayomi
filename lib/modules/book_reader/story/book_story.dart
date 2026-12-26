import 'dart:async';
import 'dart:isolate';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/book_reader/section_text.dart';
import 'package:mangayomi/modules/book_reader/story/story_sheet.dart';
import 'package:mangayomi/modules/book_reader/story/story_text.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/web_chapter_files.dart';

/// The text up to the page, and where the page ends.
typedef StoryUpTo = ({
  List<StorySection> sections,
  List<StoryPart> parts,
  Map<String, dynamic> end,
  int offset,
  int? chapter,

  /// Whether nothing before it is missing: of a web novel only the chapters on
  /// the device are known.
  bool whole,
});

/// Who a name is and the story so far, for one reading.
class BookStory {
  BookStory(
    this.book,
    this.page,
    this.context,
    this.ref, {
    required this.changed,
    required this.findPlaces,
    required this.lastRead,
  });

  final OpenBook book;
  final BookPage page;
  final BuildContext context;
  final WidgetRef ref;
  final VoidCallback changed;

  /// Searches for a name as far as the page at [upTo].
  final void Function(String name, Map<String, dynamic> upTo) findPlaces;

  /// When the title was last read, before this reading.
  final DateTime? lastRead;

  /// Whether the story so far is offered under the page.
  bool offered = false;

  bool _device = false;
  bool _opened = false;

  /// As History has it now, which a reading soon writes over.
  static DateTime? readBefore(OpenBook book) {
    final date = int.tryParse(
      historyRepository.findFirstByMangaId(book.manga.id)?.date ?? '',
    );
    return date == null ? null : DateTime.fromMillisecondsSinceEpoch(date);
  }

  /// Switched on, with someone to answer.
  bool get on =>
      ref.read(learningProvider).askStory &&
      (_device || askServiceId(ref.read(bookReaderOptionsProvider)).isNotEmpty);

  /// Whole weeks since it was last read; 0 under two of them.
  int get weeksAway {
    final last = lastRead;
    final days = last == null ? 0 : DateTime.now().difference(last).inDays;
    return days < 14 ? 0 : days ~/ 7;
  }

  Future<void> opened() async {
    // A book opens anew where its writing direction changes.
    if (_opened || !ref.read(learningProvider).askStory) return;
    _opened = true;
    _device = await deviceModelState() == 'available';
    if (!context.mounted) return;
    offered = on && weeksAway > 0;
    changed();
  }

  /// The offer goes with the next page turn.
  void turned() => offered = false;

  void showStory() => _show(null);

  void showWho(String name) => _show(name);

  void _show(String? name) {
    offered = false;
    changed();
    final voice = NovelTtsService.instance..wait();
    unawaited(showStorySheet(context, this, name).then((_) => voice.goOn()));
  }

  /// Null where the page has no text to give.
  Future<StoryUpTo?> upTo() async {
    final got = await page.ask('storyText', [book.web]);
    final info = book.info;
    if (got is! Map || info == null) return null;
    final current = (got['index'] as num).toInt();
    final earlier = book.web ? await _earlier(current) : null;
    final sections = [
      ...?earlier,
      for (final s in (got['sections'] as List).cast<List>())
        (
          section: (s[0] as num).toInt(),
          text: s[1] as String,
          length: (s[2] as num).toInt(),
        ),
    ];
    final parts = storyParts(sections, info.starts, chapterStarts(info.ticks));
    if (parts.isEmpty) return null;
    return (
      sections: sections,
      parts: parts,
      end: {'index': current, 'cfi': got['cfi']},
      offset: sections.lastOrNull?.text.length ?? 0,
      chapter: parts.last.chapter,
      whole: earlier == null || earlier.length == current,
    );
  }

  /// A web novel's chapters before [current] that are on the device: the
  /// downloaded ones and those read.
  Future<List<StorySection>> _earlier(int current) async {
    final found = <int>[];
    final pages = <String>[];
    final cache = ChapterCache();
    for (var i = 0; i < current && i < book.rows.length; i++) {
      final row = book.rows[i];
      final folder = await downloadedTextDirectory(row);
      final text =
          (folder == null ? null : await readDownloadedChapter(folder)) ??
          await cache.getText(row);
      if (text == null) continue;
      found.add(i);
      pages.add(text);
    }
    final texts = await _textsOf(pages);
    return [
      for (final (at, i) in found.indexed)
        (section: i, text: texts[at], length: texts[at].length),
    ];
  }

  static Future<List<String>> _textsOf(List<String> pages) async =>
      pages.isEmpty
      ? const []
      : Isolate.run(() => [for (final page in pages) SectionText(page).text]);
}
