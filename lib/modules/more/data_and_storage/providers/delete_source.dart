import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_merge.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;

class LibrarySourceGroup {
  LibrarySourceGroup({
    required this.sourceId,
    required this.sourceName,
    required this.lang,
    required this.itemType,
    required this.mangaCount,
  });

  final int? sourceId;
  final String sourceName;
  final String? lang;
  final ItemType itemType;
  final int mangaCount;
}

List<LibrarySourceGroup> librarySourceGroups({bool favoritesOnly = false}) {
  final counts = <String, LibrarySourceGroup>{};
  final mangas = favoritesOnly
      ? mangaRepository.getFavorites()
      : mangaRepository.getAll();
  for (final m in mangas) {
    final key = "${m.sourceId}|${m.source}|${m.lang}|${m.itemType.index}";
    final existing = counts[key];
    counts[key] = LibrarySourceGroup(
      sourceId: m.sourceId,
      sourceName: m.source ?? "Unknown",
      lang: m.lang,
      itemType: m.itemType,
      mangaCount: (existing?.mangaCount ?? 0) + 1,
    );
  }
  final list = counts.values.toList()
    ..sort((a, b) => b.mangaCount.compareTo(a.mangaCount));
  return list;
}

List<Manga> mangaForGroup(
  LibrarySourceGroup group, {
  bool favoritesOnly = false,
}) {
  return mangaRepository.getAll().where((m) {
    if (favoritesOnly && !(m.favorite ?? false)) return false;
    if (m.itemType != group.itemType) return false;
    if (group.sourceId != null) return m.sourceId == group.sourceId;
    return m.sourceId == null &&
        m.source == group.sourceName &&
        m.lang == group.lang;
  }).toList();
}

class DeleteSourceCounts {
  DeleteSourceCounts({
    required this.mangaCount,
    required this.chapterCount,
    required this.historyCount,
    required this.updateCount,
  });

  final int mangaCount;
  final int chapterCount;
  final int historyCount;
  final int updateCount;
}

DeleteSourceCounts previewDeleteSource(List<Manga> mangaList) {
  final mangaIds = mangaList.map((m) => m.id!).toList();
  final chapterCount = mangaIds.isEmpty
      ? 0
      : chapterRepository.countByMangaIds(mangaIds);
  final historyCount = mangaIds.isEmpty
      ? 0
      : historyRepository.countByMangaIds(mangaIds);
  final updateCount = mangaIds.isEmpty
      ? 0
      : updateRepository.countByMangaIds(mangaIds);
  return DeleteSourceCounts(
    mangaCount: mangaList.length,
    chapterCount: chapterCount,
    historyCount: historyCount,
    updateCount: updateCount,
  );
}

Future<void> deleteSourceLibrary(
  List<Manga> mangaList,
  LibrarySourceGroup group, {
  bool alsoRemoveExtension = false,
  bool keepHistory = false,
  bool keepDownloads = false,
}) async {
  if (!keepDownloads) {
    for (final manga in mangaList) {
      final chapters = chapterRepository.getAllByMangaId(manga.id);
      for (final chapter in chapters) {
        chapter.manga.value = manga;
        await chapter.deleteDownloadedFiles();
      }
    }
  }
  await mangaRepository.deleteLibrarySourceGroup(
    mangaList,
    removeSourceId: alsoRemoveExtension ? group.sourceId : null,
    keepHistory: keepHistory,
    keepDownloads: keepDownloads,
  );
}

// Union-find: A~B and B~C put A, B and C together even where A and C differ.
List<List<T>> _clusterByPairwiseMatch<T>(
  List<T> items,
  bool Function(T a, T b) matches,
) {
  final n = items.length;
  final parent = List.generate(n, (i) => i);
  int find(int x) {
    while (parent[x] != x) {
      parent[x] = parent[parent[x]];
      x = parent[x];
    }
    return x;
  }

  void union(int x, int y) {
    final rx = find(x), ry = find(y);
    if (rx != ry) parent[rx] = ry;
  }

  for (var i = 0; i < n; i++) {
    for (var j = i + 1; j < n; j++) {
      if (matches(items[i], items[j])) union(i, j);
    }
  }
  final clusters = <int, List<T>>{};
  for (var i = 0; i < n; i++) {
    clusters.putIfAbsent(find(i), () => []).add(items[i]);
  }
  return clusters.values.where((g) => g.length > 1).toList();
}

class DuplicateMangaCluster {
  DuplicateMangaCluster(this.mangaList);

  final List<Manga> mangaList;
}

String _normalizeMangaTitle(String name) =>
    name.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

bool _looksLikeSameManga(Manga a, Manga b) {
  final ta = _normalizeMangaTitle(a.name ?? '');
  final tb = _normalizeMangaTitle(b.name ?? '');
  return ta.isNotEmpty && ta == tb;
}

List<DuplicateMangaCluster> findDuplicateMangaClusters(List<Manga> mangaList) {
  return _clusterByPairwiseMatch(
    mangaList,
    _looksLikeSameManga,
  ).map(DuplicateMangaCluster.new).toList();
}

class MergeMangaPreview {
  MergeMangaPreview({
    required this.totalChapters,
    required this.duplicateChapters,
    required this.duplicateTracks,
  });

  final int totalChapters;
  final int duplicateChapters;
  final int duplicateTracks;

  int get keptChapters => totalChapters - duplicateChapters;
}

String? _chapterDedupKey(Chapter c) =>
    (c.url ?? '').isNotEmpty ? c.url!.getUrlWithoutDomain : null;

MergeMangaPreview previewMergeManga(Manga primary, List<Manga> others) {
  final seenUrlKeys = <String>{
    for (final c in chapterRepository.getAllByMangaId(primary.id))
      ?_chapterDedupKey(c),
  };
  var totalChapters = 0;
  var duplicateChapters = 0;
  for (final other in others) {
    for (final c in chapterRepository.getAllByMangaId(other.id)) {
      totalChapters++;
      final key = _chapterDedupKey(c);
      if (key == null) continue;
      if (!seenUrlKeys.add(key)) duplicateChapters++;
    }
  }

  final seenLinks = <(int?, int?)>{
    for (final t in trackRepository.getAllByMangaId(primary.id))
      (t.syncId, t.season),
  };
  var duplicateTracks = 0;
  for (final other in others) {
    for (final t in trackRepository.getAllByMangaId(other.id)) {
      if (t.syncId != null && !seenLinks.add((t.syncId, t.season))) {
        duplicateTracks++;
      }
    }
  }

  return MergeMangaPreview(
    totalChapters: totalChapters,
    duplicateChapters: duplicateChapters,
    duplicateTracks: duplicateTracks,
  );
}

/// [others] folded into [primary], their downloads moved into its folder:
/// those of chapters it already has are deleted.
Future<void> mergeMangaGroup(Manga primary, List<Manga> others) async {
  final urlKeys = <String>{
    for (final c in chapterRepository.getAllByMangaId(primary.id))
      ?_chapterDedupKey(c),
  };
  for (final other in others) {
    for (final chapter in chapterRepository.getAllByMangaId(other.id)) {
      final key = _chapterDedupKey(chapter);
      final duplicate = key != null && !urlKeys.add(key);
      if (downloadRepository.getById(chapter.id!) == null) continue;
      chapter.manga.value = other;
      // In one folder the files are where the kept title looks already.
      if (await _shareDownloadFolder(chapter, other, primary)) continue;
      if (duplicate) {
        await chapter.deleteDownloadedFiles();
      } else {
        await _moveDownload(chapter, primary);
      }
    }
  }

  await mergeTitles(primary, others);
}

Future<bool> _shareDownloadFolder(Chapter chapter, Manga a, Manga b) async {
  Future<String> folder(Manga manga) async {
    chapter.manga.value = manga;
    return (await StorageProvider().getMangaMainDirectory(chapter))!.path;
  }

  final other = await folder(b);
  return p.equals(await folder(a), other);
}

/// Into [title]'s folder; where a chapter there has the plain name, the files
/// take the chapter's id into theirs.
Future<void> _moveDownload(Chapter chapter, Manga title) async {
  final files = [
    for (final file in await chapter.downloadedFilesOnDisk())
      if (FileSystemEntity.typeSync(file.path) != FileSystemEntityType.notFound)
        file,
  ];
  if (files.isEmpty) return;
  final record = downloadRepository.getById(chapter.id!)!;
  final old = downloadNames(chapter);
  chapter.manga.value = title;
  final folder = (await downloadDirectories(chapter)).first.path;
  // In the download location each file is in: a rename can't cross drives.
  String destination(FileSystemEntity file, String name) => p.join(
    p.dirname(p.dirname(p.dirname(file.path))),
    p.basename(p.dirname(folder)),
    p.basename(folder),
    name,
  );
  var names = old;
  if (record.namedById != true &&
      (namesakeHoldsPlainName(
            chapter,
            chapterRepository.getAllByMangaId(title.id),
          ) ||
          files.any(
            (f) =>
                FileSystemEntity.typeSync(destination(f, p.basename(f.path))) !=
                FileSystemEntityType.notFound,
          ))) {
    names = downloadNames(chapter, namedById: true);
    await downloadRepository.save(record..namedById = true);
  }
  final renamed = {
    // The raw name older builds saved under.
    '${chapter.name}.cbz': names.files.first,
    for (var i = 0; i < names.files.length; i++) old.files[i]: names.files[i],
    for (var i = 0; i < names.folders.length; i++)
      old.folders[i]: names.folders[i],
  };
  for (final file in files) {
    final name = p.basename(file.path);
    final target = destination(file, renamed[name] ?? name);
    try {
      Directory(p.dirname(target)).createSync(recursive: true);
      file.renameSync(target);
    } on FileSystemException catch (error) {
      AppLogger.log(
        'merge: ${file.path} stays: $error',
        logLevel: LogLevel.warning,
      );
    }
  }
}
