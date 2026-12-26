import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/installed_sources_provider.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../support/test_db.dart';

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
  late Isar db;

  setUp(() async {
    db = await openTestDb();
  });

  void install(List<Source> sources) => db.writeTxnSync(() {
    db.sources.clearSync();
    for (final source in sources) {
      db.sources.putSync(source..isAdded = source.isAdded! || source.id! < 90);
    }
  });

  test('a title opens with the source it came from, hidden or not', () {
    final cases = [
      ('its id', Source(id: 1, name: 'Bar', lang: 'ja'), true),
      ('its name, the id gone', Source(id: 9, name: 'foo', lang: 'en'), true),
      (
        'hidden in Browse',
        Source(id: 1, name: 'Foo', lang: 'en', isActive: false),
        true,
      ),
      ('a longer name', Source(id: 2, name: 'Foo Plus', lang: 'en'), false),
      ('another language', Source(id: 2, name: 'Foo', lang: 'ja'), false),
      (
        'another media',
        Source(id: 1, name: 'Foo', lang: 'en', itemType: ItemType.novel),
        false,
      ),
      ('only offered', Source(id: 90, name: 'Foo', lang: 'en'), false),
    ];
    for (final (what, source, found) in cases) {
      install([source]);
      final manga = _manga(sourceId: 1);
      expect(sourceRepository.hasSourceOf(manga), found, reason: what);
      expect(
        hasInstalledSource(db.sources.where().findAllSync(), manga) &&
            source.isAdded!,
        found,
        reason: 'a list: $what',
      );
    }
  });

  test('a search asks the pinned sources first, then the last used', () {
    install([
      Source(id: 1, name: 'beta', lang: 'en'),
      Source(id: 2, name: 'Zeta', lang: 'en', isPinned: true),
      Source(id: 3, name: 'Alpha', lang: 'en'),
      Source(id: 4, name: 'Omega', lang: 'en', lastUsed: true),
      Source(id: 5, name: 'Hidden', lang: 'en', isActive: false),
    ]);
    expect(
      [
        for (final s in sourceRepository.getUsableByItemType(ItemType.manga))
          s.name,
      ],
      ['Zeta', 'Omega', 'Alpha', 'beta'],
    );
  });

  test('a Mihon source does not run on iOS, any other does', () {
    addTearDown(() => debugPlatformOverride = null);
    final mihon = Source(itemType: ItemType.manga)
      ..sourceCodeLanguage = SourceCodeLanguage.mihon;
    final js = Source(itemType: ItemType.manga)
      ..sourceCodeLanguage = SourceCodeLanguage.javascript;

    debugPlatformOverride = TargetPlatform.iOS;
    expect(sourceRunsHere(mihon), isFalse);
    expect(sourceRunsHere(js), isTrue);

    debugPlatformOverride = TargetPlatform.windows;
    expect(sourceRunsHere(mihon), isTrue);
  });
}
