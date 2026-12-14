/// What the Local page lists and in which order. Pure Dart, so the page and
/// the tests share it.
library;

import 'package:collection/collection.dart' show compareNatural;
import 'package:mangayomi/services/local_books/local_identity.dart'
    show folderOf;
import 'package:mangayomi/services/local_books/scan_report.dart';

/// A saved local title, as the page sorts and filters it.
typedef LocalRow = ({int id, String name, String link, int lastUpdate});

/// Whether the title [link] belongs on the page: in a folder set up here
/// and not one the last scans found missing or let go of.
bool listedOnLocalPage({
  required int id,
  required String link,
  required Set<String> folders,
  required Set<int> leaving,
}) => folders.contains(folderOf(link)) && !leaving.contains(id);

/// Case-insensitive order in which "Vol 2" comes before "Vol 10".
int compareLocalNames(String a, String b) =>
    compareNatural(a.toLowerCase(), b.toLowerCase());

bool _matches(String name, String query) {
  final q = query.trim().toLowerCase();
  return q.isEmpty || name.toLowerCase().contains(q);
}

/// The ids of [rows] to show, in order: those in [folder] (all when null)
/// whose name has [query], A-Z or, with [latest], newest file first.
List<int> arrangeLocalTitles(
  Iterable<LocalRow> rows, {
  String? folder,
  String query = '',
  bool latest = false,
}) {
  final shown = [
    for (final r in rows)
      if ((folder == null || folderOf(r.link) == folder) &&
          _matches(r.name, query))
        r,
  ];
  shown.sort((a, b) {
    if (latest && a.lastUpdate != b.lastUpdate) {
      return b.lastUpdate.compareTo(a.lastUpdate);
    }
    return compareLocalNames(a.name, b.name);
  });
  return [for (final r in shown) r.id];
}

/// The unreadable books to show as greyed cards: those whose title has no
/// saved row ([titleLinks] are the saved ones), once per title, inside
/// [folder] and matching [query].
List<UnreadableFile> unreadableToShow(
  Iterable<UnreadableFile> files, {
  required Set<String> titleLinks,
  required Set<String> folders,
  String? folder,
  String query = '',
}) {
  final seen = <String>{};
  return [
    for (final f in files)
      if (!titleLinks.contains(f.title) &&
          folders.contains(folderOf(f.title)) &&
          (folder == null || folderOf(f.title) == folder) &&
          _matches(unreadableName(f), query) &&
          seen.add(f.title))
        f,
  ];
}

/// The name a greyed card carries: its title's folder name, or a loose
/// book's file name without its extension.
String unreadableName(UnreadableFile file) {
  final name = file.title.split('/').last;
  final dot = name.lastIndexOf('.');
  return file.title == file.path && dot > 0 ? name.substring(0, dot) : name;
}

/// The folders to offer as chips: those of [order] that hold one of
/// [links], in that order.
List<String> foldersWithTitles(Iterable<String> links, List<String> order) {
  final held = {for (final l in links) folderOf(l)};
  return [
    for (final name in order)
      if (held.contains(name)) name,
  ];
}

enum LocalEmpty { noMatch, cantReach, noFolder, noTitles }

/// Why the page has nothing to list, so it can say what to do. [searching]
/// is a search or a chip that cuts the list down; [customFolders] counts the
/// folders added beyond the app's own.
LocalEmpty localEmpty({
  required bool searching,
  required int customFolders,
  required Iterable<FolderReport> reports,
}) {
  if (searching) return LocalEmpty.noMatch;
  if (reports.any((r) => r.reach != FolderReach.reachable)) {
    return LocalEmpty.cantReach;
  }
  return customFolders == 0 ? LocalEmpty.noFolder : LocalEmpty.noTitles;
}

/// The names of the folders the last scan could not reach.
List<String> unreachableFolders(Iterable<FolderReport> reports) => [
  for (final r in reports)
    if (r.reach != FolderReach.reachable) r.name,
];
