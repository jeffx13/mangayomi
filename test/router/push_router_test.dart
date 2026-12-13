import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/router/push_router.dart';

Manga _manga({String source = 'Foo', String lang = 'en', int? sourceId}) =>
    Manga(
      source: source,
      author: null,
      artist: null,
      genre: null,
      imageUrl: null,
      lang: lang,
      link: null,
      name: 'Title',
      status: Status.unknown,
      description: null,
      sourceId: sourceId,
    );

void main() {
  test('a source named like the series source but longer is not it', () {
    final plus = Source(id: 2, name: 'Foo Plus', lang: 'en');
    expect(isSourceOf(plus, _manga()), isFalse);
  });

  test('the name and language match when the id is gone', () {
    final foo = Source(id: 9, name: 'foo', lang: 'en');
    expect(isSourceOf(foo, _manga(sourceId: 1)), isTrue);
    expect(isSourceOf(foo, _manga(lang: 'ja')), isFalse);
  });
}
