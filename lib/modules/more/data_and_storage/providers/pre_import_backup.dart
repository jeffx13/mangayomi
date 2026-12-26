import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/sign_ins_change.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path/path.dart' as p;
import 'package:mangayomi/utils/error_toast.dart';
part 'pre_import_backup.g.dart';

/// A copy of everything but the keys and sign-ins: [SignInsChange] keeps what a
/// restore does to those.
Future<String> createLibrarySafetyBackup() async {
  final dir = await _snapshotDirectory();
  return writeMangayomiBackupZip(
    directory: dir.path,
    // Titles outside the library too, with the history and downloads a
    // Replace restore removes.
    safetyCopy: true,
  );
}

/// Makes a safety copy and lists it as the one to roll back to from the change
/// [description] tells.
Future<String> takeLibrarySafetyCopy(String description) async {
  final path = await createLibrarySafetyBackup();
  await writeLastLibrarySnapshot(
    LibrarySafetySnapshot(
      backupPath: path,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      description: description,
    ),
  );
  return path;
}

class LibrarySafetySnapshot {
  LibrarySafetySnapshot({
    required this.backupPath,
    required this.createdAt,
    required this.description,
  });

  final String backupPath;
  final int createdAt;
  final String description;

  Map<String, dynamic> toJson() => {
    'backupPath': backupPath,
    'createdAt': createdAt,
    'description': description,
  };

  /// [directory] is where the snapshots are now: iOS can move the app's folder
  /// with an update, which leaves the stored path behind.
  factory LibrarySafetySnapshot.fromJson(
    Map<String, dynamic> json,
    String directory,
  ) => LibrarySafetySnapshot(
    backupPath: p.join(directory, p.basename(json['backupPath'] as String)),
    createdAt: json['createdAt'] as int,
    description: json['description'] as String,
  );
}

const maxLibrarySnapshots = 3;

Future<void> writeLastLibrarySnapshot(LibrarySafetySnapshot snapshot) async {
  final updated = [snapshot, ...await _allSnapshots()];
  for (final old in updated.skip(maxLibrarySnapshots)) {
    await deleteSafetyCopy(old.backupPath);
  }
  await _writeSnapshots(updated.take(maxLibrarySnapshots).toList());
}

/// Deletes the copy at [path], and what is kept with it.
Future<void> deleteSafetyCopy(String path) async {
  final file = File(path);
  if (await file.exists()) await file.delete();
  await SignInsChange.forget(path);
}

/// Deletes the snapshot at [backupPath] and its entry; the others stay.
Future<void> removeLibrarySnapshot(String backupPath) async {
  final current = await _allSnapshots();
  await deleteSafetyCopy(backupPath);
  await _writeSnapshots(
    current.where((s) => s.backupPath != backupPath).toList(),
  );
}

Future<List<LibrarySafetySnapshot>> _readSnapshots(File file) async {
  if (!await file.exists()) return const [];
  try {
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) return const [];
    return [
      for (final json in decoded.cast<Map<String, dynamic>>())
        LibrarySafetySnapshot.fromJson(json, file.parent.path),
    ];
  } catch (error, stackTrace) {
    recordError(error, stack: stackTrace, source: 'pre_import_backup');
    return const [];
  }
}

@riverpod
Future<List<LibrarySafetySnapshot>> lastLibrarySnapshot(Ref ref) async {
  final valid = <LibrarySafetySnapshot>[];
  for (final snapshot in await _allSnapshots()) {
    if (await File(snapshot.backupPath).exists()) valid.add(snapshot);
  }
  return valid;
}

const _folder = 'pre_import_backup';
const _list = 'last_library_snapshot.json';

/// In the app's own folder, where the Files app and other apps don't look: a
/// copy holds accounts.
Future<Directory> _snapshotDirectory() async {
  final support = await getApplicationSupportDirectory();
  return Directory(p.join(support.path, _folder)).create(recursive: true);
}

Future<File> _snapshotList() async =>
    File(p.join((await _snapshotDirectory()).path, _list));

/// The newest first.
Future<List<LibrarySafetySnapshot>> _allSnapshots() async =>
    _readSnapshots(await _snapshotList());

Future<void> _writeSnapshots(List<LibrarySafetySnapshot> kept) async {
  final list = await _snapshotList();
  await list.writeAsString(jsonEncode([for (final s in kept) s.toJson()]));
}
