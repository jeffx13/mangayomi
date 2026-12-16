import 'package:collection/collection.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_decoder.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/pre_import_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/rollback_last_change_tile.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:shiori/shiori.dart';

/// Whether there's a sync server configured to ask about (regardless of
/// whether sync is currently on or off) and, if so, whether it's on.
(bool hasServer, bool syncOn) _syncState(WidgetRef ref) {
  final syncPreference = ref.read(synchingProvider(syncId: 1));
  final hasServer = syncPreference.isConnected;
  return (hasServer, syncPreference.syncOn);
}

/// Runs the restore flow and reports whether anything was actually restored.
///
/// False covers every way out that leaves the app as it was: no file chosen,
/// a confirmation declined, a conflict sheet dismissed. Callers that act on
/// the result, like the first-run screen, need to tell that apart from a
/// restore that went through.
Future<bool> performRestore(BuildContext context, WidgetRef ref) async {
  String? safetyBackupPath;
  try {
    final file = await FilePicker.pickFile(
      linuxOptions: const LinuxOptions(lockParentWindow: true),
    );
    if (file?.path == null || !context.mounted) return false;
    final path = file!.path!;
    // A successful restore pushes to the sync server automatically, so a
    // wrong backup here could overwrite good server data — ask first.
    final (hasServer, syncOn) = _syncState(ref);

    // Nothing to lose: the restore needs no choice or warning.
    final emptyLibrary = mangaRepository.isLibraryEmpty();
    final backupType = peekBackupType(path);
    final isMihonFamily =
        backupType == BackupType.mihon ||
        backupType == BackupType.aniyomi ||
        backupType == BackupType.neko;

    if (backupType == BackupType.mangayomi) {
      return await _performMangayomiRestore(
        context,
        ref,
        path,
        emptyLibrary: emptyLibrary,
      );
    }
    // It restored nothing but counted as restored.
    if (backupType == BackupType.unknown) {
      botToast(context.l10n.backup_unrecognized);
      return false;
    }

    if (!isMihonFamily) {
      if (!context.mounted) return false;
      if (!emptyLibrary) {
        final confirmed = await _confirmPlainRestore(context);
        if (confirmed != true || !context.mounted) return false;
      }
      bool? syncAfterRestore;
      if (hasServer) {
        if (!context.mounted) return false;
        syncAfterRestore = await confirmSyncAfterRestore(
          context,
          syncOn: syncOn,
          replace: true,
        );
        if (!context.mounted) return false;
      }
      final resultDescription = context.l10n.backup_restored;
      showBusyDialog(context, context.l10n.restoring_backup);
      try {
        // As for the other formats: keep the current library to roll back to.
        final safety = await _takeSafetyBackup(context, resultDescription);
        if (!safety.proceed || !context.mounted) return false;
        safetyBackupPath = safety.path;
        await ref.watch(
          doRestoreProvider(
            path: path,
            context: context,
            syncAfterRestore: syncAfterRestore,
          ).future,
        );
      } finally {
        if (context.mounted) hideBusyDialog(context);
      }
      if (!context.mounted) return true;
      ref.invalidate(lastLibrarySnapshotProvider);
      _showImportResultToast(context, ref, resultDescription, safetyBackupPath);
      return true;
    }

    final l10n = context.l10n;
    final preview = await previewTachiBkImport(path);
    if (preview == null) {
      botToast(l10n.backup_unrecognized);
      return false;
    }

    if (!context.mounted) return false;
    // A replace takes only the kinds the file holds titles of.
    final kinds = preview.kinds;
    final keepExisting = emptyLibrary
        ? false
        : kinds.isEmpty
        ? true
        : await _chooseImportMode(context, kinds: kinds);
    if (keepExisting == null || !context.mounted) return false;

    var categoryDecisions = const <String, bool>{};
    var sourceDecisions = const <String, int>{};

    if (keepExisting && preview.conflictingCategories.isNotEmpty) {
      if (!context.mounted) return false;
      final decisions = await _resolveCategoryConflicts(
        context,
        preview.conflictingCategories,
      );
      if (decisions == null || !context.mounted) return false;
      categoryDecisions = decisions;
    }

    if (preview.unmatchedSourceNames.isNotEmpty) {
      if (!context.mounted) return false;
      final decisions = await _resolveSourceConflicts(
        context,
        preview.unmatchedSourceNames,
      );
      if (decisions == null || !context.mounted) return false;
      sourceDecisions = decisions;
    }

    if (!context.mounted) return false;
    if (!emptyLibrary) {
      final proceed = keepExisting
          ? await _confirmImportSummary(context, preview)
          : await _confirmReplaceSummary(context, preview, kinds: kinds);
      if (proceed != true || !context.mounted) return false;
    }

    bool? syncAfterRestore;
    if (hasServer) {
      if (!context.mounted) return false;
      syncAfterRestore = await confirmSyncAfterRestore(
        context,
        syncOn: syncOn,
        replace: !keepExisting,
      );
      if (!context.mounted) return false;
    }

    final resultDescription = keepExisting || emptyLibrary
        ? l10n.import_result_message(
            preview.newSeriesCount,
            preview.updatedSeriesCount,
            preview.newChapterCount,
          )
        : l10n.replace_result_message_kinds(
            _select(kinds),
            preview.newSeriesCount + preview.updatedSeriesCount,
          );

    if (!context.mounted) return false;
    showBusyDialog(context, l10n.restoring_backup);
    try {
      final safety = await _takeSafetyBackup(context, resultDescription);
      // false, not a bare return: performRestore reports whether anything was
      // actually restored, so the first-run screen can tell a cancel from a
      // completed restore. ref.watch is upstream's.
      if (!safety.proceed || !context.mounted) return false;
      safetyBackupPath = safety.path;
      await ref.watch(
        doRestoreProvider(
          path: path,
          context: context,
          merge: keepExisting,
          categoryDecisions: categoryDecisions,
          sourceDecisions: sourceDecisions,
          syncAfterRestore: syncAfterRestore,
        ).future,
      );
    } finally {
      if (context.mounted) hideBusyDialog(context);
    }
    if (!context.mounted) return false;
    ref.invalidate(lastLibrarySnapshotProvider);

    _showImportResultToast(context, ref, resultDescription, safetyBackupPath);
    return true;
  } catch (e, s) {
    toastError(e, stack: s, source: 'restore');
    if (safetyBackupPath != null && context.mounted) {
      offerLibraryRollback(context, ref, safetyBackupPath);
    }
    return false;
  }
}

/// Native mangayomi-format restore, with the same merge/replace choice and
/// category/source conflict resolution the Mihon-family path already has -
/// the dialogs below are shared with it, not duplicated.
Future<bool> _performMangayomiRestore(
  BuildContext context,
  WidgetRef ref,
  String path, {
  required bool emptyLibrary,
}) async {
  String? safetyBackupPath;
  try {
    final Map<String, dynamic> backup;
    try {
      backup = await decodeMangayomiBackup(path, context);
    } catch (e, s) {
      recordError(
        e,
        stack: s,
        source: 'restore_decode',
        level: LogLevel.warning,
      );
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
    final l10n = context.l10n;
    final preview = previewMangayomiBackup(backup);

    final keepExisting = emptyLibrary
        ? false
        : await _chooseImportMode(context);
    if (keepExisting == null || !context.mounted) return false;

    var categoryDecisions = const <String, bool>{};
    var sourceDecisions = const <String, int>{};

    if (keepExisting && preview.conflictingCategories.isNotEmpty) {
      if (!context.mounted) return false;
      final decisions = await _resolveCategoryConflicts(
        context,
        preview.conflictingCategories,
      );
      if (decisions == null || !context.mounted) return false;
      categoryDecisions = decisions;
    }

    if (preview.unmatchedSourceNames.isNotEmpty) {
      if (!context.mounted) return false;
      final decisions = await _resolveSourceConflicts(
        context,
        preview.unmatchedSourceNames,
      );
      if (decisions == null || !context.mounted) return false;
      sourceDecisions = decisions;
    }

    if (!context.mounted) return false;
    if (!emptyLibrary) {
      final proceed = keepExisting
          ? await _confirmImportSummary(context, preview)
          : await _confirmReplaceSummary(context, preview);
      if (proceed != true || !context.mounted) return false;
    }

    // Same question the other backup formats ask: a restore that the sync
    // server is never told about leaves the server on the old library.
    bool? syncAfterRestore;
    final (hasServer, syncOn) = _syncState(ref);
    if (hasServer) {
      syncAfterRestore = await confirmSyncAfterRestore(
        context,
        syncOn: syncOn,
        replace: !keepExisting,
      );
      if (!context.mounted) return false;
    }

    final resultDescription = keepExisting || emptyLibrary
        ? l10n.import_result_message(
            preview.newSeriesCount,
            preview.updatedSeriesCount,
            preview.newChapterCount,
          )
        : l10n.replace_result_message(
            preview.newSeriesCount + preview.updatedSeriesCount,
          );

    if (!context.mounted) return false;
    showBusyDialog(context, l10n.restoring_backup);
    try {
      final safety = await _takeSafetyBackup(context, resultDescription);
      if (!safety.proceed || !context.mounted) return false;
      safetyBackupPath = safety.path;
      await ref.watch(
        doRestoreProvider(
          path: path,
          context: context,
          merge: keepExisting,
          categoryDecisions: categoryDecisions,
          sourceDecisions: sourceDecisions,
          decodedMangayomiBackup: backup,
          syncAfterRestore: syncAfterRestore,
        ).future,
      );
    } finally {
      if (context.mounted) hideBusyDialog(context);
    }
    if (!context.mounted) return false;
    ref.invalidate(lastLibrarySnapshotProvider);

    _showImportResultToast(context, ref, resultDescription, safetyBackupPath);
    return true;
  } catch (e, s) {
    toastError(e, stack: s, source: 'restore');
    if (safetyBackupPath != null && context.mounted) {
      offerLibraryRollback(context, ref, safetyBackupPath);
    }
    return false;
  }
}

Future<bool?> _confirmPlainRestore(BuildContext context) {
  final l10n = context.l10n;
  return showShioriConfirm(
    context,
    title: l10n.restore_backup,
    message: l10n.restore_backup_warning_title,
    confirmLabel: l10n.restore_backup,
  );
}

/// Keep what is in the library and add the backup's, or replace it. An empty
/// library offers Replace first: only that brings back settings and
/// extensions.
///
/// [kinds] are those a replace takes, null for the whole library.
Future<bool?> _chooseImportMode(BuildContext context, {Set<ItemType>? kinds}) {
  final l10n = context.l10n;
  final options = [
    ShioriChoice(
      true,
      l10n.import_mode_keep_existing,
      subtitle: l10n.import_mode_keep_existing_subtitle,
      icon: Symbols.merge_type_rounded,
    ),
    ShioriChoice(
      false,
      l10n.import_mode_replace,
      subtitle: kinds == null
          ? l10n.import_mode_replace_subtitle
          : l10n.import_mode_replace_subtitle_kinds(_select(kinds)),
      icon: Symbols.delete_sweep_rounded,
    ),
  ];
  return showShioriChoice<bool>(
    context,
    title: l10n.import_mode_title,
    message: kinds == null
        ? l10n.import_mode_message
        : l10n.import_mode_message_kinds(_select(kinds)),
    options: mangaRepository.countFavorites() == 0
        ? options.reversed.toList()
        : options,
  );
}

/// How the texts on replacing some kinds alone name [kinds].
String _select(Set<ItemType> kinds) =>
    kinds.length == 1 ? kinds.single.name : 'other';

/// The categories both sides have: the ticked ones are kept.
Future<Map<String, bool>?> _resolveCategoryConflicts(
  BuildContext context,
  List<String> conflicts,
) async {
  final l10n = context.l10n;
  final kept = await showShioriMultiChoice<String>(
    context,
    title: l10n.category_conflict_title,
    message: l10n.category_conflict_message,
    selected: conflicts.toSet(),
    confirmLabel: l10n.ok,
    options: [for (final name in conflicts) ShioriChoice(name, name)],
  );
  if (kept == null) return null;
  return {for (final name in conflicts) name: kept.contains(name)};
}

/// For each source the backup names and this device lacks, an installed
/// one to use instead, or none.
Future<Map<String, int>?> _resolveSourceConflicts(
  BuildContext context,
  Map<String, ItemType> unmatched,
) async {
  final l10n = context.l10n;
  // The choice sheet answers null when dismissed; "keep" needs its own
  // value.
  const keep = -1;
  final selections = <String, int>{
    for (final name in unmatched.keys) name: keep,
  };
  return showDialog<Map<String, int>>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setState) {
          return ShioriDialog(
            title: l10n.source_conflict_title,
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.source_conflict_message),
                  const SizedBox(height: ShioriSpace.s8),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final MapEntry(key: name, value: itemType)
                            in unmatched.entries)
                          ShioriValueRow<int>(
                            title: name,
                            value: selections[name]!,
                            options: [
                              ShioriChoice(keep, l10n.source_conflict_keep),
                              for (final source in installedSourcesFor(
                                itemType,
                              ))
                                ShioriChoice(
                                  source.id!,
                                  "${source.name} (${source.lang})",
                                ),
                            ],
                            onChanged: (v) =>
                                setState(() => selections[name] = v),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: dialogCancelConfirmActions(
              dialogContext: dialogContext,
              confirmLabel: l10n.ok,
              onCancel: () => Navigator.pop(dialogContext, null),
              onConfirm: () => Navigator.pop(dialogContext, {
                for (final e in selections.entries)
                  if (e.value != keep) e.key: e.value,
              }),
            ),
          );
        },
      );
    },
  );
}

Future<bool?> _confirmImportSummary(
  BuildContext context,
  TachiBkImportPreview preview,
) {
  final l10n = context.l10n;
  return showShioriConfirm(
    context,
    title: l10n.import_summary_title,
    message: _withContents(
      l10n,
      l10n.import_summary_message(
        preview.newSeriesCount,
        preview.updatedSeriesCount,
        preview.newChapterCount,
      ),
      preview,
    ),
    confirmLabel: l10n.import_summary_confirm,
  );
}

/// [message] with what the backup holds by kind and of local books.
String _withContents(
  AppLocalizations l10n,
  String message,
  TachiBkImportPreview preview,
) {
  final kinds = preview.titlesByType;
  return [
    message,
    if (kinds.values.any((n) => n > 0))
      l10n.restore_preview_kinds(
        kinds[ItemType.manga] ?? 0,
        kinds[ItemType.anime] ?? 0,
        kinds[ItemType.novel] ?? 0,
      ),
    if (preview.localBooks > 0)
      preview.missingLocalFolders.isEmpty
          ? l10n.restore_preview_local_books(preview.localBooks)
          : l10n.restore_preview_local_folders(
              preview.localBooks,
              preview.missingLocalFolders.join(', '),
            ),
  ].join('\n\n');
}

Future<bool?> _confirmReplaceSummary(
  BuildContext context,
  TachiBkImportPreview preview, {
  Set<ItemType>? kinds,
}) async {
  final current = {
    for (final type in ItemType.values)
      type: kinds == null
          ? await mangaRepository.countFavoritesByItemType(type)
          : kinds.contains(type)
          ? (await mangaRepository.getFavoritesNonLocalArchiveByItemType(type))
                .length
          : 0,
  };
  if (!context.mounted) return null;
  final l10n = context.l10n;
  final currentCount = current.values.sum;
  final backupCount = preview.newSeriesCount + preview.updatedSeriesCount;
  return showShioriConfirm(
    context,
    title: kinds == null
        ? l10n.replace_summary_title
        : l10n.replace_summary_title_kinds(_select(kinds)),
    message: _withContents(
      l10n,
      [
        kinds == null
            ? l10n.replace_summary_message(currentCount, backupCount)
            : l10n.replace_summary_message_kinds(
                _select(kinds),
                currentCount,
                backupCount,
              ),
        // Next to the backup's own: a backup of manga alone takes the novels
        // and anime away too.
        if (kinds == null && currentCount > 0)
          l10n.replace_summary_current_kinds(
            current[ItemType.manga]!,
            current[ItemType.anime]!,
            current[ItemType.novel]!,
          ),
      ].join('\n\n'),
      preview,
    ),
    confirmLabel: l10n.replace_summary_confirm,
    destructive: true,
  );
}

/// Saves the current library to roll back to after the restore described
/// by [description]. When it can't be saved the user is asked whether to
/// restore without it (proceed false: they said no).
///
/// Runs under the caller's busy dialog, which is showing again on return.
Future<_SafetyBackup> _takeSafetyBackup(
  BuildContext context,
  String description,
) async {
  try {
    final path = await createLibrarySafetyBackup();
    await writeLastLibrarySnapshot(
      LibrarySafetySnapshot(
        backupPath: path,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        description: description,
      ),
    );
    return (path: path, proceed: true);
  } catch (e, s) {
    recordError(e, stack: s, source: "safety_backup", level: LogLevel.warning);
    if (!context.mounted) return (path: null, proceed: false);
    final l10n = context.l10n;
    hideBusyDialog(context);
    final proceed = await showShioriConfirm(
      context,
      title: l10n.restore_without_safety_copy_title,
      message: l10n.restore_without_safety_copy_message(
        errorToastMessage(e, maxLength: 120),
      ),
      confirmLabel: l10n.restore_without_safety_copy_confirm,
      destructive: true,
    );
    if (context.mounted) showBusyDialog(context, l10n.restoring_backup);
    return (path: null, proceed: proceed);
  }
}

typedef _SafetyBackup = ({String? path, bool proceed});

void _showImportResultToast(
  BuildContext context,
  WidgetRef ref,
  String resultDescription,
  String? safetyBackupPath,
) {
  final l10n = context.l10n;
  botToast(
    resultDescription,
    tone: ShioriToastTone.success,
    second: 8,
    actions: [
      if (safetyBackupPath != null)
        ShioriToastAction(
          l10n.roll_back,
          () => offerLibraryRollback(context, ref, safetyBackupPath),
        ),
    ],
  );
}
