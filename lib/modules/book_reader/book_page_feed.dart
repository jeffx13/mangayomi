import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_curl.dart';
import 'package:mangayomi/modules/book_reader/book_keeper.dart';
import 'package:mangayomi/modules/book_reader/book_load.dart';
import 'package:mangayomi/modules/book_reader/book_notes.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/book_page_options.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_translation.dart';
import 'package:mangayomi/modules/book_reader/book_web_source.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/learning_provider.dart';

class BookPageFeed {
  BookPageFeed(
    this.book,
    this.page,
    this.load,
    this.keeper,
    this.notes,
    this.translator,
    this.source,
    this.curl,
    this.context,
    this.ref,
  );

  final OpenBook book;
  final BookPage page;
  final BookLoad load;
  final BookKeeper keeper;
  final BookNotes notes;
  final BookTranslator translator;
  final BookWebSource source;

  final GlobalKey<BookCurlState> curl;
  final BuildContext context;
  final WidgetRef ref;

  /// The page keeps its text above what stands over its foot.
  final panelsKey = GlobalKey();
  double _panelsHeight = 0;

  String? _sent;
  Timer? _metricsTimer;

  /// The writing direction the page was opened with.
  (bool, bool) _writing = (false, false);

  Map<String, dynamic> _options() {
    final options = ref.read(bookReaderOptionsProvider).forBook(book.lookKey);
    return bookPageOptions(
      context,
      options,
      book,
      translation: translator.forPage(options),
      locked: readerLock.locked.value,
      panels: _panelsHeight,
      outdated: source.outdated,
      hardWords: ref.read(learningProvider).hardWords,
    );
  }

  /// Each change lays the book out again, so repeats are skipped.
  void send() {
    if (!load.ready || !context.mounted) return;
    final options = _options();
    final json = jsonEncode(options);
    if (json == _sent) return;
    // Pages are cut for one direction, so another opens the book again.
    final info = book.info!;
    if (_writingOf(options) != _writing &&
        (info.takesVertical || info.vertical)) {
      unawaited(open());
      curl.currentState?.changed();
      return;
    }
    _sent = json;
    unawaited(page.call('setOptions', [options]));
    curl.currentState?.changed();
  }

  /// Rotating moves the safe areas, and the keyboard animates every frame.
  void sendSoon() {
    _metricsTimer?.cancel();
    _metricsTimer = Timer(const Duration(milliseconds: 150), send);
  }

  (bool, bool) _writingOf(Map<String, dynamic> options) =>
      (options['vertical'] as bool, options['horizontal'] as bool);

  Future<void> open() async {
    final place = keeper.opening();
    final annotations = [
      for (final (a, i) in notes.all) {...a.toJson(), 'index': i},
    ];
    final options = _options();
    _sent = jsonEncode(options);
    _writing = _writingOf(options);
    await page.call('open', [
      {
        if (book.web) ...{
          'sections': [
            for (final r in book.rows) {'title': r.name ?? ''},
          ],
          'title': book.manga.name ?? '',
          'language': book.manga.lang ?? '',
        } else
          'url': load.url,
        'position': place.isEmpty ? null : place,
        'textStart': place.isEmpty,
        'annotations': annotations,
        'options': options,
      },
    ]);
  }

  void measure() {
    if (!context.mounted) return;
    final h = panelsKey.currentContext?.size?.height ?? 0.0;
    if ((h - _panelsHeight).abs() < 1) return;
    _panelsHeight = h;
    send();
  }

  void reset() => _sent = null;

  void close() => _metricsTimer?.cancel();
}
