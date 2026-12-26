import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';

void main() {
  test("a book's own look lies over the look of all books", () {
    final options = BookReaderOptions()
      ..fontSize = 120
      ..books = {
        '7': {'theme': 'paper'},
      };
    final stored = BookReaderOptions.fromJson(options.toJson());

    final own = stored.forBook('7');
    expect((own.theme, own.fontSize), ('paper', 120));
    expect(stored.forBook('8').theme, 'auto');
    expect(stored.theme, 'auto');
    // The look is this device's, which backups and sync don't carry.
    expect(lookupOptionKeys, isNot(contains('books')));
  });
}
