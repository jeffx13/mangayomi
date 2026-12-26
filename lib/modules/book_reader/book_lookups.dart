import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/book_lookup.dart';

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_keeper.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';

class BookLookups {
  BookLookups(
    this.book,
    this.keeper,
    this.page,
    this.context,
    this.ref, {
    required this.changed,
  });

  final OpenBook book;
  final BookKeeper keeper;
  final BookPage page;
  final BuildContext context;
  final WidgetRef ref;
  final VoidCallback changed;

  BookLookup? current;

  /// So a slow answer about Apple's dictionary can't act on an ended lookup.
  int _count = 0;

  /// The voice waits for the card to close.
  void _show(BookLookup? lookup) {
    current = lookup;
    changed();
    final voice = NovelTtsService.instance;
    lookup == null ? voice.goOn() : voice.wait();
  }

  void close() {
    _count++;
    _show(null);
    unawaited(page.call('endLookup'));
  }

  void closed() {
    _count++;
    _show(null);
  }

  Future<void> asked(Map<String, dynamic> m) async {
    final count = ++_count;
    final lookup = BookLookup.fromPage(
      m,
      manga: book.manga,
      row: keeper.rowAt((m['index'] as num?)?.toInt()),
    );
    if (lookup.term.isEmpty) return;
    // The dictionary side, with iOS Dictionary chosen, may be Apple's.
    if (!lookup.ask &&
        ref.read(bookReaderOptionsProvider).lookupSide == 'dictionary' &&
        await appleDictionaryFirst(ref, lookup)) {
      if (count == _count && context.mounted) {
        _show(null);
        unawaited(page.call('endLookup'));
        unawaited(lookupChannel<void>('showDefinition', lookup.term));
      }
    } else if (count == _count && context.mounted) {
      _show(lookup);
    }
  }

  /// Looks up ahead what a long press is likely to ask for.
  void prefetch(Map<String, dynamic> m) {
    final o = ref.read(bookReaderOptionsProvider);
    prefetchLookup(
      '${m['text'] ?? ''}',
      '${m['context'] ?? ''}',
      '${m['lang'] ?? ''}',
      o,
      translateTarget(o),
      at: (m['contextAt'] as num?)?.toInt(),
    );
  }
}
