import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/sourceless_titles.dart';

import '../support/test_db.dart';

Manga _title(
  String name,
  String source, {
  String lang = 'en',
  int? sourceId,
  bool favorite = true,
  bool local = false,
}) => Manga(
  source: source,
  author: '',
  artist: '',
  genre: [],
  imageUrl: '',
  lang: lang,
  link: '/$name',
  name: name,
  status: Status.unknown,
  description: '',
  sourceId: sourceId,
  favorite: favorite,
  isLocalArchive: local,
);

Source _source(int id, String name, {bool added = false, String lang = 'en'}) =>
    Source(
      id: id,
      name: name,
      lang: lang,
      isAdded: added,
      itemType: ItemType.manga,
    );

void main() {
  late Isar db;

  setUpAll(() async {
    db = await openTestDb();
  });

  test('library titles whose source is not installed, by source, with what a '
      'repository offers', () async {
    await db.writeTxn(() async {
      await db.sources.putAll([
        _source(1, 'Here', added: true),
        _source(2, 'Offered'),
        _source(3, 'Offered', lang: 'fr'),
      ]);
      await db.mangas.putAll([
        _title('Installed', 'Here', sourceId: 1),
        // The id is another device's: the name and language find it.
        _title('Synced', 'here', sourceId: 99),
        _title('B', 'Offered'),
        _title('a', 'Offered'),
        _title('Gone', 'Nowhere', sourceId: 7),
        _title('Read once', 'Nowhere', favorite: false),
        _title('A book', 'archive', local: true),
        _title('A folder', 'local'),
      ]);
    });

    final groups = sourcelessGroups();
    expect([for (final g in groups) g.source], ['Offered', 'Nowhere']);
    expect([for (final t in groups.first.titles) t.name], ['a', 'B']);
    expect(groups.first.offer?.id, 2);
    expect(groups.last.titles.single.name, 'Gone');
    expect(groups.last.offer, isNull);

    // What a tap installs, with the titles that wait for it.
    final missing = missingSources(groups).single;
    expect((missing.source.id, missing.titles.length), (2, 2));
  });
}
