import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:material_ui/material_ui.dart';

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
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';

import 'package:mangayomi/utils/share.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';
part 'backup.g.dart';

/// The backup files a scheduled backup leaves, by name: its own, so pruning
/// them never touches a backup made by hand.
const autoBackupPrefix = 'mangayomi_auto_';

/// Of [fileNames], the scheduled backups past the newest [keep]: the ones to
/// delete. Their names carry the time they were made, so they sort by it.
List<String> autoBackupsToPrune(Iterable<String> fileNames, {int keep = 5}) {
  final auto = [
    for (final name in fileNames)
      if (name.startsWith(autoBackupPrefix) && name.endsWith('.backup')) name,
  ]..sort();
  return auto.length <= keep ? const [] : auto.sublist(0, auto.length - keep);
}

/// [scheduled] for the automatic backup: named as one, and the older ones
/// beyond the newest five deleted once it is written.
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
    // a scheduled backup has no context, and its failure went unseen
    toastError(
      e,
      stack: stack,
      source: 'backup',
      seconds: 7,
      message: localizedMessage(
        (l10n) => l10n.backup_failed(errorToastMessage(e, maxLength: 120)),
      ),
    );
  }
}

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
  if (list.contains(0)) {
    final titles = everyTitle
        ? mangaRepository.getAll()
        : mangaRepository.getFavorites();
    final res = titles.map((e) => e.toJson()).toList();
    datas.addAll({"manga": res});
  }
  if (list.contains(1)) {
    final res = categoryRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"categories": res});
  }
  if (list.contains(2)) {
    final res = chapterRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"chapters": res});
    final res_ = downloadRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"downloads": res_});
  }
  if (list.contains(3)) {
    final res = trackRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"tracks": res});
  }
  if (list.contains(4)) {
    final res = historyRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"history": res});
  }
  if (list.contains(5)) {
    final res = updateRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"updates": res});
  }
  if (list.contains(6)) {
    final res = settingsRepository.getAll().map((e) => e.toJson()).toList();
    datas.addAll({"settings": res});
  }
  if (list.contains(7)) {
    final res = sourcePreferenceRepository
        .getAll()
        .map((e) => e.toJson())
        .toList();
    datas.addAll({"extensions_preferences": res});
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
  // Encoding and deflating a large library take seconds: away from the
  // isolate that draws the app.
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

/// [datas] as JSON in the zip `<name>.backup` in [directory]; with no
/// [zipEncoder], a new one, as on another isolate.
Future<void> _writeBackupZip(
  Map<String, dynamic> datas,
  String directory,
  String name,
  int compressionLevel,
  String? encryptionPassword,
  ZipFileEncoder? zipEncoder,
) async {
  final file = File(p.join(directory, "$name.backup.db"));
  final zipPath = p.join(directory, "$name.backup");
  final zipFile = File(zipPath);
  final encoder = zipEncoder ?? ZipFileEncoder(password: encryptionPassword);
  var encoderOpened = false;
  var completed = false;

  try {
    await file.writeAsString(jsonEncode(datas));
    encoder.create(zipPath, level: compressionLevel);
    encoderOpened = true;
    await encoder.addFile(file);
    try {
      await encoder.close();
    } finally {
      encoderOpened = false;
    }
    completed = true;
  } finally {
    // ponytail: cleanup failures go unlogged here, as this runs on its
    // own isolate, with no logger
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
      if (await file.exists()) await file.delete();
    } catch (_) {}
  }
}
