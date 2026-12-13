/// How local folders are named, told apart and hidden. Pure Dart, so the
/// settings screens, the scanner and the tests share it.
library;

import 'package:mangayomi/models/settings.dart' show LocalFolder;
import 'package:mangayomi/services/local_books/local_identity.dart'
    show folderOf;

const iCloudDriveName = 'iCloud Drive';

/// The name a folder gets when it is added: its own name, and "iCloud Drive"
/// for the root of iCloud Drive.
String defaultFolderName(String path) {
  final name = LocalFolder.fromPath(path: path).name ?? 'Local';
  return name == 'com~apple~CloudDocs' || name == 'Mobile Documents'
      ? iCloudDriveName
      : name;
}

/// [path] in a form two spellings of one folder share: one separator, no
/// trailing one, no /private (a link on Apple systems), and lower case where
/// the file system ignores case.
String comparablePath(String path, {required bool ignoreCase}) {
  var s = path.trim().replaceAll('\\', '/').replaceAll(RegExp('/+'), '/');
  if (s.startsWith('/private/')) s = s.substring('/private'.length);
  while (s.length > 1 && s.endsWith('/')) {
    s = s.substring(0, s.length - 1);
  }
  return ignoreCase ? s.toLowerCase() : s;
}

enum PathRelation { same, inside, around }

/// The first of [folders] that [path] equals, lies inside or contains, and
/// how: the same files would be read under two names.
({LocalFolder folder, PathRelation relation})? overlappingFolder(
  String path,
  Iterable<LocalFolder> folders, {
  required bool ignoreCase,
}) {
  final picked = comparablePath(path, ignoreCase: ignoreCase);
  bool within(String inner, String outer) =>
      inner.startsWith(outer.endsWith('/') ? outer : '$outer/');
  for (final folder in folders) {
    final other = comparablePath(folder.path ?? '', ignoreCase: ignoreCase);
    if (other.isEmpty) continue;
    if (picked == other) {
      return (folder: folder, relation: PathRelation.same);
    }
    if (within(picked, other)) {
      return (folder: folder, relation: PathRelation.inside);
    }
    if (within(other, picked)) {
      return (folder: folder, relation: PathRelation.around);
    }
  }
  return null;
}

enum FolderPick { add, reconnect, overlap }

/// What picking [path] does: adds a folder, restores access to the one at
/// that path when its last scan could not open it ([unreachable], by name),
/// or is refused for overlapping [folders] (the app's own folder included).
({FolderPick kind, LocalFolder? folder}) planFolderPick(
  String path,
  Iterable<LocalFolder> folders, {
  Set<String> unreachable = const {},
  required bool ignoreCase,
}) {
  final found = overlappingFolder(path, folders, ignoreCase: ignoreCase);
  if (found == null) return (kind: FolderPick.add, folder: null);
  if (found.relation == PathRelation.same &&
      unreachable.contains(found.folder.name)) {
    return (kind: FolderPick.reconnect, folder: found.folder);
  }
  return (kind: FolderPick.overlap, folder: found.folder);
}

enum NameProblem { empty, invalid, used }

/// What is wrong with [name] for a folder, given the [others]' names.
NameProblem? checkFolderName(String name, Iterable<String> others) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return NameProblem.empty;
  if (trimmed.contains('/') || trimmed.contains('\\')) {
    return NameProblem.invalid;
  }
  final lower = trimmed.toLowerCase();
  return others.any((o) => o.trim().toLowerCase() == lower)
      ? NameProblem.used
      : null;
}

/// The names of removed folders after [removing] goes and the [configured]
/// folders come back.
List<String> removedFolderNames(
  Iterable<String> removed, {
  String? removing,
  required Iterable<String> configured,
}) {
  final back = configured.toSet();
  return [
    for (final name in {...removed, ?removing})
      if (!back.contains(name)) name,
  ];
}

/// Whether the title at [link] sits in a folder that was removed.
bool inRemovedFolder(String? link, Set<String> removed) =>
    removed.isNotEmpty && link != null && removed.contains(folderOf(link));

/// A short place for a folder row: "iCloud Drive/Books", or the path with
/// the home folder as "~".
String shortLocation(String path, {String? home}) {
  final slashed = path.replaceAll('\\', '/');
  const cloud = '/Mobile Documents/com~apple~CloudDocs';
  final at = slashed.indexOf(cloud);
  if (at >= 0) {
    final rest = slashed.substring(at + cloud.length);
    return rest.isEmpty ? iCloudDriveName : '$iCloudDriveName$rest';
  }
  if (home != null && home.isNotEmpty) {
    final h = home.replaceAll('\\', '/').replaceFirst(RegExp(r'/+$'), '');
    if (slashed == h) return '~';
    if (slashed.startsWith('$h/')) return '~${slashed.substring(h.length)}';
  }
  return slashed;
}

/// Where an Android volume's folder lives under another mount of the same
/// storage: its path below /storage/<volume>/ or /mnt/media_rw/<volume>/.
/// Never just its last name, which another folder can share.
List<String> storageRelativeSuffixes(String dirPath) {
  final parts = dirPath
      .replaceAll('\\', '/')
      .split('/')
      .where((part) => part.isNotEmpty)
      .toList();
  return [
    if (parts.length > 2 && parts[0] == 'storage') parts.skip(2).join('/'),
    if (parts.length > 3 && parts[0] == 'mnt' && parts[1] == 'media_rw')
      parts.skip(3).join('/'),
  ];
}
