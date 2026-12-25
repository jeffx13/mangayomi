import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/default_category.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

import '../../support/test_db.dart';

Manga _title(String name, {ItemType type = ItemType.manga, List<int>? cats}) =>
    Manga(
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '/$name',
      name: name,
      status: Status.ongoing,
      description: '',
      sourceId: null,
      itemType: type,
      categories: cats,
    );

void main() {
  late Isar db;
  late Category reading;

  setUp(() async {
    db = await openTestDb();
    reading = Category(name: 'Reading', forItemType: ItemType.manga);
    db.writeTxnSync(() => db.categorys.putSync(reading));
  });

  Future<void> choose(ItemType type, int? id) =>
      settingsRepository.update((s) => setDefaultCategoryId(s, type, id));

  test('each kind has its own default', () {
    final s = Settings();
    setDefaultCategoryId(s, ItemType.manga, 4);
    setDefaultCategoryId(s, ItemType.anime, 0);
    expect(defaultCategoryId(s, ItemType.manga), 4);
    expect(defaultCategoryId(s, ItemType.anime), 0);
    expect(defaultCategoryId(s, ItemType.novel), isNull);
  });

  test('an unset default asks', () async {
    final manga = _title('A');
    expect(await addToDefaultCategory(manga), isNull);
    expect(manga.favorite, isNot(true));
  });

  test(
    'a default category takes the title in, dated, without asking',
    () async {
      await choose(ItemType.manga, reading.id);
      final manga = _title('A');
      final added = await addToDefaultCategory(manga);

      expect(added!.map((c) => c.name), ['Reading']);
      final stored = mangaRepository.getById(manga.id!);
      expect(stored.favorite, isTrue);
      expect(stored.categories, [reading.id]);
      expect(stored.dateAdded, isNotNull);
    },
  );

  test('no category adds to the library alone', () async {
    await choose(ItemType.manga, 0);
    final manga = _title('A');

    expect(await addToDefaultCategory(manga), isEmpty);
    final stored = mangaRepository.getById(manga.id!);
    expect(stored.favorite, isTrue);
    expect(stored.categories ?? const <int>[], isEmpty);
  });

  test('a title that still has categories keeps them', () async {
    final other = Category(name: 'Other', forItemType: ItemType.manga);
    db.writeTxnSync(() => db.categorys.putSync(other));
    await choose(ItemType.manga, reading.id);
    final manga = _title('A', cats: [other.id!]);

    final added = await addToDefaultCategory(manga);
    expect(added!.map((c) => c.name), ['Other']);
    expect(mangaRepository.getById(manga.id!).categories, [other.id]);
  });

  test('a default that is gone, or a kind without categories, asks', () async {
    await choose(ItemType.manga, reading.id! + 100);
    expect(await addToDefaultCategory(_title('A')), isNull);

    await choose(ItemType.anime, reading.id);
    expect(
      await addToDefaultCategory(_title('B', type: ItemType.anime)),
      isNull,
    );
  });
}
