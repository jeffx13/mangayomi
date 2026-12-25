import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';

/// The same object until what the page shows changes: nothing sorts anew.
final librarySettingsProvider = Provider.autoDispose
    .family<Settings?, ItemType>((ref, itemType) {
      ref.watch(
        getSettingsStreamProvider.select(
          (settings) => switch (settings.value) {
            final s? => _shownBy(s, itemType),
            null => null,
          },
        ),
      );
      return ref.read(getSettingsStreamProvider).value;
    });

/// What has a provider of its own, such as a filter, is not among these.
String _shownBy(Settings s, ItemType itemType) => jsonEncode([
  switch (itemType) {
    ItemType.manga => [
      s.displayType.index,
      s.libraryShowCategoryTabs,
      s.libraryShowContinueReadingButton,
      s.libraryShowNumbersOfItems,
      s.libraryDownloadedChapters,
      s.libraryShowLanguage,
      s.libraryLocalSource,
      s.sortLibraryManga,
    ],
    ItemType.anime => [
      s.animeDisplayType.index,
      s.animeLibraryShowCategoryTabs,
      s.animeLibraryShowContinueReadingButton,
      s.animeLibraryShowNumbersOfItems,
      s.animeLibraryDownloadedChapters,
      s.animeLibraryShowLanguage,
      s.animeLibraryLocalSource,
      s.sortLibraryAnime,
    ],
    ItemType.novel => [
      s.novelDisplayType.index,
      s.novelDisplayChosen,
      s.novelLibraryShowCategoryTabs,
      s.novelLibraryShowContinueReadingButton,
      s.novelLibraryShowNumbersOfItems,
      s.novelLibraryDownloadedChapters,
      s.novelLibraryShowLanguage,
      s.novelLibraryLocalSource,
      s.sortLibraryNovel,
    ],
  },
  // What the unread counts leave out.
  s.filterScanlatorList,
]);
