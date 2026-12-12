import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:photo_view/photo_view.dart';

/// A picture of the book, full screen: pinch or double-tap to zoom.
void showBookImage(BuildContext context, Uint8List data) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black,
      pageBuilder: (context, _, _) => Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            PhotoView(
              imageProvider: MemoryImage(data),
              minScale: PhotoViewComputedScale.contained,
              maxScale: PhotoViewComputedScale.covered * 4,
              backgroundDecoration: const BoxDecoration(color: Colors.black),
            ),
            SafeArea(
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Icons.close, color: Colors.white),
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

/// The note on a highlight, edited; null when left unchanged.
Future<String?> editBookNote(
  BuildContext context, {
  required String text,
  required String note,
}) {
  final field = TextEditingController(text: note);
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.only(start: 12),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: highlightColors['yellow']!, width: 3),
              ),
            ),
            child: Text(text, maxLines: 4, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: field,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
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
                onPressed: () => Navigator.pop(context),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, field.text.trim()),
                child: Text(context.l10n.save),
              ),
            ],
          ),
        ],
      ),
    ),
  ).whenComplete(field.dispose);
}

/// The end of the book, with the next one of the title when there is one.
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

void showBookEnd(
  BuildContext context, {
  required Chapter? next,
  required void Function(Chapter next) onNext,
}) {
  unawaited(
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.auto_stories_outlined, size: 40),
              const SizedBox(height: 12),
              Text(
                sheet.l10n.book_finished,
                style: Theme.of(sheet).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              if (next != null)
                FilledButton.icon(
                  icon: const Icon(Icons.arrow_forward),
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
    ),
  );
}
