import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shiori/shiori.dart';

/// Shows a book image full screen on the book's page color, so ink drawn
/// for the page shows; pinch or double-tap to zoom, tap to close.
void showBookImage(BuildContext context, Uint8List data, BookTheme colors) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: colors.bg,
      pageBuilder: (context, _, _) => Scaffold(
        backgroundColor: colors.bg,
        body: Stack(
          children: [
            PhotoView(
              imageProvider: MemoryImage(data),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 4,
              backgroundDecoration: BoxDecoration(color: colors.bg),
              onTapUp: (context, _, _) => Navigator.pop(context),
              errorBuilder: (context, _, _) => Center(
                child: Text(
                  context.l10n.image_loading_error,
                  style: TextStyle(color: colors.fg),
                ),
              ),
            ),
            SafeArea(
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: Icon(Symbols.close_rounded, color: colors.fg),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Notes and the end of the book
// ---------------------------------------------------------------------------

/// Edits the note on a highlight of [color]; null when left unchanged. A
/// sheet swiped or tapped away keeps what was typed; only Cancel drops it.
Future<String?> editBookNote(
  BuildContext context, {
  required String text,
  required String note,
  Color? color,
}) async {
  String? typed;
  var cancelled = false;
  final saved = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => _NoteSheet(
      text: text,
      note: note,
      color: color ?? highlightColors['yellow']!,
      onChanged: (t) => typed = t,
      onCancel: () => cancelled = true,
    ),
  );
  if (saved != null || cancelled) return saved;
  final kept = typed?.trim();
  return kept == null || kept == note.trim() ? null : kept;
}

/// Owns its text controller, so it outlives the sheet's closing animation.
class _NoteSheet extends StatefulWidget {
  const _NoteSheet({
    required this.text,
    required this.note,
    required this.color,
    required this.onChanged,
    required this.onCancel,
  });
  final String text;
  final String note;
  final Color color;
  final ValueChanged<String> onChanged;
  final VoidCallback onCancel;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _field = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      MediaQuery.viewInsetsOf(context).bottom + 16,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.only(start: 12),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: widget.color, width: 3),
              ),
            ),
            child: Text(
              widget.text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _field,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              hintText: context.l10n.book_note_hint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  widget.onCancel();
                  Navigator.pop(context);
                },
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, _field.text.trim()),
                child: Text(context.l10n.save),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// The first chapter of the next book file in the title after [rows], the
/// chapters of [opened]'s file, if any.
Chapter? nextBookAfter(List<Chapter> rows, Chapter opened, int? mangaId) {
  final end = rows
      .map((r) => r.number ?? 0)
      .fold<double>(0, (a, b) => b > a ? b : a);
  return chapterRepository
      .getAllByMangaId(mangaId)
      .where(
        (c) => c.archivePath != opened.archivePath && (c.number ?? 0) > end,
      )
      .sorted((a, b) => (a.number ?? 0).compareTo(b.number ?? 0))
      .firstOrNull;
}

/// The end-of-book sheet, offering the title's next book when there is one.
Future<void> showBookEnd(
  BuildContext context, {
  required Chapter? next,
  required void Function(Chapter next) onNext,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (sheet) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Symbols.auto_stories_rounded, size: 40),
          const SizedBox(height: 12),
          Text(
            sheet.l10n.book_finished,
            style: Theme.of(sheet).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          if (next != null)
            FilledButton.icon(
              icon: const Icon(Symbols.arrow_forward_rounded),
              label: Text(sheet.l10n.book_next(next.name ?? '')),
              onPressed: () {
                Navigator.pop(sheet);
                onNext(next);
              },
            )
          else
            FilledButton(
              onPressed: () => Navigator.pop(sheet),
              child: Text(sheet.l10n.close),
            ),
        ],
      ),
    ),
  ),
);
