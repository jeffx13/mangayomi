import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/utils/stream_throttle.dart';
part 'isar_providers.g.dart';

@riverpod
Stream<List<Manga>> getAllMangaStream(
  Ref ref, {
  required int? categoryId,
  required ItemType itemType,
}) {
  // A library update saves titles one by one, so emit at most two lists a
  // second; each is filtered with every title's chapters loaded again.
  return throttleLatest(
    mangaRepository.watchFavorites(itemType, categoryId: categoryId),
    const Duration(milliseconds: 500),
  );
}

/// The library titles in [categoryId], or without a category when
/// [withoutCategories], filtered from the one list of all titles. That list
/// stays the same until the library changes, so the filtered result is
/// cached too; building a new list on every build refiltered the library.
@riverpod
AsyncValue<List<Manga>> libraryCategoryManga(
  Ref ref, {
  required ItemType itemType,
  required int? categoryId,
  required bool withoutCategories,
}) => ref
    .watch(getAllMangaStreamProvider(categoryId: null, itemType: itemType))
    .whenData(
      (all) => withoutCategories
          ? all
                .where((m) => m.categories == null || m.categories!.isEmpty)
                .toList()
          : categoryId != null
          ? all
                .where((m) => m.categories?.contains(categoryId) ?? false)
                .toList()
          : all,
    );

@riverpod
Stream<List<Manga>> getAllMangaWithoutCategoriesStream(
  Ref ref, {
  required ItemType itemType,
}) {
  return mangaRepository.watchFavoritesWithoutCategories(itemType);
}

@riverpod
Stream<Settings> getSettingsStream(Ref ref) {
  return settingsRepository.watch();
}
