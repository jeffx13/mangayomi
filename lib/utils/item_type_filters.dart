import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';

List<ItemType> visibleItemTypes(List<String> hideItems) {
  return [
    if (!hideItems.contains("/MangaLibrary")) ItemType.manga,
    if (!hideItems.contains("/AnimeLibrary")) ItemType.anime,
    if (!hideItems.contains("/NovelLibrary")) ItemType.novel,
  ];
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
