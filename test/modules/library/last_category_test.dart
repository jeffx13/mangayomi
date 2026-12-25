import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/utils/last_category.dart';

void main() {
  test('each library remembers its own category', () {
    final settings = Settings();
    setLastLibraryCategoryId(settings, ItemType.manga, 7);
    setLastLibraryCategoryId(settings, ItemType.anime, 3);

    expect(lastLibraryCategoryId(settings, ItemType.manga), 7);
    expect(lastLibraryCategoryId(settings, ItemType.anime), 3);
    expect(lastLibraryCategoryId(settings, ItemType.novel), isNull);

    setLastLibraryCategoryId(settings, ItemType.manga, null);
    expect(lastLibraryCategoryId(settings, ItemType.manga), isNull);
  });
}
