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

/// Adds [manga] to the library in the default category of its type, without
/// asking. Returns the categories it is in, empty for none, or null when
/// nothing was done because the type has no categories or its default is
/// unset or gone: the caller asks then. A title that still has categories
/// keeps them.
Future<List<Category>?> addToDefaultCategory(Manga manga) async {
  final categories = categoryRepository
      .getByItemType(manga.itemType)
      .where((c) => c.id != null)
      .toList();
  final chosen = defaultCategoryId(settingsRepository.current, manga.itemType);
  if (categories.isEmpty || chosen == null) return null;
  if (chosen != 0 && !categories.any((c) => c.id == chosen)) return null;
  manga
    ..favorite = true
    ..dateAdded = DateTime.now().millisecondsSinceEpoch;
  if (chosen != 0 && (manga.categories?.isEmpty ?? true)) {
    manga.categories = [chosen];
  }
  await mangaRepository.save(manga);
  return categories
      .where((c) => manga.categories?.contains(c.id) ?? false)
      .toList();
}
