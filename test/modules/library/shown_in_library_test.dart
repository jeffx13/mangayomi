import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';

Manga _manga(int id, [List<int>? categories]) => Manga(
  id: id,
  name: 'm$id',
  source: 'a',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '',
  status: Status.ongoing,
  description: '',
  sourceId: 1,
  categories: categories,
);

Category _category(int id, {bool hide = false}) =>
    Category(id: id, name: 'c$id', hide: hide, forItemType: ItemType.manga);

void main() {
  test('titles only in hidden categories are left out', () {
    final shown = shownInLibrary(
      [
        _manga(1),
        _manga(2, []),
        _manga(3, [10]),
        _manga(4, [10, 11]),
        _manga(5, [11]),
      ],
      [_category(10, hide: true), _category(11)],
    );
    expect(shown.map((m) => m.id), [1, 2, 4, 5]);
  });

  test('without hidden categories every title is shown', () {
    final all = [
      _manga(1, [10]),
      _manga(2),
    ];
    expect(shownInLibrary(all, [_category(10)]), same(all));
  });
}
