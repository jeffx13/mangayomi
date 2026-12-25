import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/reader_common/widgets/read_next_row.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shiori/shiori.dart';

/// A picture's center on the page, and the size of one of its pixels.
typedef BookImagePlace = ({Offset center, double scale});

/// On the page's color, so ink drawn for the page shows. Starts whole, or at
/// [from]; [onShowInBook] adds a button that leads to it.
void showBookImage(
  BuildContext context,
  Uint8List data,
  BookTheme colors, {
  BookImagePlace? from,
  VoidCallback? onShowInBook,
}) {
  final fade = ShioriMotion.of(context, ShioriMotion.fast);
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      // The page already shows it at [from].
      transitionDuration: from == null ? fade : Duration.zero,
      reverseTransitionDuration: fade,
      transitionsBuilder: (context, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
      pageBuilder: (context, _, _) => _BookImage(
        data: data,
        colors: colors,
        from: from,
        onShowInBook: onShowInBook,
      ),
    ),
  );
}

class _BookImage extends StatefulWidget {
  const _BookImage({
    required this.data,
    required this.colors,
    this.from,
    this.onShowInBook,
  });

  final Uint8List data;
  final BookTheme colors;
  final BookImagePlace? from;
  final VoidCallback? onShowInBook;

  @override
  State<_BookImage> createState() => _BookImageState();
}

class _BookImageState extends State<_BookImage> {
  late final _controller = PhotoViewController(
    initialPosition: switch (widget.from) {
      final from? =>
        from.center - MediaQuery.sizeOf(context).center(Offset.zero),
      null => Offset.zero,
    },
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    return Scaffold(
      backgroundColor: colors.bg,
      body: Stack(
        children: [
          PhotoView(
            controller: _controller,
            imageProvider: MemoryImage(widget.data),
            initialScale: widget.from?.scale,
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
          if (widget.onShowInBook case final show?)
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.fg,
                      foregroundColor: colors.bg,
                    ),
                    icon: const Icon(Symbols.menu_book_rounded),
                    label: Text(context.l10n.book_show_in_book),
                    onPressed: show,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Null when left unchanged. A sheet swiped or tapped away keeps what was
/// typed; only Cancel drops it. [color] is the highlight's.
Future<String?> editBookNote(
  BuildContext context, {
  required String text,
  required String note,
  Color? color,
  String? hint,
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
      hint: hint,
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
    this.hint,
  });
  final String text;
  final String note;
  final Color color;

  /// In place of "Add a note".
  final String? hint;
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
      MediaQuery.viewInsetsOf(context).bottom +
          MediaQuery.paddingOf(context).bottom +
          16,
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
              hintText: widget.hint ?? context.l10n.book_note_hint,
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

/// Offers the next book, also one [coming] brings later, else what to read
/// after [title].
Future<void> showBookEnd(
  BuildContext context, {
  required Manga title,
  required Chapter? next,
  Future<Chapter?>? coming,
  required void Function(Chapter next) onNext,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: const BoxConstraints(maxWidth: 640),
  builder: (sheet) => FutureBuilder<Chapter?>(
    future: coming,
    initialData: next,
    builder: (sheet, found) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Symbols.auto_stories_rounded, size: 40),
            const SizedBox(height: 12),
            Text(
              sheet.l10n.book_finished,
              textAlign: TextAlign.center,
              style: Theme.of(sheet).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            if (found.data case final next?)
              FilledButton.icon(
                icon: const Icon(Symbols.arrow_forward_rounded),
                label: Text(sheet.l10n.book_next(next.name ?? '')),
                onPressed: () {
                  Navigator.pop(sheet);
                  onNext(next);
                },
              )
            else ...[
              FilledButton(
                onPressed: () => Navigator.pop(sheet),
                child: Text(sheet.l10n.close),
              ),
              ReadNextRow(
                after: title,
                onOpen: (chapter) {
                  Navigator.pop(sheet);
                  onNext(chapter);
                },
                frame: (row) => Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: row,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  ),
);
