import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';

/// null is the first tab.
int? lastLibraryCategoryId(Settings settings, ItemType itemType) =>
    switch (itemType) {
      ItemType.manga => settings.libraryLastCategoryIdMangas,
      ItemType.anime => settings.libraryLastCategoryIdAnime,
      ItemType.novel => settings.libraryLastCategoryIdNovel,
    };

void setLastLibraryCategoryId(
  Settings settings,
  ItemType itemType,
  int? categoryId,
) {
  switch (itemType) {
    case ItemType.manga:
      settings.libraryLastCategoryIdMangas = categoryId;
    case ItemType.anime:
      settings.libraryLastCategoryIdAnime = categoryId;
    case ItemType.novel:
      settings.libraryLastCategoryIdNovel = categoryId;
  }
}
