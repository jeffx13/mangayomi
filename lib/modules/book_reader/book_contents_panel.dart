import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_contents_tab.dart';
import 'package:mangayomi/modules/book_reader/book_finds.dart';
import 'package:mangayomi/modules/book_reader/book_notes.dart';
import 'package:mangayomi/modules/book_reader/book_notes_tab.dart';
import 'package:mangayomi/modules/book_reader/book_pictures_tab.dart';
import 'package:mangayomi/modules/book_reader/book_search_tab.dart';
import 'package:mangayomi/modules/book_reader/book_way_back.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

enum BookPanelTab { contents, bookmarks, highlights, pictures, search }

void showBookContents(
  BuildContext context, {
  required BookPanelTab tab,
  required OpenBook book,
  required BookFinds finds,
  required BookNotes notes,
  required BookWayBack moves,
  String? currentHref,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.88,
      // The keyboard covers the sheet's foot: keep the results above it.
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: DefaultTabController(
          length: BookPanelTab.values.length,
          initialIndex: tab.index,
          child: Column(
            children: [
              ShioriTabBar(
                // All five fit across a phone.
                gap: 20,
                tabs: [
                  Tab(text: context.l10n.book_contents),
                  Tab(text: context.l10n.book_bookmarks),
                  Tab(text: context.l10n.book_highlights),
                  Tab(text: context.l10n.book_pictures),
                  Tab(text: context.l10n.search),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    BookContentsTab(
                      book: book,
                      moves: moves,
                      currentHref: currentHref,
                    ),
                    for (final bookmarks in [true, false])
                      BookNotesTab(
                        book: book,
                        notes: notes,
                        moves: moves,
                        bookmarks: bookmarks,
                      ),
                    BookPicturesTab(finds: finds, moves: moves),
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
    ),
  );
}
