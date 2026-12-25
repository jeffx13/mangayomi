import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/modules/book_reader/book_notes.dart';
import 'package:mangayomi/modules/book_reader/book_place.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/book_reader/book_way_back.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shiori/shiori.dart';

class BookNotesTab extends StatefulWidget {
  const BookNotesTab({
    super.key,
    required this.book,
    required this.notes,
    required this.moves,
    required this.bookmarks,
  });
  final OpenBook book;
  final BookNotes notes;
  final BookWayBack moves;
  final bool bookmarks;

  @override
  State<BookNotesTab> createState() => _NotesState();
}

class _NotesState extends State<BookNotesTab> {
  final _removed = <String, (BookAnnotation, int)>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final book = widget.book;
    final notes =
        [
          for (final n in widget.notes.all)
            if (n.$1.isBookmark == widget.bookmarks) n,
          ..._removed.values,
        ]..sort(
          (a, b) => a.$2 != b.$2
              ? a.$2.compareTo(b.$2)
              : compareInBook(a.$1, b.$1, book.info!.sectionIds),
        );
    if (notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            widget.bookmarks ? l10n.book_no_bookmarks : l10n.book_no_highlights,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        if (!widget.bookmarks)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Builder(
              builder: (context) => TextButton.icon(
                icon: const Icon(Symbols.ios_share_rounded),
                label: Text(l10n.book_export),
                onPressed: () => _export(context, [
                  for (final n in notes)
                    if (!_removed.containsKey(n.$1.id)) n,
                ]),
              ),
            ),
          ),
        Expanded(
          child: ListView.separated(
            itemCount: notes.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final (note, index) = notes[i];
              if (_removed.containsKey(note.id)) {
                return ListTile(
                  title: Text(
                    widget.bookmarks
                        ? l10n.book_bookmark_removed
                        : l10n.book_highlight_deleted,
                    style: TextStyle(color: scheme.onSurfaceVariant),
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
              return ListTile(
                leading: widget.bookmarks
                    ? const Icon(Symbols.bookmark_rounded, fill: 1)
                    : Container(
                        width: 4,
                        height: 40,
                        color: _color(note.color),
                      ),
                title: Text(
                  note.text.isEmpty ? '…' : note.text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  [
                    if (note.note.isNotEmpty) note.note,
                    book.rowName(index),
                  ].join('\n'),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                trailing: IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Symbols.delete_rounded),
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
            },
          ),
        ),
      ],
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

Color _color(String name) =>
    highlightColors[name] ?? highlightColors['yellow']!;
