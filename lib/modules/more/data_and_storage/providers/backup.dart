import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_compression.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/custom_button_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';

import 'package:mangayomi/utils/share.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';
part 'backup.g.dart';

/// The file name prefix for scheduled backups, so pruning them never
/// touches a backup made by hand.
const autoBackupPrefix = 'mangayomi_auto_';

/// The scheduled backups in [fileNames] to delete: all but the newest
/// [keep] and the newest of each of the [days] days before the latest one.
/// Their names include their time, so they sort by it. Leftovers of an
/// interrupted backup (`.backup.tmp`, and the unzipped `.backup.db` an
/// earlier version wrote) are listed too.
List<String> autoBackupsToPrune(
  Iterable<String> fileNames, {
  int keep = 5,
  int days = 7,
}) {
  final auto = [
    for (final name in fileNames)
      if (name.startsWith(autoBackupPrefix) && name.endsWith('.backup')) name,
  ]..sort();
  String day(String name) =>
      name.substring(autoBackupPrefix.length, autoBackupPrefix.length + 10);
  final kept = {...auto.skip(auto.length > keep ? auto.length - keep : 0)};
  if (auto.isNotEmpty) {
    final latest = DateTime.tryParse(day(auto.last));
    final newestOfDay = <String, String>{};
    for (final name in auto) {
      final date = DateTime.tryParse(day(name));
      if (latest == null ||
          date == null ||
          latest.difference(date).inDays < days) {
        newestOfDay[day(name)] = name;
      }
    }
    kept.addAll(newestOfDay.values);
  }
  return [
    for (final name in auto)
      if (!kept.contains(name)) name,
    for (final name in fileNames)
      if (name.startsWith('mangayomi_') &&
          (name.endsWith('.backup.db') || name.endsWith('.backup.tmp')))
        name,
  ];
}

/// [scheduled] for the automatic backup: named as one, older ones are pruned
/// once it's written (see [autoBackupsToPrune]), and a failure is thrown, for
/// the schedule to tell.
@riverpod
Future<void> doBackUp(
  Ref ref, {
  required List<int> list,
  required String path,
  required BuildContext? context,
  bool scheduled = false,
}) async {
  final compression = ref.read(backupCompressionLevelProvider);
  final compressionLevel = compression.clamp(0, 9).toInt();
  // Nothing listens to this provider, so its ref is gone once it has waited.
  final container = ref.container;
  try {
    final zipPath = await writeMangayomiBackupZip(
      list: list,
      directory: path,
      compressionLevel: compressionLevel,
      scheduled: scheduled,
    );
    if (scheduled) {
      final names = [
        await for (final entity in Directory(path).list())
          if (entity is File) p.basename(entity.path),
      ];
      for (final name in autoBackupsToPrune(names)) {
        try {
          await File(p.join(path, name)).delete();
        } catch (_) {}
      }
    }
    container.invalidate(lastBackupProvider);
    if (context != null && context.mounted) {
      // The share button outlives the dialog this context belongs to, so
      // everything it needs is read before the dialog closes.
      final l10n = context.l10n;
      final box = context.findRenderObject() as RenderBox?;
      final origin = box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size;
      Navigator.pop(context);
      botToast(
        l10n.backup_created,
        tone: ShioriToastTone.success,
        second: 5,
        actions: [
          // The button used to be hidden on Linux, where share_plus throws on
          // a file. shareOrCopy answers there with the backup's path on the
          // clipboard, which is the thing a Linux user wanted from it anyway.
          ShioriToastAction(l10n.share, () {
            shareOrCopy(
              ShareParams(
                files: [XFile(zipPath)],
                subject: p.basename(zipPath),
                title: l10n.share_backup_file,
                sharePositionOrigin: origin,
              ),
            );
          }),
        ],
      );
    }
  } catch (e, stack) {
    if (scheduled) rethrow;
    toastBackupFailure(e, stack);
  }
}

void toastBackupFailure(Object e, StackTrace stack) => toastError(
  e,
  stack: stack,
  source: 'backup',
  seconds: 7,
  message: localizedMessage(
    (l10n) => l10n.backup_failed(errorToastMessage(e, maxLength: 120)),
  ),
);

/// What a backup holds unless the reader picks otherwise, and all a
/// scheduled one holds: every part but the sensitive settings (8).
const defaultBackupParts = [0, 1, 2, 3, 4, 5, 6, 7, 9, 10, 11];

Future<String> writeMangayomiBackupZip({
  required List<int> list,
  required String directory,
  int compressionLevel = 6,
  bool scheduled = false,
  bool encrypt = true,
  bool everyTitle = false,
  @visibleForTesting
  ZipFileEncoder Function({String? password})? zipEncoderFactory,
}) async {
  Map<String, dynamic> datas = {};
  datas.addAll({"version": "2"});
  // What a title's rows are worth without the title: a restore drops them.
  Set<int>? exportedMangaIds;
  if (list.contains(0)) {
    // A title outside the library is worth keeping for what the backup
    // carries of it: its history, tracks and read marks.
    final titles = everyTitle
        ? mangaRepository.getAll()
        : mangaRepository.getFavoritesAnd({
            if (list.contains(2))
              ...chapterRepository.mangaIdsWithReadChapters(),
            if (list.contains(3))
              for (final t in trackRepository.getAll()) ?t.mangaId,
            if (list.contains(4))
              for (final h in historyRepository.getAll()) ?h.mangaId,
          });
    if (!everyTitle) exportedMangaIds = {for (final m in titles) ?m.id};
    final res = titles.map((e) {
      final json = e.toJson();
      // The next scan makes this cover again. Here each of its bytes is a
      // number, so a shelf of books made a backup too big for a phone.
      if (e.coverStamp != null) {
        json
          ..remove('customCoverImage')
          ..remove('coverStamp');
      }
      return json;
    }).toList();
    datas.addAll({"manga": res});
  }
  bool exported(int? mangaId) =>
      exportedMangaIds == null || exportedMangaIds.contains(mangaId);
  if (list.contains(1)) {
    final res = categoryRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"categories": res});
  }
  if (list.contains(2)) {
    final chapters = chapterRepository
        .getAll()
        .where((c) => exported(c.mangaId))
        .toList();
    datas.addAll({"chapters": chapters.map((e) => e.toJson()).toList()});
    final chapterIds = {for (final c in chapters) c.id};
    final res_ = downloadRepository
        .getAll()
        .where((d) => exportedMangaIds == null || chapterIds.contains(d.id))
        .map((e) => e.toJson())
        .toList();
    datas.addAll({"downloads": res_});
  }
  if (list.contains(3)) {
    final res = trackRepository
        .getAll()
        .where((t) => exported(t.mangaId))
        .map((e) => e.toJson())
        .toList();
    datas.addAll({"tracks": res});
  }
  if (list.contains(4)) {
    final res = historyRepository
        .getAll()
        .where((h) => exported(h.mangaId))
        .map((e) => e.toJson())
        .toList();
    datas.addAll({"history": res});
  }
  if (list.contains(5)) {
    final res = updateRepository
        .getAll()
        .where((u) => exported(u.mangaId))
        .map((e) => e.toJson())
        .toList();
    datas.addAll({"updates": res});
  }
  if (list.contains(6)) {
    // Session cookies are logins: they travel only with the sensitive settings.
    final res = settingsRepository.getAll().map((e) {
      final json = e.toJson();
      if (!list.contains(8)) json['cookiesList'] = [];
      return json;
    }).toList();
    datas.addAll({"settings": res});
  }
  if (list.contains(7)) {
    final res = sourcePreferenceRepository
        .getAll()
        .map((e) => e.toJson())
        .toList();
    datas.addAll({"extensions_preferences": res});
    final now = DateTime.now().millisecondsSinceEpoch;
    datas.addAll({
      "extensions_string_preferences": [
        for (final v in sourcePreferenceRepository.getAllStringValues())
          if (v.expiresAt == null || v.expiresAt! > now) v.toJson(),
      ],
    });
  }
  if (list.contains(8)) {
    final res_ = trackRepository
        .getAllPreferences()
        .map((e) => e.toJson())
        .toList();
    datas.addAll({"trackPreferences": res_});
  }
  if (list.contains(9)) {
    final res = sourceRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"extensions": res});
  }
  if (list.contains(10)) {
    final res = customButtonRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"customButtons": res});
  }
  if (list.contains(11)) {
    final res = vocabularyRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"words": res});
  }
  String? encryptionPassword;
  if (encrypt &&
      (settingsRepository.currentOrNull?.backupEncryptionEnabled ?? false)) {
    encryptionPassword = await BackupPasswordStorage.get();
    if (encryptionPassword == null) {
      throw Exception(
        'Backup encryption is enabled but no password is set. '
        'Re-enter it in Data and Storage settings.',
      );
    }
    datas.addAll({"backupEncryptionPassword": encryptionPassword});
  }
  final regExp = RegExp(r'[^a-zA-Z0-9 .()\-\s]');
  final name =
      '${scheduled ? autoBackupPrefix : 'mangayomi_'}${DateTime.now().toString().replaceAll(regExp, '_').replaceAll(' ', '_')}';
  final zipPath = p.join(directory, "$name.backup");
  if (zipEncoderFactory != null) {
    await _writeBackupZip(
      datas,
      directory,
      name,
      compressionLevel,
      encryptionPassword,
      zipEncoderFactory(password: encryptionPassword),
    );
    return zipPath;
  }
  // Encoding and compressing a large library takes seconds, so run it off
  // the UI isolate.
  await Isolate.run(
    () => _writeBackupZip(
      datas,
      directory,
      name,
      compressionLevel,
      encryptionPassword,
      null,
    ),
  );
  return zipPath;
}

/// Writes [datas] as JSON into the zip `<name>.backup` in [directory], under
/// a `.tmp` name until it is complete so an interrupted write never leaves a
/// file that looks like a backup; without [zipEncoder] it creates one, as on
/// another isolate. The JSON can carry the encryption password, so it passes
/// through a private temporary folder, never [directory].
Future<void> _writeBackupZip(
  Map<String, dynamic> datas,
  String directory,
  String name,
  int compressionLevel,
  String? encryptionPassword,
  ZipFileEncoder? zipEncoder,
) async {
  final tempDirectory = await Directory.systemTemp.createTemp('mangayomi_');
  final file = File(p.join(tempDirectory.path, "$name.backup.db"));
  final zipPath = p.join(directory, "$name.backup");
  final partPath = '$zipPath.tmp';
  final zipFile = File(partPath);
  final encoder = zipEncoder ?? ZipFileEncoder(password: encryptionPassword);
  var encoderOpened = false;
  var completed = false;

  try {
    await file.writeAsString(jsonEncode(datas));
    encoder.create(partPath, level: compressionLevel);
    encoderOpened = true;
    await encoder.addFile(file);
    try {
      await encoder.close();
    } finally {
      encoderOpened = false;
    }
    await zipFile.rename(zipPath);
    completed = true;
  } finally {
    // Cleanup failures aren't logged here, as this runs on its own isolate
    // without a logger.
    if (encoderOpened) {
      try {
        await encoder.close();
      } catch (_) {}
    }
    if (!completed) {
      try {
        if (await zipFile.exists()) await zipFile.delete();
      } catch (_) {}
    }
    try {
      await tempDirectory.delete(recursive: true);
    } catch (_) {}
  }
}
