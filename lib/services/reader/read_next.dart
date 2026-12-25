import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/local_books/folder_rules.dart';
import 'package:mangayomi/services/reader/next_chapter.dart';
import 'package:mangayomi/utils/item_type_filters.dart';

/// A title offered at the end of another: the chapter a tap opens, and how
/// much of it is left.
typedef ReadNext = ({Manga manga, Chapter chapter, int left});

/// The one read last first, then by genres shared with [genres], the latest
/// read first; what is [onDevice] comes before the rest.
List<Manga> rankReadNext(
  Iterable<Manga> titles, {
  List<String>? genres,
  Set<int>? onDevice,
}) {
  Set<String> named(List<String>? list) => {
    for (final genre in list ?? const <String>[]) genre.trim().toLowerCase(),
  };
  final wanted = named(genres);
  final shared = <Manga, int>{
    for (final title in titles)
      title: named(title.genre).intersection(wanted).length,
  };
  List<Manga> rank(Iterable<Manga> group) {
    final ranked = group.toList()
      ..sort((a, b) {
        var order = shared[b]!.compareTo(shared[a]!);
        if (order == 0) order = (b.lastRead ?? 0).compareTo(a.lastRead ?? 0);
        if (order == 0) order = (b.dateAdded ?? 0).compareTo(a.dateAdded ?? 0);
        return order != 0 ? order : (a.name ?? '').compareTo(b.name ?? '');
      });
    Manga? last;
    for (final title in ranked) {
      if ((title.lastRead ?? 0) > (last?.lastRead ?? 0)) last = title;
    }
    if (last != null) {
      ranked
        ..remove(last)
        ..insert(0, last);
    }
    return ranked;
  }

  if (onDevice == null) return rank(shared.keys);
  return [
    ...rank(shared.keys.where((title) => onDevice.contains(title.id))),
    ...rank(shared.keys.where((title) => !onDevice.contains(title.id))),
  ];
}

/// Up to [limit] titles of [after]'s kind that the library shows and has
/// something left of, best first. [leftOf] tells how much that is.
Future<List<ReadNext>> findReadNext(
  Manga after, {
  required bool incognito,
  required bool offline,
  required int Function(Manga manga) leftOf,
  int limit = 6,
}) async {
  final unread = await chapterRepository.mangaIdsWithUnreadChapters();
  final removed =
      (settingsRepository.currentOrNull?.removedLocalFolders ?? const [])
          .toSet();
  final titles = [
    for (final title in shownInLibrary(
      mangaRepository.getFavoritesByItemType(after.itemType),
      categoryRepository.getAll(),
    ))
      if (title.id != after.id &&
          unread.contains(title.id) &&
          !((title.isLocalArchive ?? false) &&
              inRemovedFolder(title.link, removed)))
        title,
  ];
  final found = <ReadNext>[];
  // Only the titles offered are read further than this.
  for (final manga in rankReadNext(
    titles,
    genres: after.genre,
    onDevice: offline ? await _onDevice(titles) : null,
  )) {
    final left = leftOf(manga);
    if (left <= 0) continue;
    final chapter =
        openingChapterFor(manga, incognito: incognito, unreadOnly: true) ??
        firstUnreadChapterFor(manga);
    if (chapter == null ||
        (chapter.isRead ?? false) ||
        !canOpenChapter(manga, chapter)) {
      continue;
    }
    found.add((manga: manga, chapter: chapter, left: left));
    if (found.length == limit) break;
  }
  return found;
}

/// The local titles of [titles], and those with an unread download.
Future<Set<int>> _onDevice(List<Manga> titles) async {
  final downloaded = await downloadRepository.downloadedIds();
  return {
    for (final title in titles)
      if (title.isLocalArchive ?? false) title.id!,
    for (final chapter in chapterRepository.getAllByIds(downloaded))
      if (chapter != null && !(chapter.isRead ?? false)) ?chapter.mangaId,
  };
}
