import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/reader/chapter_progress.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;

/// A title with finished downloads, those chapters in story order.
typedef DownloadedTitle = ({Manga manga, List<Chapter> chapters});

/// A file or folder of a download.
typedef FoundFile = ({String path, int bytes});

/// What to look for in a title's download folders, by chapter id.
typedef TitleSearch = ({
  List<String> folders,
  Map<int, DownloadNames> chapters,
});

/// Finished downloads only, without [open] chapters and local titles, whose
/// files are the person's own.
List<DownloadedTitle> downloadedTitles({Set<int> open = const {}}) {
  final ids = [
    for (final record in downloadRepository.getCompleted())
      if (!isDownloadScheduled(record.id) && !open.contains(record.id))
        record.id!,
  ];
  return _byTitle(chapterRepository.getAllByIds(ids).nonNulls);
}

List<DownloadedTitle> _byTitle(Iterable<Chapter> chapters) {
  final byManga = groupBy(chapters, (c) => c.mangaId);
  final mangas = mangaRepository.getAllByIds([...byManga.keys.nonNulls]);
  return [
    for (final manga in mangas.nonNulls)
      if (!(manga.isLocalArchive ?? false))
        (
          manga: manga,
          chapters: ChapterOrder(manga.name ?? '', [
            for (final chapter in byManga[manga.id]!)
              chapter..manga.value = manga,
          ]).chapters,
        ),
  ];
}

/// The chapters of the titles [ids] that have a download, finished or not.
List<Chapter> downloadsOf(Set<int> ids) => [
  for (final chapter in chapterRepository.getAllByIds([
    for (final record in downloadRepository.getAll()) record.id!,
  ]))
    if (ids.contains(chapter?.mangaId)) chapter!,
];

/// Whether "Delete what is read and watched" takes [chapter]: not one kept by
/// a bookmark, nor one taken up again.
bool isDoneWith(Chapter chapter) =>
    !(chapter.isBookmarked ?? false) &&
    isFinished(chapter.manga.value!.itemType, chapter);

/// The names and folders of the downloads of [titles], taken while their
/// records say what the files are called.
Future<List<TitleSearch>> searchesFor(List<DownloadedTitle> titles) async => [
  for (final (:manga, :chapters) in titles)
    (
      folders: [
        for (final folder in await downloadDirectories(
          chapters.first..manga.value = manga,
        ))
          folder.path,
      ],
      chapters: {for (final c in chapters) c.id!: downloadNames(c)},
    ),
];

/// The files and folders of each chapter [searches] name, with their sizes.
/// Every folder is listed once, however many chapters it holds.
Map<int, List<FoundFile>> findDownloadFiles(List<TitleSearch> searches) {
  final found = <int, List<FoundFile>>{};
  for (final search in searches) {
    final files = <String, List<int>>{};
    final folders = <String, List<int>>{};
    final segments = <String, int>{};
    for (final MapEntry(key: id, value: names) in search.chapters.entries) {
      found[id] = [];
      for (final name in names.files) {
        (files[_onDisk(name)] ??= []).add(id);
      }
      for (final name in names.folders) {
        (folders[_onDisk(name)] ??= []).add(id);
      }
      segments[names.segments] = id;
    }
    // An unfinished video's segment folders end in the stream's hash.
    final segmentFolder = RegExp(r'^\.tmp_hls_\d+_');
    for (final folder in search.folders) {
      final List<FileSystemEntity> entries;
      try {
        entries = Directory(folder).listSync(followLinks: false);
      } on FileSystemException {
        continue;
      }
      for (final entry in entries) {
        final name = p.basename(entry.path);
        final ids = switch (entry) {
          File() => files[name],
          Directory() =>
            folders[name] ?? [?segments[segmentFolder.stringMatch(name)]],
          _ => null,
        };
        if (ids == null || ids.isEmpty) continue;
        final file = (path: entry.path, bytes: _sizeOf(entry));
        for (final id in ids) {
          found[id]!.add(file);
        }
      }
    }
  }
  return found;
}

/// Windows drops the dots and spaces a name ends in.
String _onDisk(String name) =>
    Platform.isWindows ? name.replaceAll(RegExp(r'[ .]+$'), '') : name;

int _sizeOf(FileSystemEntity entry) {
  try {
    if (entry is File) return entry.lengthSync();
    return (entry as Directory)
        .listSync(recursive: true, followLinks: false)
        .whereType<File>()
        .fold(0, (total, file) => total + file.lengthSync());
  } on FileSystemException {
    return 0;
  }
}

/// What [files] take together, a file two chapters share counted once.
int downloadBytes(Iterable<List<FoundFile>> files) => {
  for (final list in files)
    for (final file in list) file.path: file.bytes,
}.values.sum;

/// [findDownloadFiles] of [titles], off the thread that draws the app.
Future<Map<int, List<FoundFile>>> measureDownloads(
  List<DownloadedTitle> titles,
) async => _findInBackground(await searchesFor(titles));

Future<Map<int, List<FoundFile>>> _findInBackground(
  List<TitleSearch> searches,
) => Isolate.run(() => findDownloadFiles(searches));

Future<void> _deleteInBackground(List<TitleSearch> searches) => Isolate.run(() {
  for (final list in findDownloadFiles(searches).values) {
    for (final file in list) {
      try {
        if (FileSystemEntity.isDirectorySync(file.path)) {
          Directory(file.path).deleteSync(recursive: true);
        } else {
          File(file.path).deleteSync();
        }
      } on FileSystemException {
        // Gone already, or held open: the rest still goes.
      }
    }
  }
  for (final search in searches) {
    for (final folder in search.folders) {
      try {
        Directory(folder).deleteSync();
      } on FileSystemException {
        // Something is still in it.
      }
    }
  }
});

/// Names taken again since, by this chapter or a namesake, are not stale.
Map<int, DownloadNames> _stillGone(Map<int, DownloadNames> searched) {
  final title = switch (searched.keys.firstOrNull) {
    final id? => chapterRepository.findByIdSync(id)?.mangaId,
    null => null,
  };
  final ofTitle = title == null
      ? const <Chapter>[]
      : chapterRepository.getAllByMangaId(title);
  final taken = {
    for (final chapter in ofTitle)
      if (downloadRepository.getById(chapter.id!) != null)
        for (final names in [downloadNames(chapter, ofTitle: ofTitle)]) ...[
          ...names.files,
          ...names.folders,
        ],
  };
  List<String> free(List<String> names) => [
    for (final name in names)
      if (!taken.contains(name)) name,
  ];
  return {
    for (final MapEntry(key: id, value: names) in searched.entries)
      if (downloadRepository.getById(id) == null)
        id: (
          files: free(names.files),
          folders: free(names.folders),
          segments: names.segments,
        ),
  };
}

/// [undo] brings them back, [commit] deletes the files; kept in a file too, as
/// the app may end first.
class DownloadRemoval {
  DownloadRemoval._(this._removed, this._searches);

  static final _waiting = <DownloadRemoval>{};
  static File? _file;

  final List<(Download, Chapter)> _removed;
  final List<TitleSearch> _searches;
  bool _settled = false;

  /// Deletes what waited in [file] when the app last ended, and keeps there
  /// what waits from now on.
  static Future<void> resume(File file) async {
    _file = file;
    final DownloadRemoval left;
    try {
      left = DownloadRemoval._(const [], [
        for (final search in jsonDecode(file.readAsStringSync()) as List)
          (
            folders: (search['folders'] as List).cast(),
            chapters: {
              for (final MapEntry(key: id, value: [files, folders, segments])
                  in (search['chapters'] as Map<String, dynamic>).entries)
                int.parse(id): (
                  files: (files as List).cast(),
                  folders: (folders as List).cast(),
                  segments: segments as String,
                ),
            },
          ),
      ]);
    } on PathNotFoundException {
      return;
    } catch (error) {
      AppLogger.log('pending removals: $error', logLevel: LogLevel.warning);
      return;
    }
    _waiting.add(left);
    await left.commit();
  }

  static void _keep() {
    final file = _file;
    if (file == null) return;
    try {
      if (_waiting.isEmpty) return file.deleteSync();
      file.writeAsStringSync(
        jsonEncode([
          for (final removal in _waiting)
            for (final search in removal._searches)
              {
                'folders': search.folders,
                'chapters': {
                  for (final MapEntry(key: id, value: names)
                      in search.chapters.entries)
                    '$id': [names.files, names.folders, names.segments],
                },
              },
        ]),
      );
    } on FileSystemException catch (error) {
      AppLogger.log('pending removals: $error', logLevel: LogLevel.warning);
    }
  }

  static Future<DownloadRemoval> begin(List<Chapter> chapters) async {
    final removed = [
      for (final chapter in chapters)
        if (downloadRepository.getById(chapter.id!) case final record?)
          (record, chapter),
    ];
    final searches = await searchesFor(
      _byTitle([for (final (_, chapter) in removed) chapter]),
    );
    final wanted = {for (final search in searches) ...search.chapters.keys};
    removed.removeWhere((r) => !wanted.contains(r.$2.id));
    final removal = DownloadRemoval._(removed, searches);
    if (removed.isNotEmpty) {
      _waiting.add(removal);
      _keep();
    }
    await downloadRepository.deleteAll([for (final (r, _) in removed) r.id!]);
    return removal;
  }

  void _done() {
    if (_waiting.remove(this)) _keep();
  }

  int get count => _removed.length;

  Future<void> undo() async {
    if (_settled) return;
    _settled = true;
    await downloadRepository.restore(_removed);
    _done();
  }

  Future<void> commit() async {
    if (_settled) return;
    _settled = true;
    await _deleteInBackground([
      for (final search in _searches)
        (folders: search.folders, chapters: _stillGone(search.chapters)),
    ]);
    _done();
  }
}
