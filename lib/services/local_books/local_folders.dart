import 'dart:async';
import 'dart:io';

import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/local_books/local_directory_resolver.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_identity.dart'
    show folderOf;
import 'package:mangayomi/services/local_books/open_messages.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';

/// Whether the file system compares folder paths without regard to case.
bool get foldersIgnoreCase => Platform.isWindows || Platform.isMacOS;

/// Returns the `/local` directory inside the app's default storage.
Future<Directory?> getLocalLibrary() async {
  try {
    final dir = await StorageProvider().getDefaultDirectory();
    return dir == null ? null : Directory(p.join(dir.path, 'local'));
  } catch (e) {
    botToast(
      localizedMessage((l10n) => l10n.error_getting_local_library(e)),
      tone: ShioriToastTone.error,
      second: 4,
    );
    return null;
  }
}

Future<LocalFolder?> getDefaultLocalFolder() async {
  final dir = await getLocalLibrary();
  if (dir == null) return null;
  return LocalFolder(name: 'local', path: dir.path);
}

/// The configured folders, without the app's own.
List<LocalFolder> storedLocalFolders(Settings settings) =>
    normalizeLocalFolders(
      settings.namedLocalFolders ??
          settings.localFolders
              ?.map((e) => LocalFolder.fromPath(path: e))
              .toList() ??
          [],
    );

Future<List<LocalFolder>> getAllLocalFolders({
  bool includeDefault = true,
  Settings? settings,
}) async {
  settings ??= settingsRepository.current;
  final folders = storedLocalFolders(settings);
  if (!includeDefault) return folders;
  final defaultFolder = await getDefaultLocalFolder();
  return [?defaultFolder, ...folders];
}

/// Where new books go (Add new books to): the local folder marked for it,
/// else the app's own.
Future<LocalFolder?> getBooksFolder() async {
  final folders = await getAllLocalFolders();
  final name = settingsRepository.current.booksFolderName;
  return folders.where((folder) => folder.name == name).firstOrNull ??
      folders.firstOrNull;
}

String getLocalVirtualPath(LocalFolder folder, String entityPath) {
  final folderName = folder.name?.trim();
  final folderPath = folder.path;
  if (folderName == null ||
      folderName.isEmpty ||
      folderPath == null ||
      folderPath.isEmpty) {
    return normalizePath(entityPath);
  }
  final relative = _relativeWithin(entityPath, folderPath);
  if (relative == '.') return folderName;
  return p.posix.join(folderName, normalizePath(relative));
}

/// [path] relative to [folder].
///
/// On Apple systems /var and /tmp are links to /private/var and /private/tmp,
/// and a listing or a picker can hand either form. Compared as they came, a
/// file inside the folder climbed out of it to the root and back down, and
/// that path, stored, could not be opened (#1029).
String _relativeWithin(String path, String folder) {
  final relative = p.relative(path, from: folder);
  if (!p.split(relative).contains('..')) return relative;
  final retried = p.relative(
    _withoutPrivate(path),
    from: _withoutPrivate(folder),
  );
  return p.split(retried).contains('..') ? relative : retried;
}

String _withoutPrivate(String path) =>
    path.startsWith('/private/') ? path.substring('/private'.length) : path;

String localVirtualPathFromStoredPath(
  String? storedPath,
  List<LocalFolder> folders,
) {
  if (storedPath == null || storedPath.trim().isEmpty) return '';
  final normalized = normalizePath(storedPath);
  final firstSegment = normalized.split('/').firstOrNull;
  if (firstSegment != null &&
      folders.any((folder) => folder.name == firstSegment)) {
    return normalized;
  }

  for (final folder in folders) {
    final folderPath = folder.path;
    if (folderPath == null || folderPath.isEmpty) continue;
    final normalizedFolderPath = normalizePath(folderPath);
    if (normalized == normalizedFolderPath ||
        normalized.startsWith('$normalizedFolderPath/')) {
      return getLocalVirtualPath(folder, storedPath);
    }
  }

  return normalized;
}

/// Where the file or folder of [chapter], of a local title, is: downloaded
/// first when iCloud Drive (or another provider in Files) keeps it off the
/// device, with a message when that takes a while. Throws
/// [LocalFileUnavailable] when it can't be opened.
Future<String> bringLocalFile(Chapter chapter) async {
  final stored = chapter.archivePath ?? '';
  if (stored.isEmpty) {
    // It came by sync, and this device has not found its file.
    final link = chapter.manga.value?.link ?? '';
    throw LocalFileUnavailable(
      await localFolderProblem(link) ?? LocalFileProblem.missing,
      folderOf(link),
    );
  }
  final file = await openLocalFile(
    stored,
    onSlow: (_, _) =>
        botToast(localizedMessage((l10n) => l10n.downloading_file), second: 3),
  );
  if (file.problem case final problem?) {
    throw LocalFileUnavailable(problem, file.folder);
  }
  return file.path;
}

/// Where the book or file at [archivePath] is on this device, and the folder
/// and directory it was looked for in: null when no configured folder has
/// its name (a path outside the folders is as it was stored).
Future<({String path, LocalFolder? folder, ResolvedLocalDirectory? dir})>
_locate(String archivePath) async {
  final normalized = normalizePath(archivePath);
  final parts = normalized.split('/');
  if (parts.length < 2 || isOutsideFolders(normalized)) {
    return (path: archivePath, folder: null, dir: null);
  }
  final folders = await getAllLocalFolders();
  final folder = folders.firstWhere(
    (folder) => folder.name == parts.first,
    orElse: () => LocalFolder(),
  );
  final folderPath = folder.path;
  if (folderPath == null || folderPath.isEmpty) {
    return (path: archivePath, folder: null, dir: null);
  }
  final dir = await resolveLocalDirectoryPath(
    folderPath,
    logContext: 'resolveLocalArchivePath',
  );
  return (
    path: p.joinAll([dir.path, ...parts.skip(1)]),
    folder: folder,
    dir: dir,
  );
}

/// Whether the folder of [archivePath] is not set up here or can't be
/// reached, which hides whether its file is there.
Future<LocalFileProblem?> localFolderProblem(String archivePath) async {
  if (isOutsideFolders(normalizePath(archivePath))) return null;
  final at = await _locate(archivePath);
  return localFileProblem(
    folderSetUp: at.folder != null,
    folderReachable: at.dir?.probe.exists ?? false,
    fileThere: true,
  );
}

Future<String> resolveLocalArchivePath(String archivePath) async =>
    (await _locate(archivePath)).path;

/// A local book made ready to read: its [path] on this device, or the
/// [problem] that keeps it from opening, with the [folder]'s name the book
/// belongs to.
typedef LocalFileAccess = ({
  String path,
  String folder,
  LocalFileProblem? problem,
});

/// Finds the file or folder at [archivePath], downloading it when iCloud
/// Drive keeps it off the device. [onSlow] is told its path and size (when known) once the wait is
/// long enough to show.
Future<LocalFileAccess> openLocalFile(
  String archivePath, {
  void Function(String path, int? size)? onSlow,
}) async {
  final at = await _locate(archivePath);
  final path = at.path;
  final outside = isOutsideFolders(normalizePath(archivePath));
  final name = normalizePath(archivePath).split('/').first;
  final setUp = outside || at.folder != null;
  final reachable = outside || (at.dir?.probe.exists ?? false);
  if (!setUp || !reachable) {
    return (
      path: path,
      folder: name,
      problem: localFileProblem(
        folderSetUp: setUp,
        folderReachable: reachable,
        fileThere: false,
      ),
    );
  }
  Future<bool> isThere() async =>
      await FileSystemEntity.type(path) != FileSystemEntityType.notFound;
  var there = await isThere();
  final offloaded =
      LocalDirectoryAccess.notDownloaded.contains(path) ||
      (!there &&
          await File(p.join(p.dirname(path), '.${p.basename(path)}.icloud'))
              .exists());
  DownloadResult? download;
  if (Platform.isIOS) {
    final slow = Timer(const Duration(milliseconds: 600), () async {
      onSlow?.call(path, await LocalDirectoryAccess.fileSize(path));
    });
    try {
      download = await LocalDirectoryAccess.download(path);
    } finally {
      slow.cancel();
    }
    there = await isThere();
  }
  return (
    path: path,
    folder: name,
    problem: localFileProblem(
      folderSetUp: true,
      folderReachable: true,
      fileThere: there,
      offloaded: offloaded,
      download: download,
    ),
  );
}

List<LocalFolder> normalizeLocalFolders(List<LocalFolder> folders) {
  final usedNames = <String>{'local'};
  return folders
      .where((folder) => (folder.path?.trim().isNotEmpty ?? false))
      .map((folder) {
        final name = _uniqueLocalFolderName(
          folder.name?.trim().isNotEmpty ?? false
              ? folder.name!.trim()
              : LocalFolder.fromPath(path: folder.path!).name ?? 'Local',
          usedNames,
        );
        usedNames.add(name);
        return LocalFolder(name: name, path: folder.path!.trim());
      })
      .toList();
}

String _uniqueLocalFolderName(String value, Set<String> usedNames) {
  final normalized = value.replaceAll('/', '_').replaceAll('\\', '_').trim();
  final base = normalized.isEmpty ? 'Local' : normalized;
  var name = base == 'local' ? 'Local' : base;
  var index = 2;
  while (usedNames.contains(name)) {
    name = '$base $index';
    index++;
  }
  return name;
}

List<LocalFolder> replaceLocalFolder(
  List<LocalFolder> folders,
  String originalPath,
  LocalFolder replacement,
) {
  var replaced = false;
  final updated = folders.map((folder) {
    if (!replaced &&
        folder.name == replacement.name &&
        folder.path?.trim() == originalPath) {
      replaced = true;
      return replacement;
    }
    return folder;
  }).toList();
  return replaced ? updated : [replacement, ...updated];
}
