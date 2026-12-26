import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/modules/book_reader/book_notes.dart';
import 'package:mangayomi/modules/book_reader/book_place.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/book_reader/book_way_back.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shiori/shiori.dart';

/// Which marks the list shows.
enum BookMarks {
  all,
  bookmarks,
  highlights,
  notes;

  bool holds(BookAnnotation a) => switch (this) {
    all => true,
    bookmarks => a.isBookmark,
    highlights => !a.isBookmark,
    notes => a.note.isNotEmpty,
  };
}

/// Bookmarks, highlights and notes in the book's order, under their chapters.
class BookMarksTab extends ConsumerStatefulWidget {
  const BookMarksTab({
    super.key,
    required this.book,
    required this.notes,
    required this.moves,
    this.initial = BookMarks.all,
  });
  final OpenBook book;
  final BookNotes notes;
  final BookWayBack moves;
  final BookMarks initial;

  @override
  ConsumerState<BookMarksTab> createState() => _MarksState();
}

class _MarksState extends ConsumerState<BookMarksTab> {
  final _removed = <String, (BookAnnotation, int)>{};
  late var _shown = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final book = widget.book;
    final marks =
        [
          for (final n in widget.notes.all)
            if (_shown.holds(n.$1)) n,
          for (final n in _removed.values)
            if (_shown.holds(n.$1)) n,
        ]..sort(
          (a, b) => a.$2 != b.$2
              ? a.$2.compareTo(b.$2)
              : compareInBook(a.$1, b.$1, book.info!.sectionIds),
        );
    // Bookmarks alone have no words of the reader's to take along.
    final shared = [
      for (final n in marks)
        if (!n.$1.isBookmark && !_removed.containsKey(n.$1.id)) n,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Wrapped, so that none is cut off at large text.
        Padding(
          padding: const EdgeInsets.fromLTRB(
            ShioriSpace.s16,
            ShioriSpace.s8,
            ShioriSpace.s16,
            0,
          ),
          child: ShioriChips(
            children: [
              for (final (filter, label) in [
                (BookMarks.all, l10n.all),
                (BookMarks.bookmarks, l10n.book_bookmarks),
                (BookMarks.highlights, l10n.book_highlights),
                (BookMarks.notes, l10n.notes),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _shown == filter,
                  onSelected: (_) => setState(() => _shown = filter),
                ),
            ],
          ),
        ),
        Expanded(
          child: marks.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(ShioriSpace.s32),
                    child: Text(switch (_shown) {
                      BookMarks.all => l10n.book_no_marks,
                      BookMarks.bookmarks => l10n.book_no_bookmarks,
                      BookMarks.highlights => l10n.book_no_highlights,
                      BookMarks.notes => l10n.book_no_notes,
                    }, textAlign: TextAlign.center),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  itemCount: marks.length,
                  itemBuilder: (context, i) {
                    final (note, index) = marks[i];
                    // The first heading carries the way to share them all.
                    final export = i == 0 && shared.isNotEmpty;
                    final head =
                        export ||
                        (i == 0 || marks[i - 1].$2 != index) &&
                            book.rowName(index).isNotEmpty;
                    final row = _row(context, note, index);
                    return head
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ShioriSectionHeader(
                                title: book.rowName(index),
                                overline: true,
                                trailing: !export
                                    ? null
                                    : Builder(
                                        builder: (context) => IconButton(
                                          tooltip: l10n.book_export,
                                          icon: const Icon(
                                            Symbols.ios_share_rounded,
                                          ),
                                          onPressed: () =>
                                              _export(context, shared),
                                        ),
                                      ),
                              ),
                              row,
                            ],
                          )
                        : row;
                  },
                ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, BookAnnotation note, int index) {
    final l10n = context.l10n;
    final colors = context.shiori.color;
    if (_removed.containsKey(note.id)) {
      return ListTile(
        title: Text(
          note.isBookmark
              ? l10n.book_bookmark_removed
              : l10n.book_highlight_deleted,
          style: TextStyle(color: colors.fgMuted),
        ),
        trailing: TextButton(
          onPressed: () => setState(() {
            _removed.remove(note.id);
            widget.notes.restore({...note.toJson(), 'index': index});
          }),
          child: Text(l10n.undo),
        ),
      );
    }
    final about = [
      if (note.page.isNotEmpty) l10n.book_page(note.page),
      if (note.created > 0)
        dateFormat('${note.created}', ref: ref, context: context),
      if (note.note.isNotEmpty) l10n.book_note_line(note.note),
    ].join(' · ');
    return ListTile(
      titleAlignment: ListTileTitleAlignment.center,
      contentPadding: const EdgeInsetsDirectional.only(
        start: ShioriSpace.s16,
        end: ShioriSpace.s8,
      ),
      minLeadingWidth: 0,
      leading: Icon(
        note.isBookmark
            ? Symbols.bookmark_rounded
            : note.underline
            ? Symbols.format_underlined_rounded
            : Symbols.ink_highlighter_rounded,
        fill: 1,
        size: 20,
        color: note.isBookmark
            ? colors.fgMuted
            : highlightColors[note.color] ?? highlightColors['yellow']!,
        semanticLabel: note.isBookmark ? l10n.bookmark : l10n.book_highlight,
      ),
      title: Text(
        note.text.isEmpty ? '…' : note.text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.shiori.text.row.copyWith(color: colors.fg),
      ),
      subtitle: about.isEmpty
          ? null
          : Text(
              about,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.shiori.text.meta.copyWith(color: colors.fgMuted),
            ),
      trailing: IconButton(
        tooltip: l10n.delete,
        icon: const Icon(Symbols.delete_rounded, size: 20),
        onPressed: () => setState(() {
          widget.notes.remove(note, index);
          _removed[note.id] = (note, index);
        }),
      ),
      onTap: () {
        Navigator.pop(context);
        unawaited(widget.moves.lookAt(note, index));
      },
    );
  }

  Future<void> _export(
    BuildContext context,
    List<(BookAnnotation, int)> notes,
  ) async {
    final book = widget.book;
    final title = book.title;
    final out = StringBuffer('# $title\n');
    int? last;
    for (final (note, index) in notes) {
      if (index != last) out.write('\n## ${book.rowName(index)}\n');
      last = index;
      out.write('\n> ${note.text.replaceAll('\n', '\n> ')}\n');
      if (note.note.isNotEmpty) out.write('\n${note.note}\n');
    }
    final box = context.findRenderObject() as RenderBox?;
    await shareOrCopy(
      ShareParams(
        text: out.toString(),
        subject: title,
        sharePositionOrigin: box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }
}
