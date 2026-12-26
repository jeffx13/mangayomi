import 'package:shiori/shiori.dart';

import 'dart:async';

import 'package:archive/archive_io.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_decoder.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/backup_encryption_password_dialog.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_secrets.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/kotatsu_restore_service.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/mangayomi_restore_service.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/sign_ins_change.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/tachiyomi_restore_service.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/sync/sync_failure_text.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/plays_on.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'restore.g.dart';

/// A caller that previewed the backup passes it decoded, with its [secrets]
/// taken out. [syncAfterRestore] is null if unasked. Throws; the caller tells.
@riverpod
Future<void> doRestore(
  Ref ref, {
  required String path,
  required BuildContext context,
  bool merge = false,
  Map<String, bool> categoryDecisions = const {},
  Map<String, int> sourceDecisions = const {},
  Map<String, dynamic>? decodedMangayomiBackup,
  BackupSecrets? secrets,
  bool? syncAfterRestore,
  String? safetyCopy,
  bool rollsBack = false,
}) async {
  // Else the provider is disposed if the calling widget unmounts mid-restore.
  final keepAliveLink = ref.keepAlive();
  // Resolved before any await, so it's safe to use after one.
  final l10n = l10nLocalizations(context);
  // Riverpod forbids changing a provider during initialization. A microtask: a
  // real delay let the busy dialog close and unmount this provider's context.
  await Future<void>.value();
  // What is heard knows its place by a number the backup may give to another.
  playsOn.value?.end();
  if (ref.read(readAloudProvider) != null) {
    unawaited(NovelTtsService.instance.stop());
  }
  ref.read(listeningMemoryProvider.notifier)
    ..keepLast(null)
    ..keepSlept(null);
  // No sync may race the restore and pull the old state back.
  ref.read(restoreSyncGuardProvider.notifier).start();
  BackgroundWork.begin(BackgroundWorkKind.restore);
  // A locked phone suspends the app in the middle of it.
  final awake = Object();
  KeepAwake.hold(awake);
  var uploadStarted = false;
  InputFileStream? zip;
  try {
    // Zip filenames are never encrypted, so the type needs no password.
    zip = InputFileStream(path);
    final archive = ZipDecoder().decodeStream(zip);
    final backupType = checkBackupType(path, archive);
    switch (backupType) {
      case BackupType.mangayomi:
        if (!context.mounted) return;
        final signIns = rollsBack ? await SignInsChange.of(path) : null;
        if (!context.mounted) return;
        final backup =
            decodedMangayomiBackup ??
            await decodeMangayomiBackup(
              path,
              context,
              password: signIns?.earlierPassword,
            );
        final carried = secrets ?? BackupSecrets.takeFrom(backup);
        await MangayomiRestoreService.restore(
          ref,
          backup,
          merge: merge,
          categoryDecisions: categoryDecisions,
          sourceDecisions: sourceDecisions,
        );
        Future<void> bringSignIns() async {
          final kept = await carried.apply();
          if (!kept && l10n != null) {
            botToast(l10n.backup_keys_not_saved, second: 5);
          }
          // The backup's password is restored along with it, like its
          // settings.
          final password = carried.backupPassword;
          if (password != null && context.mounted) {
            await persistResolvedPassword(password, context);
          }
          await signIns?.undo();
        }

        await (safetyCopy == null
            ? bringSignIns()
            : SignInsChange.record(safetyCopy, bringSignIns));
        break;
      case BackupType.kotatsu:
        await KotatsuRestoreService.restore(ref, archive);
        break;
      case BackupType.mihon:
      case BackupType.aniyomi:
      case BackupType.neko:
        await TachiyomiRestoreService.restore(
          ref,
          path,
          backupType,
          merge: merge,
          categoryDecisions: categoryDecisions,
          sourceDecisions: sourceDecisions,
        );
        break;
      default:
    }
    if (backupType != BackupType.unknown) {
      // A backup leaves out the covers a scan made, and a replace took the
      // local titles it didn't have.
      unawaited(ref.read(localScanProvider)());
      // Each caller reports the result (and offers the rollback), so nothing is
      // shown here.
      if (syncAfterRestore == true && l10n != null) {
        // Turned on first: startSync below is also the connection check.
        await ref.read(synchingProvider(syncId: 1).notifier).setSyncOn(true);
        // Not awaited, so the network holds nothing up; it clears the guard.
        uploadStarted = true;
        unawaited(
          _uploadToSyncServerIfConnected(
            ref,
            l10n,
            keepAliveLink.close,
            // Mihon's and Kotatsu's replace only some kinds: forcing all
            // would put this device's older rows over newer ones.
            forceUpload: !merge && backupType == BackupType.mangayomi,
          ),
        );
      }
    } else if (l10n != null) {
      botToast(l10n.backup_unrecognized, second: 5);
    }
  } finally {
    // Closed only now: reading an entry reopens a closed stream, and the
    // Kotatsu restore reads its entries from this archive.
    zip?.closeSync();
    KeepAwake.release(awake);
    BackgroundWork.end(BackgroundWorkKind.restore);
    if (!uploadStarted) {
      ref.read(restoreSyncGuardProvider.notifier).finish();
      // Released on a later event-loop turn so the provider isn't disposed
      // before its future has delivered the result to the caller.
      Timer.run(keepAliveLink.close);
    }
  }
}

/// Or the next sync pulls the old state back. [forceUpload] puts the whole
/// library over what the other end has. Always clears the restore guard.
Future<void> _uploadToSyncServerIfConnected(
  Ref ref,
  AppLocalizations l10n,
  void Function() releaseKeepAlive, {
  required bool forceUpload,
}) async {
  void failed(String reason) => botToast(
    l10n.restore_sync_push_failed(reason),
    tone: ShioriToastTone.warning,
    second: 8,
  );
  try {
    if (!ref.read(synchingProvider(syncId: 1)).isConnected) return;
    // Kept until it is through: the restored rows are older than the last sync,
    // so a later one would leave them here.
    if (forceUpload) {
      await ref
          .read(synchingProvider(syncId: 1).notifier)
          .sendAllNext(restoredAt: DateTime.now().millisecondsSinceEpoch);
    }
    botToast(l10n.restore_sync_uploading);
    final success = await ref
        .read(syncServerProvider(syncId: 1).notifier)
        .startSync(l10n, true, bypassRestoreGuard: true);
    if (success) {
      botToast(l10n.restore_sync_upload_success);
    } else if (syncFailureText(l10n, ref.read(synchingProvider(syncId: 1)))
        case final reason?) {
      failed(reason);
    }
  } catch (e, s) {
    recordError(e, stack: s, source: 'restore_sync_upload');
    failed(errorToastMessage(e, maxLength: 120));
  } finally {
    ref.read(restoreSyncGuardProvider.notifier).finish();
    releaseKeepAlive();
  }
}
