import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/opened_videos.dart';
import 'package:mangayomi/eval/lnreader/preferences.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_compression.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_lock.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_secrets.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/source_accounts.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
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
import 'package:mangayomi/repositories/reading_day_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/services/automatic_backups.dart';
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/localized_message.dart';

import 'package:mangayomi/utils/share.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';

/// All but the newest [keep] and the newest of each of the [days] days before
/// the latest; leftovers (`.backup.tmp`, old `.backup.db`) are listed too.
List<String> autoBackupsToPrune(
  Iterable<String> fileNames, {
  int keep = 5,
  int days = 7,
}) {
  final auto = [
    for (final name in fileNames)
      if (autoBackupStamp(name) != null && name.endsWith('.backup')) name,
  ]..sort((a, b) => autoBackupStamp(a)!.compareTo(autoBackupStamp(b)!));
  String day(String name) => autoBackupStamp(name)!.substring(0, 10);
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
      if ((name.startsWith('tabiyomi_') || name.startsWith('mangayomi_')) &&
          (name.endsWith('.backup.db') || name.endsWith('.backup.tmp')))
        name,
  ];
}

/// A [scheduled] one prunes older ones and throws. [password] is not a
/// provider's argument: those are kept and quoted by errors.
Future<void> createBackup(
  ProviderContainer container, {
  required String path,
  required BuildContext? context,
  bool scheduled = false,
  bool signIns = false,
  String? password,
  // Whether [context] is a page that has nothing left to do then.
  bool closes = true,
}) async {
  final compression = container.read(backupCompressionLevelProvider);
  final compressionLevel = compression.clamp(0, 9).toInt();
  try {
    // Keys and sign-ins take a second or two to lock.
    final hideBusy = scheduled || context == null
        ? null
        : showBusyDialog(context, context.l10n.backup_creating);
    final String zipPath;
    try {
      zipPath = await writeMangayomiBackupZip(
        directory: path,
        compressionLevel: compressionLevel,
        scheduled: scheduled,
        signIns: signIns,
        password: password,
      );
    } finally {
      hideBusy?.call();
    }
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
      if (closes) Navigator.pop(context);
      botToast(
        l10n.backup_created,
        tone: ShioriToastTone.success,
        second: 5,
        actions: [
          // On Linux share_plus throws on a file; shareOrCopy copies its path
          // instead.
          ShioriToastAction(l10n.share, () {
            shareBackupFile(zipPath, title: l10n.share_backup_file, at: origin);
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

/// Keys, sign-ins and sources' accounts go only into an encrypted or a
/// [safetyCopy] file; the latter stays here, with titles outside the library.
Future<String> writeMangayomiBackupZip({
  required String directory,
  int compressionLevel = 6,
  bool scheduled = false,
  bool encrypt = true,
  bool safetyCopy = false,
  bool signIns = false,
  String? password,
  @visibleForTesting
  ZipFileEncoder Function({String? password})? zipEncoderFactory,
}) async {
  // A title outside the library is worth keeping for what the backup carries
  // of it: its history, tracks and read marks.
  final titles = safetyCopy
      ? mangaRepository.getAll()
      : [
          for (final title in mangaRepository.getFavoritesAnd({
            ...chapterRepository.mangaIdsWithReadChapters(),
            for (final t in trackRepository.getAll()) ?t.mangaId,
            for (final h in historyRepository.getAll()) ?h.mangaId,
          }))
            // Files of this device that were only played.
            if (!isOpenedVideo(title)) title,
        ];
  // What a title's rows are worth without the title: a restore drops them.
  final exportedMangaIds = safetyCopy ? null : {for (final m in titles) ?m.id};
  bool exported(int? mangaId) =>
      exportedMangaIds == null || exportedMangaIds.contains(mangaId);
  final chapters = chapterRepository
      .getAll()
      .where((c) => exported(c.mangaId))
      .toList();
  final chapterIds = {for (final c in chapters) c.id};
  final now = DateTime.now().millisecondsSinceEpoch;
  final datas = <String, dynamic>{
    "version": "2",
    "device": deviceKind,
    if (safetyCopy) "safetyCopy": true,
    "manga": titles.map((e) {
      final json = e.toJson();
      // The next scan makes this cover again, and as numbers per byte the
      // covers of a shelf of books make a backup too big for a phone.
      if (e.coverStamp != null) {
        json
          ..remove('customCoverImage')
          ..remove('coverStamp');
      }
      return json;
    }).toList(),
    "categories": categoryRepository.getAll().map((e) => e.toJson()).toList(),
    "chapters": chapters.map((e) => e.toJson()).toList(),
    "downloads": downloadRepository
        .getAll()
        .where((d) => exportedMangaIds == null || chapterIds.contains(d.id))
        .map((e) => e.toJson())
        .toList(),
    "tracks": trackRepository
        .getAll()
        .where((t) => exported(t.mangaId))
        .map((e) => e.toJson())
        .toList(),
    "history": historyRepository
        .getAll()
        .where((h) => exported(h.mangaId))
        .map((e) => e.toJson())
        .toList(),
    "updates": updateRepository
        .getAll()
        .where((u) => exported(u.mangaId))
        .map((e) => e.toJson())
        .toList(),
    // Session cookies are sign-ins: they travel with those.
    "settings": settingsRepository
        .getAll()
        .map((e) => e.toJson()..['cookiesList'] = [])
        .toList(),
    "extensions_preferences": sourcePreferenceRepository
        .getAll()
        .map((e) => e.toJson())
        .toList(),
    "extensions_string_preferences": [
      for (final v in sourcePreferenceRepository.getAllStringValues())
        if (!LnReaderPreferences.webStorage.contains(v.key) &&
            (v.expiresAt == null || v.expiresAt! > now))
          v.toJson(),
    ],
    "extensions": sourceRepository.getAll().map((e) => e.toJson()).toList(),
    "customButtons": customButtonRepository
        .getAll()
        .map((e) => e.toJson())
        .toList(),
    "words": vocabularyRepository.getAll().map((e) => e.toJson()).toList(),
    // What was chosen for each title while watching it.
    "seriesPicks": [
      for (final MapEntry(:key, :value) in SeriesPicks.changedSince(0).entries)
        if (exported(key))
          {'mangaId': key, 'at': value.changedAt, 'choices': value.choices},
    ],
    "readingDays": readingDayRepository
        .getAll()
        .map((e) => e.toJson())
        .toList(),
  };
  var encryptionPassword = password;
  if (password == null &&
      encrypt &&
      (settingsRepository.currentOrNull?.backupEncryptionEnabled ?? false)) {
    encryptionPassword = await BackupPasswordStorage.get();
    if (encryptionPassword == null) {
      throw Exception(localizedMessage((l10n) => l10n.backup_password_missing));
    }
    datas.addAll({"backupEncryptionPassword": encryptionPassword});
  }
  if (encryptionPassword == null && !safetyCopy) leaveOutAccounts(datas);
  BackupLock? lock;
  if (signIns && !scheduled && encryptionPassword != null) {
    final secrets = await BackupSecrets.onThisDevice(strict: true);
    datas[BackupSecrets.section] = secrets.toJson();
    lock = newBackupLock();
  }
  final regExp = RegExp(r'[^a-zA-Z0-9 .()\-\s]');
  final name =
      '${scheduled ? autoBackupPrefix : 'tabiyomi_'}${DateTime.now().toString().replaceAll(regExp, '_').replaceAll(' ', '_')}';
  final zipPath = p.join(directory, "$name.backup");
  if (zipEncoderFactory != null) {
    await _writeBackupZip(
      datas,
      directory,
      name,
      compressionLevel,
      encryptionPassword,
      lock,
      zipEncoderFactory,
    );
    return zipPath;
  }
  await _writeOffTheUi(
    datas,
    directory,
    name,
    compressionLevel,
    encryptionPassword,
    lock,
  );
  return zipPath;
}

/// Encoding, compressing and locking take seconds. Apart from
/// [writeMangayomiBackupZip] so that the isolate is sent these alone.
Future<void> _writeOffTheUi(
  Map<String, dynamic> datas,
  String directory,
  String name,
  int compressionLevel,
  String? password,
  BackupLock? lock,
) => Isolate.run(
  () => _writeBackupZip(
    datas,
    directory,
    name,
    compressionLevel,
    password,
    lock,
    null,
  ),
);

/// Under a `.tmp` name until complete. The JSON can carry keys and passwords,
/// so it reaches the disk only inside the zip.
Future<void> _writeBackupZip(
  Map<String, dynamic> datas,
  String directory,
  String name,
  int compressionLevel,
  String? password,
  BackupLock? lock,
  ZipFileEncoder Function({String? password})? zipEncoderFactory,
) async {
  final zipPath = p.join(directory, "$name.backup");
  final partPath = '$zipPath.tmp';
  final zipFile = File(partPath);
  final zipPassword = password == null ? null : zipPasswordFor(password, lock);
  final encoder =
      zipEncoderFactory?.call(password: zipPassword) ??
      ZipFileEncoder(password: zipPassword);
  var encoderOpened = false;
  var completed = false;

  try {
    final json = utf8.encode(jsonEncode(datas));
    encoder.create(partPath, level: compressionLevel);
    encoderOpened = true;
    encoder.addArchiveFile(
      ArchiveFile.bytes(backupEntryName(name, lock), json),
    );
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
  }
}

Future<void> shareBackupFile(
  String path, {
  required String title,
  required Rect? at,
}) => shareOrCopy(
  ShareParams(
    files: [XFile(path)],
    subject: p.basename(path),
    title: title,
    sharePositionOrigin: at,
  ),
);
