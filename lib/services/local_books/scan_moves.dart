import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart';
import 'package:mangayomi/services/local_books/scan_run.dart';
import 'package:mangayomi/services/local_books/scan_titles.dart';
import 'package:path/path.dart' as p;

Set<String> _configured(List<LocalFolder> folders) => {
  for (final f in folders) f.name?.trim() ?? '',
};

/// The chapters of [manga] with their files under [from] pointed at [to].
Iterable<Chapter> _rebasedRows(
  SavedTitles saved,
  List<LocalFolder> folders,
  Manga manga,
  String from,
  String to,
) sync* {
  for (final c in saved.chaptersOf(manga)) {
    final old = localVirtualPathFromStoredPath(c.archivePath, folders);
    if (old.isEmpty) continue;
    final moved = rebaseFolder(old, from, to);
    BookVoice.instance.moved(manga.id!, c.archivePath!, moved);
    yield c..archivePath = moved;
  }
}

/// A gone or missing title whose files turned up at [path] moves there with its
/// progress; its rows go into [carried].
Manga? reattachTitle(
  ScanRun run,
  SavedTitles saved,
  List<LocalFolder> folders, {
  required String path,
  required ItemType type,
  required List<Chapter> carried,
}) {
  final mangas = saved.mangas;
  final there = {
    ...run.seen,
    ...run.unsure,
    for (final paths in run.ahead.values) ...paths,
  };
  final from = reattachSource(
    link: path,
    type: type,
    titles: [
      for (final e in mangas.entries) (link: e.key, type: e.value.itemType),
    ],
    configuredFolders: _configured(folders),
    missing: {
      ...run.lastMissing.difference(there),
      ...missingTitles(
        titles: mangas.keys,
        reachable: run.reachable,
        seen: there,
      ),
    },
  );
  if (from == null) return null;
  final manga = mangas.remove(from)!..link = path;
  carried.addAll(
    _rebasedRows(saved, folders, manga, folderOf(from), folderOf(path)),
  );
  return mangas[path] = manga;
}

/// A new title matching one vanished title, the only one to, is that title
/// renamed in Files; a copy made alongside leaves both new.
void followRenamed(
  ScanRun run,
  SavedTitles saved,
  List<LocalFolder> folders,
  List<TitlePlan> plans,
) {
  final fresh = [
    for (final plan in plans)
      if (!isStoredId(plan.manga.id)) plan,
  ];
  if (fresh.isEmpty) return;
  final mangas = saved.mangas;
  final configured = _configured(folders);
  final missing = missingTitles(
    titles: mangas.keys,
    reachable: run.reachable,
    seen: {
      ...run.seen,
      for (final plan in plans) plan.path,
      for (final paths in run.ahead.values) ...paths,
    },
    unsure: run.unsure,
  );
  final gone = [
    for (final MapEntry(key: link, value: manga) in mangas.entries)
      if (missing.contains(link) || !configured.contains(folderOf(link)))
        (
          link: link,
          type: manga.itemType,
          stamps: {
            for (final c in saved.chaptersOf(manga))
              if (c.fileStamp case final stamp? when stamp.isNotEmpty) stamp,
          },
        ),
  ];
  final sources = {
    for (final plan in fresh)
      plan: ?renamedSource(
        type: plan.manga.itemType,
        stamps: {for (final f in plan.found) f.stamp}..remove(''),
        gone: gone,
      ),
  };
  for (final MapEntry(key: plan, value: from) in sources.entries) {
    if (sources.values.where((f) => f == from).length > 1) continue;
    final made = plan.manga;
    final manga = mangas.remove(from)!..link = plan.path;
    if (manga.name == p.basename(from) ||
        manga.name == p.basenameWithoutExtension(from)) {
      manga.name = made.name;
    }
    if (manga.customCoverImage == null) {
      manga
        ..customCoverImage = made.customCoverImage
        ..coverStamp = made.coverStamp;
    }
    plan.moved.addAll(_rebasedRows(saved, folders, manga, from, plan.path));
    mangas[plan.path] = plan.manga = manga;
    plan.changed = true;
  }
}
