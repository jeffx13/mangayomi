import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/manga_identity.dart';

Manga _title(String name, String? link, {int? sourceId = 1}) => Manga(
  source: 's',
  author: null,
  artist: null,
  genre: const [],
  imageUrl: null,
  lang: 'en',
  link: link,
  name: name,
  status: Status.unknown,
  description: null,
  sourceId: sourceId,
);

void main() {
  test('same name with another link is a different title', () {
    final stored = _title('Berserk', '/berserk-1997');
    expect(
      matchBrowsedTitle([stored], _title('Berserk', '/berserk-2016')),
      null,
    );
    expect(
      matchBrowsedTitle([stored], _title('Berserk', '/berserk-1997')),
      stored,
    );
  });

  test('without a link the name decides', () {
    final stored = _title('Berserk', null);
    expect(matchBrowsedTitle([stored], _title('Berserk', null)), stored);
    expect(matchBrowsedTitle([stored], _title('Other', null)), null);
  });

  test('a row of another source id is skipped, one without is adopted', () {
    final other = _title('A', '/a', sourceId: 2);
    final unset = _title('A', '/a', sourceId: null);
    expect(matchBrowsedTitle([other], _title('A', '/a')), null);
    expect(matchBrowsedTitle([other, unset], _title('A', '/a')), unset);
  });

  test('of two rows of one title the one in the library is opened', () {
    final browsed = _title('A', '/a');
    final kept = _title('A', '/a')..favorite = true;
    expect(matchBrowsedTitle([browsed, kept], _title('A', '/a')), kept);
    expect(matchBrowsedTitle([browsed], _title('A', '/a')), browsed);
  });

  group('a title already in the library', () {
    final local = _title('Book', 'Books/Book', sourceId: null)
      ..isLocalArchive = true;

    test('only a title from a source can be migrated to', () {
      final web = _title('Book', '/book');
      expect(canMigrateToSource(_title('Book', '/old'), web), isTrue);
      expect(canMigrateToSource(_title('Book', '/old'), local), isFalse);
      expect(
        canMigrateToSource(_title('Book', '/old'), _title('B', null)),
        isFalse,
      );
    });

    test('a local title cannot be migrated away', () {
      expect(canMigrateToSource(local, _title('Book', '/book')), isFalse);
    });

    test('it is named by its source, or by its folder when local', () {
      expect(duplicateOrigin(_title('Book', '/old'), 'Source'), 'Source');
      expect(duplicateOrigin(local, null), 'Books');
    });
  });
}
