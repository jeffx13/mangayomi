import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/book_annotation.dart';

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_keeper.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/lookup/book_extras.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/novel_reader/utils/chapter_finished.dart';

class BookNotes {
  BookNotes(
    this.book,
    this.keeper,
    this.page,
    this.context, {
    required this.changed,
  });

  final OpenBook book;
  final BookKeeper keeper;
  final BookPage page;
  final BuildContext context;
  final VoidCallback changed;

  bool _toldIncognito = false;

  /// Closed with the reader.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _undoBar;

  /// Those not deleted, with their chapter's index.
  List<(BookAnnotation, int)> get all => [
    for (final (i, row) in book.rows.indexed)
      for (final a in decodeAnnotations(row.annotations))
        if (!a.deleted) (a, i),
  ];

  void store(Map<String, dynamic> a) {
    if (book.reading.incognitoMode) {
      if (!_toldIncognito && a['deleted'] != true && context.mounted) {
        _toldIncognito = true;
        botToast(context.l10n.book_incognito_not_saved, second: 3);
      }
      return;
    }
    final note = BookAnnotation.fromJson(a);
    // The index sent is not the chapter's, so only a new one is placed by it.
    final row =
        book.rows.firstWhereOrNull(
          (r) => decodeAnnotations(r.annotations).any((x) => x.id == note.id),
        ) ??
        keeper.rowAt((a['index'] as num?)?.toInt());
    writeChapter(row, (c) {
      final list = decodeAnnotations(c.annotations)
        ..removeWhere((x) => x.id == note.id);
      c.annotations = encodeAnnotations([...list, note]);
    });
    // A note sheet can outlive the reader.
    if (context.mounted) changed();
  }

  void restore(Map<String, dynamic> a) {
    if (!context.mounted) return;
    final back = {
      ...a,
      'deleted': false,
      'updated': DateTime.now().millisecondsSinceEpoch,
    };
    store(back);
    unawaited(page.call('addAnnotation', [back]));
  }

  void remove(BookAnnotation a, int index) {
    store({
      ...a.asDeleted(DateTime.now().millisecondsSinceEpoch).toJson(),
      'index': index,
    });
    unawaited(page.call('removeAnnotation', [a.id]));
  }

  void offerUndo(Map<String, dynamic> a) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    // Only a screen reader needs a snackbar with an action to stay.
    _undoBar = messenger.showSnackBar(
      SnackBar(
        persist: MediaQuery.accessibleNavigationOf(context),
        content: Text(l10n.book_highlight_deleted),
        action: SnackBarAction(label: l10n.undo, onPressed: () => restore(a)),
      ),
    );
  }

  Future<void> edit(Map<String, dynamic> a) async {
    final text = await editBookNote(
      context,
      text: '${a['text'] ?? ''}',
      note: '${a['note'] ?? ''}',
      color: highlightColors[a['color']],
    );
    if (text == null) return;
    final next = {
      ...a,
      'note': text,
      'updated': DateTime.now().millisecondsSinceEpoch,
    };
    store(next);
    await page.call('addAnnotation', [next]);
  }

  void close() => _undoBar?.close();
}
