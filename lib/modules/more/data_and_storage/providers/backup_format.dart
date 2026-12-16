// Detecting what kind of backup a file is, and previewing what restoring it
// would do, without writing anything to local storage. Kept apart from
// restore.dart (which actually performs the write) so a backup can be
// inspected - format, conflicts, counts - before the user commits to
// anything destructive.
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:collection/collection.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupAniyomi.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupMihon.pb.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/local_books/local_folders.dart'
    show storedLocalFolders;
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:protobuf/protobuf.dart';

enum BackupType { unknown, mangayomi, mihon, aniyomi, kotatsu, neko }

BackupType checkBackupType(String path, Archive archive) {
  // Detect by content: a renamed backup wasn't recognized.
  if ((archive.files.firstOrNull?.name ?? "").endsWith(".backup.db")) {
    return BackupType.mangayomi;
  } else if (path.toLowerCase().contains("kotatsu") &&
      archive.files.where((f) {
            switch (f.name) {
              case "categories":
              case "favourites":
                return true;
              default:
                return false;
            }
          }).length ==
          2) {
    return BackupType.kotatsu;
  } else if (path.toLowerCase().endsWith(".tachibk") ||
      path.toLowerCase().endsWith(".proto.gz")) {
    return path.contains("xyz.jmir.tachiyomi.mi") || path.contains("aniyomi.mi")
        ? BackupType.aniyomi
        : path.contains("tachiyomi") ||
              path.contains("mihon") ||
              path.contains("komikku")
        ? BackupType.mihon
        : path.contains("neko")
        ? BackupType.neko
        // Other forks name files their own way. Aniyomi's format is Mihon's
        // plus anime fields Mihon never uses, so reading it that way keeps
        // anime from anime forks and finds none in manga-only ones (Madomi…).
        : BackupType.aniyomi;
  }
  return BackupType.unknown;
}

BackupType peekBackupType(String path) {
  final inputStream = InputFileStream(path);
  try {
    final archive = ZipDecoder().decodeStream(inputStream);
    return checkBackupType(path, archive);
  } finally {
    inputStream.closeSync();
  }
}

class TachiBkImportPreview {
  TachiBkImportPreview({
    required this.conflictingCategories,
    required this.unmatchedSourceNames,
    required this.newSeriesCount,
    required this.updatedSeriesCount,
    required this.newChapterCount,
    this.titlesByType = const {},
    this.localBooks = 0,
    this.missingLocalFolders = const [],
  });

  final List<String> conflictingCategories;

  final Map<String, ItemType> unmatchedSourceNames;

  final int newSeriesCount;
  final int updatedSeriesCount;
  final int newChapterCount;

  /// The titles the backup holds, by kind.
  final Map<ItemType, int> titlesByType;

  /// The kinds it holds titles of.
  Set<ItemType> get kinds => {
    for (final MapEntry(key: kind, value: count) in titlesByType.entries)
      if (count > 0) kind,
  };

  /// How many of them are local books, and which of their folders are not set
  /// up on this device.
  final int localBooks;
  final List<String> missingLocalFolders;
}

Future<TachiBkImportPreview?> previewTachiBkImport(String path) async {
  final backupType = peekBackupType(path);
  if (backupType != BackupType.mihon &&
      backupType != BackupType.aniyomi &&
      backupType != BackupType.neko) {
    return null;
  }
  final content = await Isolate.run(() {
    final inputStream = InputFileStream(path);
    try {
      return GZipDecoder().decodeBytes(inputStream.toUint8List());
    } finally {
      inputStream.closeSync();
    }
  });
  final backup = BackupMihon.create();
  backup.mergeFromCodedBufferReader(
    CodedBufferReader(content, sizeLimit: 250 << 20),
  );

  final existingCategoryNames = categoryRepository
      .getAll()
      .map((c) => c.name)
      .whereType<String>()
      .toSet();
  final categoryNames = <String>{for (var c in backup.backupCategories) c.name};

  final installedSourceNames = sourceRepository
      .getAll()
      .where((s) => s.isAdded ?? false)
      .map((s) => (s.itemType, s.name?.toLowerCase()))
      .toSet();
  final unmatchedSources = <String, ItemType>{};

  final existingMangaByLink = {
    for (var m in mangaRepository.getByItemType(ItemType.manga))
      if (m.link != null) m.link!: m,
  };
  int newSeries = 0, updatedSeries = 0, newChapters = 0;
  final byType = <ItemType, int>{ItemType.manga: backup.backupManga.length};
  for (var m in backup.backupManga) {
    final sourceId = protoInt(m.source);
    final srcName =
        backup.backupSources
            .firstWhereOrNull((s) => protoInt(s.sourceId) == sourceId)
            ?.name ??
        "Unknown";
    if (!installedSourceNames.contains((
      ItemType.manga,
      srcName.toLowerCase(),
    ))) {
      unmatchedSources[srcName] = ItemType.manga;
    }
    final existing = existingMangaByLink[m.url];
    if (existing != null) {
      updatedSeries++;
      final existingUrls = chapterRepository
          .getAllByMangaId(existing.id)
          .map((c) => c.url)
          .whereType<String>()
          .toSet();
      newChapters += m.chapters
          .where((c) => !existingUrls.contains(c.url))
          .length;
    } else {
      newSeries++;
      newChapters += m.chapters.length;
    }
  }

  if (backupType == BackupType.aniyomi) {
    final backupAnime = BackupAniyomi.fromBuffer(content);
    final animeCategories = backupAnime.backupAnimeCategories.isNotEmpty
        ? backupAnime.backupAnimeCategories
        : backupAnime.legacyBackupAnimeCategories;
    final animeEntries = backupAnime.backupAnime.isNotEmpty
        ? backupAnime.backupAnime
        : backupAnime.legacyBackupAnime;
    final animeSources = backupAnime.backupAnimeSources.isNotEmpty
        ? backupAnime.backupAnimeSources
        : backupAnime.legacyBackupAnimeSources;
    categoryNames.addAll(animeCategories.map((c) => c.name));
    final existingAnimeByLink = {
      for (var m in mangaRepository.getByItemType(ItemType.anime))
        if (m.link != null) m.link!: m,
    };
    byType[ItemType.anime] = animeEntries.length;
    for (var a in animeEntries) {
      final sourceId = protoInt(a.source);
      final srcName =
          animeSources
              .firstWhereOrNull((s) => protoInt(s.sourceId) == sourceId)
              ?.name ??
          "Unknown";
      if (!installedSourceNames.contains((
        ItemType.anime,
        srcName.toLowerCase(),
      ))) {
        unmatchedSources[srcName] = ItemType.anime;
      }
      final existing = existingAnimeByLink[a.url];
      if (existing != null) {
        updatedSeries++;
        final existingUrls = chapterRepository
            .getAllByMangaId(existing.id)
            .map((c) => c.url)
            .whereType<String>()
            .toSet();
        newChapters += a.episodes
            .where((c) => !existingUrls.contains(c.url))
            .length;
      } else {
        newSeries++;
        newChapters += a.episodes.length;
      }
    }
  }

  return TachiBkImportPreview(
    conflictingCategories: categoryNames
        .where(existingCategoryNames.contains)
        .toList(),
    unmatchedSourceNames: unmatchedSources,
    newSeriesCount: newSeries,
    updatedSeriesCount: updatedSeries,
    newChapterCount: newChapters,
    titlesByType: byType,
  );
}

List<Source> installedSourcesFor(ItemType itemType) => sourceRepository
    .getAll()
    .where((s) => s.itemType == itemType && (s.isAdded ?? false))
    .toList();

/// What makes a title the same one in a backup and in the library: links are
/// paths that different sources share, so the source counts too. Null for a
/// title without a link, which matches nothing.
String? mangaIdentity(Manga m) => (m.link ?? '').isEmpty
    ? null
    : '${m.itemType.index}|${m.source}|${m.lang}|${m.link}';

/// The titles in the library, found again by what a backup says of one. A
/// local title is the same on any device that has it, whatever the folder is
/// called there: it is found by its path inside the folder.
class ExistingMangaIndex {
  ExistingMangaIndex() : this.of(mangaRepository.getAll());

  ExistingMangaIndex.of(Iterable<Manga> rows) {
    for (final m in rows) {
      if (isLocalTitle(m)) {
        _local.putIfAbsent(m.itemType, () => {})[m.link ?? ''] = m;
      } else if (mangaIdentity(m) case final key?) {
        _byKey[key] = m;
      }
    }
  }

  final _byKey = <String, Manga>{};
  final _local = <ItemType, Map<String, Manga>>{};

  Manga? find(Manga incoming) {
    if (!isLocalTitle(incoming)) {
      final key = mangaIdentity(incoming);
      return key == null ? null : _byKey[key];
    }
    final rows = _local[incoming.itemType];
    if (rows == null) return null;
    return rows[matchLocalTitle(incoming.link ?? '', rows.keys)];
  }
}

/// Same preview shape as previewTachiBkImport, but for the native
/// mangayomi backup format - already-decoded (and, for encrypted backups,
/// already-decrypted) JSON rather than a path to re-read from disk.
TachiBkImportPreview previewMangayomiBackup(Map<String, dynamic> backup) {
  final mangaList = (backup["manga"] as List?)
      ?.map((e) => Manga.fromJson(e)..itemType = convertToItemType(e))
      .toList();
  final chapterList = (backup["chapters"] as List?)
      ?.map((e) => Chapter.fromJson(e))
      .toList();
  final categoryList = (backup["categories"] as List?)
      ?.map(
        (e) => Category.fromJson(e)..forItemType = convertToItemTypeCategory(e),
      )
      .toList();

  final existingCategoryNames = categoryRepository
      .getAll()
      .map((c) => c.name)
      .whereType<String>()
      .toSet();
  final categoryNames = <String>{
    for (final c in categoryList ?? <Category>[])
      if (c.name != null) c.name!,
  };

  final installedSourceNames = sourceRepository
      .getAll()
      .where((s) => s.isAdded ?? false)
      .map((s) => (s.itemType, s.name?.toLowerCase()))
      .toSet();
  final unmatchedSources = <String, ItemType>{};

  final existingManga = ExistingMangaIndex();
  final chaptersByMangaId = <int, List<Chapter>>{};
  for (final c in chapterList ?? <Chapter>[]) {
    if (c.mangaId == null) continue;
    chaptersByMangaId.putIfAbsent(c.mangaId!, () => []).add(c);
  }

  int newSeries = 0, updatedSeries = 0, newChapters = 0;
  final byType = <ItemType, int>{};
  final localLinks = <String>[];
  for (final m in mangaList ?? <Manga>[]) {
    final srcName = m.source ?? "Unknown";
    // Local files come from no extension.
    if (m.isLocalArchive != true &&
        !installedSourceNames.contains((m.itemType, srcName.toLowerCase()))) {
      unmatchedSources[srcName] = m.itemType;
    }
    byType.update(m.itemType, (n) => n + 1, ifAbsent: () => 1);
    if (isLocalTitle(m)) localLinks.add(m.link ?? '');
    final existing = existingManga.find(m);
    final mangaChapters = m.id != null
        ? chaptersByMangaId[m.id!] ?? const <Chapter>[]
        : const <Chapter>[];
    if (existing != null) {
      updatedSeries++;
      final existingUrls = chapterRepository
          .getAllByMangaId(existing.id)
          .map((c) => c.url)
          .whereType<String>()
          .toSet();
      newChapters += mangaChapters
          .where((c) => c.url != null && !existingUrls.contains(c.url))
          .length;
    } else {
      newSeries++;
      newChapters += mangaChapters.length;
    }
  }

  final local = summarizeLocalBooks(localLinks, {
    'local',
    for (final f in storedLocalFolders(settingsRepository.current))
      f.name ?? '',
  });
  return TachiBkImportPreview(
    conflictingCategories: categoryNames
        .where(existingCategoryNames.contains)
        .toList(),
    unmatchedSourceNames: unmatchedSources,
    newSeriesCount: newSeries,
    updatedSeriesCount: updatedSeries,
    newChapterCount: newChapters,
    titlesByType: byType,
    localBooks: local.books,
    missingLocalFolders: local.missingFolders,
  );
}

ItemType convertToItemType(Map<String, dynamic> backup) {
  final isManga = backup['isManga'];
  return isManga == null
      ? ItemType.values[backup['itemType'] ?? 0]
      : isManga
      ? ItemType.manga
      : ItemType.anime;
}

ItemType convertToItemTypeCategory(Map<String, dynamic> backup) {
  final forManga = backup['forManga'];
  return forManga == null
      ? ItemType.values[backup['forItemType'] ?? 0]
      : forManga
      ? ItemType.manga
      : ItemType.anime;
}

int protoInt(Object value) {
  if (value is int) {
    return value;
  }
  return (value as dynamic).toInt() as int;
}

int secondsToMillis(Object seconds) => protoInt(seconds) * 1000;

Status convertStatusFromTachiBk(int idx) {
  switch (idx) {
    case 1:
      return Status.ongoing;
    case 2:
      return Status.completed;
    case 4:
      return Status.publishingFinished;
    case 5:
      return Status.canceled;
    case 6:
      return Status.onHiatus;
    default:
      return Status.unknown;
  }
}
