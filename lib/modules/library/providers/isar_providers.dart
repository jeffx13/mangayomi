import 'dart:convert';

import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/category_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/local_books/removed_folders.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/utils/item_type_filters.dart';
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
  // An update saves titles one by one, and each list reloads every chapter.
  return throttleLatest(
    mangaRepository.watchFavorites(
      itemType,
      categoryId: categoryId,
      removedFolders: ref.watch(removedLocalFoldersProvider),
    ),
    libraryListDelay,
  );
}

/// Filtered once from the one list of titles, not on every build.
@riverpod
AsyncValue<List<Manga>> libraryCategoryManga(
  Ref ref, {
  required ItemType itemType,
  required int? categoryId,
  required bool withoutCategories,
}) {
  final categories = ref
      .watch(getMangaCategorieStreamProvider(itemType: itemType))
      .value;
  // Which are hidden is not known without them.
  if (categories == null) return const AsyncLoading();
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

/// What a running update writes about itself must not refilter every title.
@riverpod
Stream<Settings> getSettingsStream(Ref ref) => settingsRepository
    .watch()
    .map((s) => (s, jsonEncode(s.toJson()..removeWhere(_ofTheUpdate))))
    .distinct((a, b) => a.$2 == b.$2)
    .map((e) => e.$1);

bool _ofTheUpdate(String key, Object? _) => const {
  'autoLibraryUpdateCursor',
  'lastAutoLibraryUpdate',
  'libraryCheckedAt',
  'updateErrorsList',
}.contains(key);
