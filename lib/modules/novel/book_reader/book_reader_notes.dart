part of 'book_reader_view.dart';

/// Storing highlights and notes for the book reader, split out of
/// book_reader_view.dart for length.
extension _Notes on BookReaderState {
  void _storeAnnotation(Map<String, dynamic> a) {
    if (_controller.incognitoMode) {
      if (!_toldIncognito && a['deleted'] != true && mounted) {
        _toldIncognito = true;
        botToast(context.l10n.book_incognito_not_saved, second: 3);
      }
      return;
    }
    final note = BookAnnotation.fromJson(a);
    // Changes stay with the chapter that holds the annotation: the index sent
    // with it is a section, or the panel's row, and a book's chapters are not
    // its sections. Only a new annotation is placed by its section.
    final row =
        _rows.firstWhereOrNull(
          (r) => decodeAnnotations(r.annotations).any((x) => x.id == note.id),
        ) ??
        _rowAt((a['index'] as num?)?.toInt());
    writeChapter(row, (c) {
      final list = decodeAnnotations(c.annotations)
        ..removeWhere((x) => x.id == note.id);
      c.annotations = encodeAnnotations([...list, note]);
    });
    // A note sheet can outlive the reader.
    if (mounted) _setState(() {});
  }

  /// A highlight deleted in the page can be put back for a few seconds.
  void _offerUndo(Map<String, dynamic> a) {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    // A snackbar with an action stays until dismissed unless told not to.
    _undoBar = messenger.showSnackBar(
      SnackBar(
        persist: false,
        content: Text(l10n.book_highlight_deleted),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => restoreAnnotation(a),
        ),
      ),
    );
  }

  /// Edits [a]'s note. A [draft] is a highlight created for a note: it is
  /// only kept and drawn once a note is written.
  Future<void> _editNote(Map<String, dynamic> a, {bool draft = false}) async {
    final text = await editBookNote(
      context,
      text: '${a['text'] ?? ''}',
      note: '${a['note'] ?? ''}',
      color: highlightColors[a['color']],
    );
    if (text == null || (draft && text.isEmpty)) return;
    final next = {
      ...a,
      'note': text,
      'updated': DateTime.now().millisecondsSinceEpoch,
    };
    _storeAnnotation(next);
    await _call('addAnnotation', [next]);
  }
}
