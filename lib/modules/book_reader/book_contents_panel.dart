import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/book_reader/book_contents_tab.dart';
import 'package:mangayomi/modules/book_reader/book_finds.dart';
import 'package:mangayomi/modules/book_reader/book_marks_tab.dart';
import 'package:mangayomi/modules/book_reader/book_notes.dart';
import 'package:mangayomi/modules/book_reader/book_pictures_tab.dart';
import 'package:mangayomi/modules/book_reader/book_place.dart';
import 'package:mangayomi/modules/book_reader/book_search_tab.dart';
import 'package:mangayomi/modules/book_reader/book_status_line.dart';
import 'package:mangayomi/modules/book_reader/book_way_back.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

enum BookPanelTab { contents, marks, pictures, search }

/// [at] is the page's last relocate message, [pace] the reader's.
void showBookContents(
  BuildContext context, {
  required BookPanelTab tab,
  required OpenBook book,
  required BookFinds finds,
  required BookNotes notes,
  required BookWayBack moves,
  required Map<String, dynamic>? at,
  required double pace,
  BookMarks marks = BookMarks.all,
}) {
  final place = bookPlaceLine(context.l10n, book.info!, at, pace);
  showShioriSheet<void>(
    context,
    scrollable: false,
    useRootNavigator: false,
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.88,
      child: DefaultTabController(
        length: BookPanelTab.values.length,
        initialIndex: tab.index,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (place.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ShioriSpace.s16,
                  ShioriSpace.s8,
                  ShioriSpace.s16,
                  0,
                ),
                child: Text(
                  place,
                  style: context.shiori.text.meta.copyWith(
                    color: context.shiori.color.fgMuted,
                  ),
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShioriTabBar(
                tabs: [
                  Tab(text: context.l10n.book_contents),
                  Tab(text: context.l10n.book_marks),
                  Tab(text: context.l10n.book_pictures),
                  Tab(text: context.l10n.search),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  BookContentsTab(book: book, moves: moves, at: at),
                  BookMarksTab(
                    book: book,
                    notes: notes,
                    moves: moves,
                    initial: marks,
                  ),
                  BookPicturesTab(
                    book: book.lookKey,
                    finds: finds,
                    moves: moves,
                  ),
                  BookSearchTab(
                    finds: finds,
                    moves: moves,
                    chapters: book.webChapters,
                    // Not over the results one comes back to.
                    autofocus:
                        tab == BookPanelTab.search &&
                        finds.searchResults.value.query.isEmpty,
                    pages: book.info!.lastPage != null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// "Chapter 41 of 60 · 62% · 3 h 10 min left in book", as far as it is known.
String bookPlaceLine(
  AppLocalizations l10n,
  BookInfo info,
  Map<String, dynamic>? at,
  double pace,
) {
  if (at == null) return '';
  final chapters = <String>[];
  String? first;
  void walk(List<Map> items) {
    for (final item in items) {
      final sub = (item['subitems'] as List?)?.cast<Map>() ?? const [];
      final from = chapters.length;
      if (sub.isEmpty) {
        chapters.add('${item['href']}');
      } else {
        walk(sub);
      }
      // A part's own page counts as its first chapter.
      if (item['href'] == (at['toc'] as Map?)?['href'] &&
          from < chapters.length) {
        first ??= chapters[from];
      }
    }
  }

  walk(info.toc);
  final chapter = first == null ? -1 : chapters.indexOf(first!);
  final left = readingMinutes((at['time'] as Map?)?['total'], pace);
  return [
    if (chapter >= 0 && chapters.length > 1)
      l10n.book_chapter_of('${chapter + 1}', '${chapters.length}'),
    '${(fractionOf(at) * 100).floor()}%',
    if (left != null) timeLeftInBook(l10n, left),
  ].join(' · ');
}
