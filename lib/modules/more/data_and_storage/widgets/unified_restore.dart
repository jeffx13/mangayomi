import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/browse/sourceless/missing_sources.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_decoder.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_secrets.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/pre_import_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/restore_questions.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/rollback_last_change_tile.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/local_folder_edits.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:shiori/shiori.dart';

/// False for every way out that leaves the app as it was, a roll back too: the
/// first-run screen tells that from a restore.
Future<bool> performRestore(BuildContext context, WidgetRef ref) async {
  try {
    final file = await FilePicker.pickFile(
      linuxOptions: const LinuxOptions(lockParentWindow: true),
    );
    if (file?.path == null || !context.mounted) return false;
    return await restoreBackupFile(context, ref, file!.path!);
  } catch (e, s) {
    toastError(e, stack: s, source: 'restore');
    return false;
  }
}

/// [performRestore] for a file already on this device.
Future<bool> restoreBackupFile(
  BuildContext context,
  WidgetRef ref,
  String path,
) async {
  try {
    var backupType = BackupType.unknown;
    try {
      backupType = peekBackupType(path);
    } on ArchiveException {
      // Cut short or not a backup: told apart below.
    }
    switch (backupType) {
      case BackupType.mangayomi:
        return await _restoreMangayomi(context, ref, path);
      case BackupType.kotatsu:
        return await _restore(context, ref, path);
      case BackupType.mihon:
      case BackupType.aniyomi:
      case BackupType.neko:
        final preview = await previewTachiBkImport(path);
        if (preview == null || !context.mounted) return false;
        // A replace takes only the kinds the file holds titles of.
        return await _restore(
          context,
          ref,
          path,
          preview: preview,
          kinds: preview.kinds,
        );
      // It restored nothing but counted as restored.
      case BackupType.unknown:
        botToast(
          isCutShort(path)
              ? context.l10n.backup_damaged
              : context.l10n.backup_unrecognized,
        );
        return false;
    }
  } catch (e, s) {
    toastError(e, stack: s, source: 'restore');
    return false;
  }
}

/// Opens the app's own or a Mangayomi backup, which may be locked and may
/// carry keys, then restores it.
Future<bool> _restoreMangayomi(
  BuildContext context,
  WidgetRef ref,
  String path,
) async {
  final Map<String, dynamic> backup;
  try {
    backup = await decodeMangayomiBackup(path, context);
  } catch (e, s) {
    recordError(e, stack: s, source: 'restore_decode', level: LogLevel.warning);
    if (context.mounted) {
      botToast(
        context.l10n.restore_failed(errorToastMessage(e, maxLength: 120)),
        tone: ShioriToastTone.error,
        second: 6,
      );
    }
    return false;
  }
  if (!context.mounted) return false;
  var secrets = BackupSecrets.takeFrom(backup);
  final preview = previewMangayomiBackup(backup);

  // What the file holds is said before anything is asked or changed.
  if (!secrets.isEmpty) {
    final device = await BackupSecrets.onThisDevice();
    if (!context.mounted) return false;
    final overwrite = await confirmSecrets(context, preview, secrets, device);
    if (overwrite == null || !context.mounted) return false;
    if (!overwrite) secrets = secrets.missingFrom(device);
  }
  return _restore(
    context,
    ref,
    path,
    preview: preview,
    backup: backup,
    secrets: secrets,
  );
}

/// Without a [preview] (Kotatsu) there is only a warning. [kinds] are those a
/// replace takes, null for all; [backup] and [secrets] the app's own format.
Future<bool> _restore(
  BuildContext context,
  WidgetRef ref,
  String path, {
  TachiBkImportPreview? preview,
  Set<ItemType>? kinds,
  Map<String, dynamic>? backup,
  BackupSecrets? secrets,
}) async {
  String? safetyBackupPath;
  try {
    final l10n = context.l10n;
    // Then the restore needs no choice or warning.
    final emptyLibrary = await nothingToLose();
    if (!context.mounted) return false;
    final holdsSecrets = secrets != null && !secrets.isEmpty;
    // Then there is no library to ask about.
    final keysAlone = holdsSecrets && !backup!.values.any((v) => v is List);
    // A file without a library takes none away.
    final holdsLibrary = backup == null || backup['manga'] != null;

    var keepExisting = false;
    var categoryDecisions = const <String, bool>{};
    var sourceDecisions = const <String, int>{};
    if (preview == null) {
      if (!emptyLibrary) {
        final confirmed = await confirmKotatsuRestore(context);
        if (confirmed != true || !context.mounted) return false;
      }
    } else {
      final mode = emptyLibrary
          ? false
          : keysAlone || (kinds?.isEmpty ?? false)
          ? true
          : await chooseImportMode(context, kinds: kinds);
      if (mode == null || !context.mounted) return false;
      keepExisting = mode;

      if (keepExisting && preview.conflictingCategories.isNotEmpty) {
        final decisions = await resolveCategoryConflicts(
          context,
          preview.conflictingCategories,
        );
        if (decisions == null || !context.mounted) return false;
        categoryDecisions = decisions;
      }

      // A replace with the file's own sources takes this device's away, so none
      // of those can stand in.
      final unmatched = !keepExisting && backup?['extensions'] != null
          ? const <String, ItemType>{}
          : preview.unmatchedSourceNames;
      if (unmatched.values.any((t) => installedSourcesFor(t).isNotEmpty)) {
        final decisions = await resolveSourceConflicts(context, unmatched);
        if (decisions == null || !context.mounted) return false;
        sourceDecisions = decisions;
      }

      if (!emptyLibrary && !keysAlone && (keepExisting || holdsLibrary)) {
        final proceed = keepExisting
            ? await confirmImportSummary(context, preview)
            : await confirmReplaceSummary(context, preview, kinds: kinds);
        if (proceed != true || !context.mounted) return false;
      }
    }

    // A restore that the sync server is never told about leaves the server on
    // the old library.
    bool? syncAfterRestore;
    final sync = ref.read(synchingProvider(syncId: 1));
    if (sync.isConnected && !keysAlone) {
      syncAfterRestore = await confirmSyncAfterRestore(
        context,
        syncOn: sync.syncOn,
        replace: !keepExisting,
      );
      if (!context.mounted) return false;
    }

    final resultDescription = keysAlone
        ? l10n.backup_keys_and_sign_ins
        : preview == null || !holdsLibrary
        ? l10n.backup_restored
        : keepExisting || emptyLibrary
        ? l10n.import_result_message(
            preview.newSeriesCount,
            preview.updatedSeriesCount,
            preview.newChapterCount,
          )
        : kinds != null
        ? l10n.replace_result_message_kinds(
            kindsChoice(kinds),
            preview.newSeriesCount + preview.updatedSeriesCount,
          )
        : l10n.replace_result_message(
            preview.newSeriesCount + preview.updatedSeriesCount,
          );

    var hideBusy = showBusyDialog(context, l10n.restoring_backup);
    try {
      final safety = await _takeSafetyBackup(
        context,
        resultDescription,
        hideBusy,
      );
      // performRestore reports whether anything was restored, so false.
      if (!safety.proceed || !context.mounted) return false;
      safetyBackupPath = safety.path;
      if (safetyBackupPath == null) {
        hideBusy = showBusyDialog(context, l10n.restoring_backup);
      }
      await ref.watch(
        doRestoreProvider(
          path: path,
          context: context,
          merge: keepExisting,
          categoryDecisions: categoryDecisions,
          sourceDecisions: sourceDecisions,
          decodedMangayomiBackup: backup,
          secrets: secrets,
          syncAfterRestore: syncAfterRestore,
          safetyCopy: backup == null ? null : safetyBackupPath,
        ).future,
      );
    } finally {
      hideBusy();
    }
    if (!context.mounted) return true;
    ref.invalidate(lastLibrarySnapshotProvider);

    // Its own titles, where the file's are all there is.
    final back =
        !keysAlone &&
            (emptyLibrary ||
                (preview != null && !keepExisting && kinds == null))
        ? titlesInWords(context.l10n, mangaRepository.getFavorites())
        : null;
    final rollBack = safetyBackupPath;
    var rolledBack = false;
    await offerMissingSources(
      context,
      came: CameBack(
        title: back != null && holdsLibrary
            ? context.l10n.missing_sources_title
            : context.l10n.backup_restored,
        summary: holdsLibrary
            ? back ?? (preview == null || keysAlone ? null : resultDescription)
            : null,
        details: [
          if (holdsSecrets) cameAlong(context.l10n, secrets),
          if (preview != null && preview.missingLocalFolders.isNotEmpty)
            context.l10n.restore_preview_local_folders(
              preview.localBooks,
              preview.missingLocalFolders.join(', '),
            ),
        ],
        byHand: holdsSecrets ? context.l10n.backup_by_hand : null,
        sources: !keysAlone,
        rollBack: rollBack == null
            ? null
            : () async {
                // The welcome may be gone by now.
                final page = context.mounted
                    ? context
                    : navigatorKey.currentContext;
                if (page != null) {
                  rolledBack = await offerLibraryRollback(page, rollBack);
                }
              },
      ),
    );
    return !rolledBack;
  } catch (e, s) {
    toastError(e, stack: s, source: 'restore');
    if (safetyBackupPath != null && context.mounted) {
      offerLibraryRollback(context, safetyBackupPath);
    }
    return false;
  }
}

/// When it can't be saved, takes the busy box away and asks whether to restore
/// without it.
Future<_SafetyBackup> _takeSafetyBackup(
  BuildContext context,
  String description,
  VoidCallback hideBusy,
) async {
  try {
    return (path: await takeLibrarySafetyCopy(description), proceed: true);
  } catch (e, s) {
    recordError(e, stack: s, source: "safety_backup", level: LogLevel.warning);
    if (!context.mounted) return (path: null, proceed: false);
    final l10n = context.l10n;
    hideBusy();
    final proceed = await showShioriConfirm(
      context,
      title: l10n.restore_without_safety_copy_title,
      message: l10n.restore_without_safety_copy_message(
        errorToastMessage(e, maxLength: 120),
      ),
      confirmLabel: l10n.restore_without_safety_copy_confirm,
      destructive: true,
    );
    return (path: null, proceed: proceed);
  }
}

typedef _SafetyBackup = ({String? path, bool proceed});
