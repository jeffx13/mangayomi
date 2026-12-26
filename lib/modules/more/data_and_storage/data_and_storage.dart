import 'package:mangayomi/utils/platform_utils.dart';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/library_cleanup_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_choice.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_compression.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_encryption.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/storage_usage.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/backup_encryption_password_dialog.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/rollback_last_change_tile.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/sync_backups_group.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/unified_restore.dart';
import 'package:mangayomi/modules/settings/downloads/folder_place.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/automatic_backups.dart';
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/utils/memory_probe.dart' show formatBytes;

Future<void> _share(BuildContext row, String path) async {
  final box = row.findRenderObject()! as RenderBox;
  await shareBackupFile(
    path,
    title: row.l10n.share_backup_file,
    at: box.localToGlobal(Offset.zero) & box.size,
  );
}

/// A backup at once, into the backup folder, with what was chosen last. Only
/// keys and sign-ins without a saved password have a question first.
Future<void> _backUpNow(BuildContext context, WidgetRef ref) async {
  final signIns = ref.read(backupSignInsProvider);
  String? password;
  if (signIns &&
      !(ref.read(backupEncryptionEnabledProvider) &&
          await BackupPasswordStorage.get() != null)) {
    if (!context.mounted) return;
    final lock = await showBackupLockDialog(context, offerStored: false);
    if (lock == null) return;
    password = lock.password;
  }
  if (!context.mounted) return;
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    final directory = await automaticBackupDirectory(
      ref.read(autoBackupLocationStateProvider).$2,
    );
    await StorageProvider().createDirectorySafely(directory.path);
    if (!context.mounted) return;
    await createBackup(
      container,
      path: directory.path,
      context: context,
      signIns: signIns,
      password: password,
      closes: false,
    );
  } catch (error, stack) {
    toastBackupFailure(error, stack);
  }
}

class BackupSettings extends ConsumerWidget {
  const BackupSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backupFrequency = ref.watch(backupFrequencyStateProvider);
    final autoBackupLocation = ref.watch(autoBackupLocationStateProvider);
    final lastBackup = ref.watch(lastBackupProvider).asData?.value;
    final l10n = l10nLocalizations(context)!;
    final compression = ref.watch(backupCompressionLevelProvider);
    final backupEncryptionEnabled = ref.watch(backupEncryptionEnabledProvider);
    final group = ShioriSettingsGroup(
      title: l10n.backup_and_restore,
      footer: l10n.backup_and_restore_warning_info,
      children: [
        // Two actions, not a choice: a segmented control with nothing
        // selected is read out as a pair of toggles.
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ShioriSpace.s16,
            vertical: ShioriSpace.s8,
          ),
          // Side by side where both labels fit, else stacked.
          child: LayoutBuilder(
            builder: (context, constraints) {
              final create = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                // A caption of two lines would else touch the button.
                spacing: ShioriSpace.s4,
                children: [
                  ShioriButton(
                    expand: true,
                    icon: Symbols.save_rounded,
                    label: l10n.back_up_now,
                    onPressed: () => _backUpNow(context, ref),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          ref.watch(backupSignInsProvider)
                              ? l10n.backup_now_all
                              : l10n.backup_now_without_keys,
                          style: context.shiori.caption,
                        ),
                      ),
                      ShioriButton.quiet(
                        label: l10n.change,
                        onPressed: () => context.push('/createBackup'),
                      ),
                    ],
                  ),
                ],
              );
              final restore = ShioriButton.secondary(
                expand: true,
                icon: Symbols.settings_backup_restore_rounded,
                label: l10n.restore_backup,
                onPressed: () => performRestore(context, ref),
              );
              if (constraints.maxWidth < 520) {
                return Column(
                  spacing: ShioriSpace.s8,
                  children: [create, restore],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ShioriSpace.s12,
                children: [
                  Expanded(child: create),
                  Expanded(child: restore),
                ],
              );
            },
          ),
        ),
        const RollbackLastChangeTile(),
        if (lastBackup != null)
          Builder(
            builder: (row) => ShioriSettingRow(
              icon: Symbols.history_rounded,
              title: l10n.last_backup,
              value:
                  '${dateWithHour('${lastBackup.written.millisecondsSinceEpoch}', ref: ref, context: context)}'
                  ' · ${formatBytes(lastBackup.size)}',
              trailing: IconButton(
                tooltip: l10n.share,
                icon: const Icon(Symbols.ios_share_rounded),
                onPressed: () => _share(row, lastBackup.path),
              ),
            ),
          ),
        ShioriValueRow<int>(
          icon: Symbols.schedule_rounded,
          title: l10n.backup_frequency,
          value: backupFrequency,
          options: [
            for (final (i, name) in _getBackupFrequencyList(context).indexed)
              ShioriChoice(i, name),
          ],
          onChanged: (v) =>
              ref.read(backupFrequencyStateProvider.notifier).set(v),
        ),
        if (!isIOS)
          ShioriSettingRow(
            icon: Symbols.folder_rounded,
            title: l10n.backup_location,
            value: folderPlace(
              context,
              autoBackupLocation.$2.isEmpty
                  ? autoBackupLocation.$1
                  : autoBackupLocation.$2,
            ),
            onTap: () async {
              final result = await FilePicker.getDirectoryPath(
                linuxOptions: const LinuxOptions(lockParentWindow: true),
              );
              if (result != null) {
                ref.read(autoBackupLocationStateProvider.notifier).set(result);
              }
            },
          ),
        ShioriSwitchRow(
          icon: Symbols.lock_rounded,
          title: l10n.encrypt_backups,
          subtitle: l10n.encrypt_backups_info,
          value: backupEncryptionEnabled,
          onChanged: (value) async {
            if (!value) {
              await ref
                  .read(backupEncryptionEnabledProvider.notifier)
                  .set(false);
              await BackupPasswordStorage.clear();
              return;
            }
            final saved = await showBackupEncryptionPasswordDialog(context);
            if (saved == true) {
              await ref
                  .read(backupEncryptionEnabledProvider.notifier)
                  .set(true);
            }
          },
        ),
        ShioriSliderRow(
          icon: Symbols.compress_rounded,
          title: l10n.compression_level,
          subtitle: l10n.compression_info(DeflateLevel.defaultCompression),
          value: compression.toDouble(),
          min: 0,
          max: 9,
          divisions: 9,
          defaultValue: DeflateLevel.defaultCompression.toDouble(),
          onReset: () => ref
              .read(backupCompressionLevelProvider.notifier)
              .set(DeflateLevel.defaultCompression),
          resetTooltip: l10n.reset,
          onChanged: (v) => ref
              .read(backupCompressionLevelProvider.notifier)
              .update(v.round()),
          onChangeEnd: (v) =>
              ref.read(backupCompressionLevelProvider.notifier).set(v.round()),
        ),
      ],
    );
    return Column(children: [group, const SyncBackupsGroup()]);
  }
}

/// What the downloads and caches take, and the ways to clear it.
class StorageSettings extends ConsumerWidget {
  const StorageSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalChapterCacheSize = ref.watch(totalChapterCacheSizeStateProvider);
    final l10n = context.l10n;
    return Column(
      children: [
        ShioriSettingsGroup(
          title: l10n.group_cleanup,
          children: const [LibraryCleanupRows()],
        ),
        ShioriSettingsGroup(
          children: [
            ShioriSettingRow(
              icon: Symbols.folder_zip_rounded,
              title: l10n.downloads,
              subtitle: l10n.downloads_by_title_info,
              arrow: true,
              onTap: () async {
                await context.push('/downloadQueue');
                ref.invalidate(downloadsSizeProvider);
              },
            ),
            ShioriSettingRow(
              icon: Symbols.cleaning_services_rounded,
              title: l10n.clear_cache,
              value: totalChapterCacheSize,
              // It clears; nothing opens.
              arrow: false,
              onTap: () => ref
                  .read(totalChapterCacheSizeStateProvider.notifier)
                  .clearCache(),
            ),
            ShioriSettingRow(
              icon: Symbols.delete_sweep_rounded,
              title: l10n.delete_all_downloads,
              value: ref.watch(downloadsSizeProvider).asData?.value,
              arrow: false,
              destructive: true,
              onTap: () async {
                final confirmed = await showShioriConfirm(
                  context,
                  title: l10n.delete_all_downloads,
                  message: l10n.delete_all_downloads_message,
                  confirmLabel: l10n.delete,
                  destructive: true,
                );
                if (!confirmed) return;
                await deleteAllDownloads();
                ref.invalidate(downloadsSizeProvider);
                botToast(l10n.downloads_deleted, second: 2);
              },
            ),
          ],
        ),
      ],
    );
  }
}

List<String> _getBackupFrequencyList(BuildContext context) {
  final l10n = l10nLocalizations(context)!;
  return [
    l10n.off,
    l10n.every_6_hours,
    l10n.every_12_hours,
    l10n.daily,
    l10n.every_2_days,
    l10n.weekly,
  ];
}
