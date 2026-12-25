import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

/// Where new titles of [itemType] go: null asks, 0 is no category, else a
/// category's id.
int? defaultCategoryId(Settings settings, ItemType itemType) =>
    switch (itemType) {
      ItemType.manga => settings.defaultMangaCategory,
      ItemType.anime => settings.defaultAnimeCategory,
      ItemType.novel => settings.defaultNovelCategory,
    };

void setDefaultCategoryId(Settings settings, ItemType itemType, int? id) {
  switch (itemType) {
    case ItemType.manga:
      settings.defaultMangaCategory = id;
    case ItemType.anime:
      settings.defaultAnimeCategory = id;
    case ItemType.novel:
      settings.defaultNovelCategory = id;
  }
}

List<Category> _categoriesOf(ItemType itemType) => categoryRepository
    .getByItemType(itemType)
    .where((c) => c.id != null)
    .toList();

/// The default of [itemType] where it can be followed among [categories]: 0
/// for none, null when it is unset or gone.
int? _followed(ItemType itemType, List<Category> categories) {
  final chosen = defaultCategoryId(settingsRepository.current, itemType);
  if (categories.isEmpty || chosen == null) return null;
  return chosen == 0 || categories.any((c) => c.id == chosen) ? chosen : null;
}

/// Marks [manga] as in the library, in the default category of its type where
/// one can be followed; nothing is asked. The caller saves it.
void putInLibrary(Manga manga) {
  manga
    ..favorite = true
    ..dateAdded = DateTime.now().millisecondsSinceEpoch;
  final chosen = _followed(manga.itemType, _categoriesOf(manga.itemType));
  if (chosen != null && chosen != 0 && (manga.categories?.isEmpty ?? true)) {
    manga.categories = [chosen];
  }
}

/// Adds [manga] to the library in the default category of its type, without
/// asking. Returns the categories it is in, empty for none, or null when
/// nothing was done because the type has no categories or its default is
/// unset or gone: the caller asks then. A title that still has categories
/// keeps them.
Future<List<Category>?> addToDefaultCategory(Manga manga) async {
  final categories = _categoriesOf(manga.itemType);
  if (_followed(manga.itemType, categories) == null) return null;
  putInLibrary(manga);
  await mangaRepository.save(manga);
  return categories
      .where((c) => manga.categories?.contains(c.id) ?? false)
      .toList();
}
