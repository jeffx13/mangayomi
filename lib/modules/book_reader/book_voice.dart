import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/book_reader/book_auto_scroll.dart';

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_keeper.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/book_texts.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/book_reader/section_text.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/modules/read_aloud/sentences.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// [ReadAloud] reads on and holds where the voice is, past the reader's life.
class BookVoice {
  BookVoice(
    this.book,
    this.keeper,
    this.page,
    this.auto,
    this.context,
    this.ref, {
    required this.started,
  }) : _voice = ref.read(readAloudProvider.notifier);

  final OpenBook book;
  final BookKeeper keeper;
  final BookPage page;
  final BookAutoScroll auto;
  final BuildContext context;
  final WidgetRef ref;

  final VoidCallback started;

  // Kept for dispose, where ref no longer answers.
  final ReadAloud _voice;
  List<StreamSubscription<Object>> _events = const [];
  late final _pageTexts = PageTexts((i) => page.ask('sectionHtml', [i]));
  // While a place is looked at, the voice keeps its own.
  late final OpenReader _asReader = (
    finish: keeper.markRead,
    shown: () => keeper.visit == null ? keeper.row : null,
  );

  /// Counts the asks to read aloud, so only the last one still loading starts.
  int _asks = 0;

  void listen() {
    final tts = NovelTtsService.instance;
    _events = [
      tts.paragraphIndexStream.listen((_) => showSpoken()),
      tts.wordProgressStream.listen((_) => showSpoken()),
    ];
  }

  Spoken? get spoken {
    final now = ref.read(readAloudProvider);
    return now != null && identical(now.book.rows, book.rowOfSection)
        ? now
        : null;
  }

  void cancel() => _asks++;

  void stopped() {
    final at = _voice.stoppedAt;
    if (!keeper.voiceAway && at != null && at.chapterId == keeper.row?.id) {
      keeper.stoppedAt = at;
      keeper.save();
    }
    unawaited(page.call('ttsClear'));
  }

  Future<void> readAloud() async {
    if (keeper.stoppedAt case final stopped?
        when stopped.chapterId == keeper.row?.id) {
      return readAloudAt(stopped);
    }
    final at = await page.ask('textAt');
    final index = (at?['index'] as num?)?.toInt() ?? -1;
    await readFrom(
      index >= 0 ? index : (keeper.at?['index'] as num?)?.toInt(),
      '${at?['before'] ?? ''}',
      '${at?['after'] ?? ''}',
    );
  }

  Future<void> readAloudAt(HeardPlace heard) async {
    final (:chapterId, :place) = heard;
    final index = book.web
        ? book.rows.indexWhere((r) => r.id == chapterId)
        : book.info!.sectionIds.indexOf('${place['section']}');
    if (index < 0) {
      // A new edition dropped the section: from the page, then.
      keeper.stoppedAt = null;
      return readAloud();
    }
    await readFrom(
      index,
      '${place['before'] ?? ''}',
      '${place['after'] ?? ''}',
      sentence: true,
    );
  }

  /// A cover or a page of pictures has no text: on to the next section.
  Future<void> readFrom(
    int? index,
    String before,
    String after, {
    bool sentence = false,
  }) async {
    if (index == null) return;
    auto.stop();
    // Not on from its old place, as the lookup card closes.
    if (NovelTtsService.instance.waiting) {
      unawaited(NovelTtsService.instance.pause());
    }
    final ask = ++_asks;
    final said = _spokenBook();
    final from = after.isEmpty && before.isNotEmpty ? said.after(index) : index;
    final (int, SectionText)? found;
    try {
      found = from == null
          ? null
          : await firstReadable(from, said.after, said.textOf);
    } catch (e) {
      if (context.mounted && ask == _asks) {
        botToast(context.l10n.tts_error('$e'), second: 3);
      }
      return;
    }
    if (!context.mounted || ask != _asks) return;
    if (found == null) {
      botToast(context.l10n.book_nothing_to_read, second: 3);
      return;
    }
    final (at, text) = found;
    var (index: paragraph, :offset) = at == index
        ? text.placeOf(before, after)
        : (index: 0, offset: 0);
    if (sentence) {
      final starts = sentenceStarts(text.paragraphs[paragraph]);
      offset = starts[sentenceAt(starts, offset)];
    }
    keeper.visit = null; // read aloud from here is reading here
    unawaited(page.call('ttsClear'));
    started();
    unawaited(
      ref
          .read(readAloudProvider.notifier)
          .start(
            said,
            at,
            text,
            paragraph: paragraph,
            offset: offset,
            reader: _asReader,
            left: keeper.voiceLeft,
          ),
    );
    await _keepPageTexts();
  }

  /// The voice outlives the reader, so the closures take what they use and not this.
  SpokenBook _spokenBook() {
    final info = book.info!;
    final rows = book.rowOfSection;
    final chapters = book.webTexts;
    final pageTexts = _pageTexts;
    final path = book.epubPath;
    final hrefs = info.sectionHrefs;
    return SpokenBook(
      manga: book.manga,
      web: book.web,
      rows: rows,
      sectionIds: info.sectionIds,
      linear: info.linear,
      starts: info.starts,
      language: (book.web ? book.manga.lang : info.language) ?? '',
      incognito: book.reading.incognitoMode,
      textOf: book.web
          ? (i) => chapters.of(rows[i])
          : (i) => path == null || hrefs[i].isEmpty
                ? pageTexts.of(i)
                : epubText(path, hrefs[i]),
    );
  }

  /// iOS stops the page, not the voice, when the phone is locked.
  Future<void> _keepPageTexts() async {
    final now = spoken;
    if (now == null || book.web) return;
    for (
      int? i = now.book.after(now.section);
      i != null && context.mounted && spoken != null;
      i = now.book.after(i)
    ) {
      if (book.epubPath != null && book.info!.sectionHrefs[i].isNotEmpty) {
        continue;
      }
      try {
        await _pageTexts.of(i);
      } catch (_) {
        return; // asked for again when the voice gets there
      }
    }
  }

  /// Only when this reader's book is the one the voice reads.
  void meet() {
    final voice = ref.read(readAloudProvider.notifier);
    if (!voice.attach(_spokenBook(), _asReader, left: keeper.voiceLeft)) {
      keeper.voiceAway = false;
      return;
    }
    if (keeper.voiceAway) unawaited(page.call('ttsLeave'));
    showSpoken();
    unawaited(_keepPageTexts());
  }

  /// Not while the app is hidden: iOS holds a hidden page's calls back, to run them
  /// all on return.
  void showSpoken() {
    final now = spoken;
    if (now == null || appIsHidden) return;
    final at = NovelTtsService.instance.spoken;
    final (from, before) = now.text.placeIn(at.paragraphIndex);
    unawaited(
      page.call('ttsMark', [
        now.section,
        now.text.paragraphs[at.paragraphIndex],
        from,
        before,
        at.startOffset,
        at.endOffset,
      ]),
    );
  }

  void close() {
    for (final event in _events) {
      unawaited(event.cancel());
    }
    _pageTexts.close();
    NovelTtsService.instance.goOn();
    _voice.detach(_asReader);
  }
}
