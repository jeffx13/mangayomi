import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/category_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/local_books/removed_folders.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/utils/stream_throttle.dart';
part 'isar_providers.g.dart';

/// How long the library waits at most before it shows what was written.
const libraryListDelay = Duration(milliseconds: 500);

@riverpod
Stream<List<Manga>> getAllMangaStream(
  Ref ref, {
  required int? categoryId,
  required ItemType itemType,
}) {
  // A library update saves titles one by one, so emit at most two lists a
  // second; each is filtered with every title's chapters loaded again.
  return throttleLatest(
    mangaRepository.watchFavorites(
      itemType,
      categoryId: categoryId,
      removedFolders: ref.watch(removedLocalFoldersProvider),
    ),
    libraryListDelay,
  );
}

/// The titles the library shows: those in no category, or in at least one
/// that is not hidden.
List<Manga> shownInLibrary(List<Manga> all, Iterable<Category> categories) {
  final hidden = {
    for (final c in categories)
      if ((c.hide ?? false) && c.id != null) c.id!,
  };
  if (hidden.isEmpty) return all;
  return all.where((m) {
    final ids = m.categories ?? const <int>[];
    return ids.isEmpty || ids.any((id) => !hidden.contains(id));
  }).toList();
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
}) {
  final categories =
      ref
          .watch(getMangaCategorieStreamProvider(itemType: itemType))
          .asData
          ?.value ??
      const <Category>[];
  return ref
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
            : shownInLibrary(all, categories),
      );
}

@riverpod
Stream<Settings> getSettingsStream(Ref ref) {
  return settingsRepository.watch();
}
