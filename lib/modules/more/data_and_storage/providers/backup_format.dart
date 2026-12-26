// What kind of backup a file is and what restoring it would do, without
// writing.
import 'dart:convert';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:collection/collection.dart';
import 'package:crypto/crypto.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupAnime.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupAniyomi.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupCategory.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupMihon.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupSource.pb.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/local_books/local_folders.dart'
    show storedLocalFolders;
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:path/path.dart' as p;
import 'package:protobuf/protobuf.dart';

enum BackupType { unknown, mangayomi, mihon, aniyomi, kotatsu, neko }

BackupType checkBackupType(String path, Archive archive) {
  // Its own name alone: a folder called "neko" says nothing about a file.
  final name = p.basename(path);
  // By content, so that a renamed backup is recognized.
  if ((archive.files.firstOrNull?.name ?? "").endsWith(".backup.db")) {
    return BackupType.mangayomi;
  } else if ({for (final file in archive.files) file.name}
      .containsAll(const {'categories', 'favourites'})) {
    // Kotatsu's own, and those of its forks under names of theirs.
    return BackupType.kotatsu;
  } else if (name.toLowerCase().endsWith(".tachibk") ||
      name.toLowerCase().endsWith(".proto.gz")) {
    return name.contains("xyz.jmir.tachiyomi.mi") || name.contains("aniyomi.mi")
        ? BackupType.aniyomi
        : name.contains("tachiyomi") ||
              name.contains("mihon") ||
              name.contains("komikku")
        ? BackupType.mihon
        : name.contains("neko")
        ? BackupType.neko
        // Other forks name files their own way. Read as Aniyomi's, Mihon's plus
        // anime, a manga-only one (Madomi…) just yields no anime.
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

/// Whether a file that was opened, dropped or picked is a backup to restore
/// rather than something to import.
bool isBackupFile(String path) {
  final name = p.basename(path).toLowerCase();
  if (const ['.backup', '.tachibk', '.proto.gz'].any(name.endsWith)) {
    return true;
  }
  // Kotatsu's are zips, as a volume of comics can be.
  if (!name.endsWith('.zip') && !name.endsWith('.bk')) return false;
  try {
    return peekBackupType(path) != BackupType.unknown;
  } catch (_) {
    return false;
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

/// The anime of an Aniyomi backup.
typedef TachiBkAnime = ({
  List<BackupAnime> entries,
  List<BackupCategory> categories,
  List<BackupSource> sources,
});

/// A backup of Mihon's family: the manga, and for Aniyomi the anime, whose
/// lists an older version of it wrote under other numbers.
Future<({BackupMihon backup, TachiBkAnime? anime})> readTachiBkBackup(
  String path,
  BackupType type,
) async {
  final content = await Isolate.run(() {
    final inputStream = InputFileStream(path);
    try {
      return GZipDecoder().decodeBytes(inputStream.toUint8List());
    } finally {
      inputStream.closeSync();
    }
  });
  final backup = BackupMihon.create()
    ..mergeFromCodedBufferReader(
      CodedBufferReader(content, sizeLimit: 250 << 20),
    );
  if (type != BackupType.aniyomi) return (backup: backup, anime: null);
  final anime = BackupAniyomi.fromBuffer(content);
  List<T> either<T>(List<T> now, List<T> before) =>
      now.isNotEmpty ? now : before;
  return (
    backup: backup,
    anime: (
      entries: either(anime.backupAnime, anime.legacyBackupAnime),
      categories: either(
        anime.backupAnimeCategories,
        anime.legacyBackupAnimeCategories,
      ),
      sources: either(anime.backupAnimeSources, anime.legacyBackupAnimeSources),
    ),
  );
}

Future<TachiBkImportPreview?> previewTachiBkImport(String path) async {
  final backupType = peekBackupType(path);
  if (backupType != BackupType.mihon &&
      backupType != BackupType.aniyomi &&
      backupType != BackupType.neko) {
    return null;
  }
  final (:backup, :anime) = await readTachiBkBackup(path, backupType);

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

  int newSeries = 0, updatedSeries = 0, newChapters = 0;
  final byType = <ItemType, int>{};
  // The titles of one kind: each a source id, a link and the chapters' links.
  void count(
    ItemType itemType,
    Iterable<BackupSource> sources,
    MihonTitles titles,
    Iterable<(int, String, List<String>)> entries,
  ) {
    byType[itemType] = entries.length;
    for (final (sourceId, url, chapterUrls) in entries) {
      final name =
          sources
              .firstWhereOrNull((s) => protoInt(s.sourceId) == sourceId)
              ?.name ??
          "Unknown";
      if (!installedSourceNames.contains((itemType, name.toLowerCase()))) {
        unmatchedSources[name] = itemType;
      }
      final existing = titles.find(sourceId, url, chapterUrls);
      if (existing != null) {
        updatedSeries++;
        final existingUrls = chapterRepository
            .getAllByMangaId(existing.id)
            .map((c) => c.url)
            .whereType<String>()
            .toSet();
        newChapters += chapterUrls
            .where((u) => !existingUrls.contains(u))
            .length;
      } else {
        newSeries++;
        newChapters += chapterUrls.length;
      }
    }
  }

  count(
    ItemType.manga,
    backup.backupSources,
    MihonTitles(
      ItemType.manga,
      backup.backupSources,
      neko: backupType == BackupType.neko,
    ),
    [
      for (final m in backup.backupManga)
        (protoInt(m.source), m.url, [for (final c in m.chapters) c.url]),
    ],
  );

  if (anime != null) {
    categoryNames.addAll(anime.categories.map((c) => c.name));
    count(
      ItemType.anime,
      anime.sources,
      MihonTitles(ItemType.anime, anime.sources),
      [
        for (final a in anime.entries)
          (protoInt(a.source), a.url, [for (final e in a.episodes) e.url]),
      ],
    );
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

/// The language of the Mihon source [id] called [name], which a backup does
/// not say: Mihon makes a source's id from its name, language and version.
String? mihonSourceLang(String name, int id) {
  // The app's spelling of the codes Mihon writes otherwise.
  const spelled = {'pt-BR': 'pt-br', 'zh-Hans': 'zh', 'zh-Hant': 'zh-tw'};
  for (final code in {...spelled.keys, ...languagesMap.values}) {
    for (var version = 1; version <= 3; version++) {
      final digest = md5.convert(
        utf8.encode('${name.toLowerCase()}/$code/$version'),
      );
      final hash = digest.bytes.take(8).fold(0, (v, byte) => v << 8 | byte);
      if (hash & 0x7fffffffffffffff == id) return spelled[code] ?? code;
    }
  }
  return null;
}

/// The one of [named] that a source in [wanted] means: one of that language,
/// else one that covers all. Any, when the language is unknown.
T? _inLanguage<T>(
  Iterable<T> named,
  String? wanted,
  String? Function(T) languageOf,
) =>
    named.firstWhereOrNull((e) => languageOf(e)?.toLowerCase() == wanted) ??
    named.firstWhereOrNull(
      (e) =>
          wanted == null ||
          wanted == 'all' ||
          const [null, '', 'all'].contains(languageOf(e)),
    );

/// A Mihon backup's source as it is here: its name, the installed extension
/// that stands for it, and its language where that is known.
typedef MihonSource = ({String name, Source? installed, String? lang});

/// What the titles of one kind in a Mihon backup are on this device.
class MihonTitles {
  MihonTitles(
    this.itemType,
    Iterable<BackupSource> sources, {
    this.sourceDecisions = const {},
    this.neko = false,
  }) : _names = {for (final s in sources) protoInt(s.sourceId): s.name};

  final ItemType itemType;

  /// For a source the backup names, the installed one picked to stand in.
  final Map<String, int> sourceDecisions;

  /// Neko keeps MangaDex alone.
  final bool neko;

  final Map<int, String> _names;
  final _sources = <int, MihonSource>{};
  late final _installed = installedSourcesFor(itemType);
  late final _byLink = mangaRepository
      .getByItemType(itemType)
      .where((m) => m.link != null)
      .groupListsBy((m) => m.link!);

  MihonSource sourceOf(int id) => _sources[id] ??= _resolve(id);

  MihonSource _resolve(int id) {
    final name = _names[id] ?? 'Unknown';
    final lang = mihonSourceLang(name, id);
    final picked = sourceDecisions[name];
    final installed = picked != null
        ? sourceRepository.getById(picked)
        : _inLanguage(
            _installed.where(
              (s) => s.name?.toLowerCase() == name.toLowerCase(),
            ),
            lang,
            (s) => s.lang,
          );
    return (
      name: installed?.name ?? (neko ? 'MangaDex' : name),
      installed: installed,
      lang: installed?.lang ?? lang,
    );
  }

  /// Links are paths that sources share, so the source and its language count
  /// too. [chapterUrls] are those of the backup's entry.
  Manga? find(int id, String url, Iterable<String> chapterUrls) {
    final source = sourceOf(id);
    final names = {source.name.toLowerCase(), _names[id]?.toLowerCase()};
    final named = (_byLink[url] ?? const <Manga>[]).where(
      (m) => names.contains(m.source?.toLowerCase()),
    );
    final urls = chapterUrls.toSet();
    return _inLanguage(named, source.lang?.toLowerCase(), (m) => m.lang) ??
        // The editions of a source's languages differ in their chapters, so
        // shared ones show that only the row's language is off.
        named.firstWhereOrNull(
          (m) =>
              _languageUnsure(m) &&
              chapterRepository
                  .getAllByMangaId(m.id)
                  .any((c) => urls.contains(c.url)),
        );
  }

  /// Gives [manga] the language of the backup's source [id] where its own may
  /// only stand for an unknown one.
  void placeLanguage(Manga manga, int id) {
    if (_languageUnsure(manga)) manga.lang = sourceOf(id).lang ?? manga.lang;
  }

  /// `en` is what a title whose language nothing told was saved as.
  bool _languageUnsure(Manga m) => m.lang == 'en' && m.sourceId == null;
}

/// Links are paths that sources share. Null without a link: it matches nothing.
String? mangaIdentity(Manga m) => (m.link ?? '').isEmpty
    ? null
    : '${m.itemType.index}|${m.source}|${m.lang}|${m.link}';

/// A local title is found by its path inside the folder, whatever the folder is
/// called on this device.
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

/// [previewTachiBkImport] for the app's own format, already decrypted.
TachiBkImportPreview previewMangayomiBackup(Map<String, dynamic> backup) {
  final mangaList = backupManga(backup);
  final chapterList = backupChapters(backup);
  final categoryList = backupCategories(backup);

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

List<Manga>? backupManga(Map<String, dynamic> backup) =>
    (backup["manga"] as List?)
        ?.map((e) => Manga.fromJson(e)..itemType = convertToItemType(e))
        .toList();

List<Chapter>? backupChapters(Map<String, dynamic> backup) =>
    (backup["chapters"] as List?)?.map((e) => Chapter.fromJson(e)).toList();

List<Category>? backupCategories(Map<String, dynamic> backup) =>
    (backup["categories"] as List?)
        ?.map(
          (e) =>
              Category.fromJson(e)..forItemType = convertToItemTypeCategory(e),
        )
        .toList();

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

/// When a row was last changed, in milliseconds: Mihon's own database counts
/// in seconds, some of its forks write milliseconds.
int changedAtMillis(Object value) {
  final at = protoInt(value);
  return at < 100000000000 ? at * 1000 : at;
}
