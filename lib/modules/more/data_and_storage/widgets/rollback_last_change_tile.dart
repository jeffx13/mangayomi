import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/pre_import_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/error_toast.dart';

class RollbackLastChangeTile extends ConsumerWidget {
  const RollbackLastChangeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshots = ref.watch(lastLibrarySnapshotProvider).asData?.value;
    if (snapshots == null || snapshots.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;

    String when(LibrarySafetySnapshot snapshot) =>
        dateWithHour('${snapshot.createdAt}', ref: ref, context: context);
    final single = snapshots.length == 1;
    return ShioriSettingRow(
      icon: Symbols.settings_backup_restore_rounded,
      title: l10n.roll_back_last_change,
      subtitle: single
          ? l10n.roll_back_last_change_subtitle(
              when(snapshots.first),
              snapshots.first.description,
            )
          : l10n.roll_back_available_count(snapshots.length),
      destructive: true,
      onTap: () async {
        final snapshot = single
            ? snapshots.first
            : await showShioriChoice<LibrarySafetySnapshot>(
                context,
                title: l10n.roll_back_last_change,
                options: [
                  for (final s in snapshots)
                    ShioriChoice(s, s.description, subtitle: when(s)),
                ],
              );
        if (snapshot == null || !context.mounted) return;
        await offerLibraryRollback(context, snapshot.backupPath);
      },
    );
  }
}

/// True once it was rolled back.
Future<bool> offerLibraryRollback(
  BuildContext context,
  String safetyBackupPath,
) async {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final confirmed = await showShioriConfirm(
    context,
    title: l10n.roll_back,
    message: l10n.roll_back_confirm_message,
    confirmLabel: l10n.roll_back,
    destructive: true,
  );
  if (!confirmed || !context.mounted) return false;

  bool? syncAfterRestore;
  final syncPreference = container.read(synchingProvider(syncId: 1));
  if (syncPreference.isConnected) {
    syncAfterRestore = await confirmSyncAfterRestore(
      context,
      syncOn: syncPreference.syncOn,
      replace: true,
    );
    if (!context.mounted) return false;
  }

  showBusyDialog(context, l10n.restoring_backup);
  // The way back from the roll back itself, kept once it has happened.
  String? undoPath;
  try {
    undoPath = await createLibrarySafetyBackup();
    if (!context.mounted) throw StateError('the page closed');
    await container.read(
      doRestoreProvider(
        path: safetyBackupPath,
        context: context,
        merge: false,
        syncAfterRestore: syncAfterRestore,
        safetyCopy: undoPath,
        rollsBack: true,
      ).future,
    );
  } catch (e, s) {
    // Keep the snapshot: the roll back did not happen, so it is still the
    // way back.
    toastError(e, stack: s, source: 'rollback');
    if (undoPath != null) {
      try {
        await deleteSafetyCopy(undoPath);
      } catch (_) {}
    }
    return false;
  } finally {
    if (context.mounted) hideBusyDialog(context);
  }
  await removeLibrarySnapshot(safetyBackupPath);
  await writeLastLibrarySnapshot(
    LibrarySafetySnapshot(
      backupPath: undoPath,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      description: l10n.roll_back_undo_description,
    ),
  );
  container.invalidate(lastLibrarySnapshotProvider);
  botToast(l10n.roll_back_done);
  return true;
}
