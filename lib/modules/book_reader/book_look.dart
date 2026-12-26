import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';

/// Whose look the controls below show and change: one book's, or all books'
/// where there is none.
class BookLookScope extends InheritedWidget {
  const BookLookScope({super.key, required this.book, required super.child});

  final String? book;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BookLookScope>()?.book;

  @override
  bool updateShouldNotify(BookLookScope old) => book != old.book;
}

extension BookLook on WidgetRef {
  BookReaderOptions watchLook(BuildContext context) {
    final book = BookLookScope.of(context);
    return watch(bookReaderOptionsProvider).forBook(book);
  }

  void setLook(
    BuildContext context,
    void Function(BookReaderOptions o) change,
  ) =>
      read(bookReaderOptionsProvider.notifier)
          .setIn(BookLookScope.of(context), change);
}
