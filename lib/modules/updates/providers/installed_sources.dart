import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/source_repository.dart';

/// Every installed, active source, shared by the rows of a long list.
final activeSourcesProvider = StreamProvider<List<Source>>(
  (ref) => sourceRepository.watchActiveExcludingHiddenItemTypes(
    hideManga: false,
    hideAnime: false,
    hideNovel: false,
  ),
);

/// Whether [manga]'s source is installed and active: the detail page's test.
bool hasInstalledSource(List<Source> sources, Manga manga) {
  final lang = manga.lang?.toLowerCase();
  final name = manga.source?.toLowerCase();
  if (lang == null || name == null) return false;
  return sources.any(
    (s) =>
        (s.isAdded ?? false) &&
        s.itemType == manga.itemType &&
        (s.lang ?? '').toLowerCase().contains(lang) &&
        (s.name ?? '').toLowerCase().contains(name),
  );
}
