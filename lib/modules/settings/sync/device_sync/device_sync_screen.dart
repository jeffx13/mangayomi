import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/unified_restore.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/join_host.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/pairing_invite_dialog.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/sync_host/sync_host_controller.dart';
import 'package:mangayomi/services/sync_host/sync_host_providers.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/memory_probe.dart' show formatBytes;
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// One half of the page of syncing between devices.
enum DeviceSyncPart { join, host }

/// Sync without a server: host it on this device, or join the device that
/// does.
class DeviceSyncScreen extends ConsumerStatefulWidget {
  const DeviceSyncScreen({super.key, this.part});

  /// The half shown, or all of it.
  final DeviceSyncPart? part;

  /// A release the server's workflow makes anew from each version;
  /// `releases/latest` is the app's.
  static const serverUrl =
      "https://github.com/$appRepository/releases/tag/sync-server";

  @override
  ConsumerState<DeviceSyncScreen> createState() => _DeviceSyncScreenState();
}

class _DeviceSyncScreenState extends ConsumerState<DeviceSyncScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref.read(syncHostControllerProvider.notifier).loadDevices(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefs = ref.watch(synchingProvider(syncId: 1));
    final host = ref.watch(syncHostControllerProvider);
    final joined = prefs.hostFingerprint != null;
    final backups = ref.watch(keptBackupsProvider).asData?.value ?? const [];
    final hosting = widget.part != DeviceSyncPart.join;
    // Asked to join, it is offered while hosting too: pairing stops that.
    final joining =
        widget.part == DeviceSyncPart.join ||
        widget.part == null && !prefs.hostEnabled;

    final String? hostStatus;
    if (host.takenPort case final taken? when host.running) {
      hostStatus = l10n.device_sync_host_elsewhere('$taken', '${host.port}');
    } else if (host.running) {
      hostStatus = l10n.device_sync_host_running('${host.port}');
    } else if (host.error != null) {
      hostStatus = l10n.device_sync_host_failed(
        errorToastMessage(host.error!, maxLength: 100),
      );
    } else {
      hostStatus = null;
    }

    return Scaffold(
      appBar: AppBar(title: WholeText(l10n.device_sync)),
      body: SingleChildScrollView(
        padding: pageInsets(context),
        child: Column(
          children: [
            if (hosting)
              ShioriSettingsGroup(
                title: l10n.device_sync_host_section,
                footer: l10n.device_sync_host_info,
                children: [
                  ShioriSwitchRow(
                    icon: Symbols.dns_rounded,
                    title: l10n.device_sync_host,
                    subtitle: hostStatus,
                    value: prefs.hostEnabled,
                    onChanged: host.busy
                        ? null
                        : (on) => _setHosting(on, prefs),
                  ),
                  if (host.running)
                    ShioriSettingRow(
                      icon: Symbols.qr_code_2_rounded,
                      title: l10n.device_sync_add_device,
                      onTap: () => showPairingInvite(context, ref),
                    ),
                ],
              ),
            if (hosting && (prefs.hostEnabled || host.devices.isNotEmpty))
              ShioriSettingsGroup(
                title: l10n.device_sync_paired_devices,
                children: [
                  if (host.devices.isEmpty)
                    ShioriSettingRow(
                      icon: Symbols.devices_rounded,
                      title: l10n.device_sync_no_paired,
                      enabled: false,
                    ),
                  for (final device in host.devices) _deviceRow(device),
                ],
              ),
            // Kept until deleted, hosting or not.
            if (hosting && backups.isNotEmpty)
              ShioriSettingsGroup(
                title: l10n.device_sync_backups_section,
                footer: l10n.device_sync_backups_info,
                children: [for (final backup in backups) _backupRow(backup)],
              ),
            if (joining)
              ShioriSettingsGroup(
                title: l10n.device_sync_join_section,
                footer: l10n.device_sync_join_info,
                children: [
                  if (joined) ...[
                    ShioriSettingRow(
                      icon: Symbols.check_circle_rounded,
                      title: syncTargetLabel(context, prefs),
                    ),
                    ShioriSettingRow(
                      icon: Symbols.link_off_rounded,
                      title: l10n.device_sync_leave,
                      destructive: true,
                      onTap: () => _leave(),
                    ),
                  ],
                  if (canScanInvites)
                    ShioriSettingRow(
                      icon: Symbols.qr_code_scanner_rounded,
                      title: l10n.device_sync_scan,
                      onTap: () => scanInvite(context, ref),
                    ),
                  ShioriSettingRow(
                    icon: Symbols.content_paste_rounded,
                    title: l10n.device_sync_paste,
                    onTap: () => pasteInvite(context, ref),
                  ),
                  ShioriSettingRow(
                    icon: Symbols.open_in_new_rounded,
                    title: l10n.get_sync_server,
                    subtitle: DeviceSyncScreen.serverUrl,
                    onTap: _openServerDownload,
                  ),
                ],
              ),
            const SizedBox(height: ShioriSpace.s24),
          ],
        ),
      ),
    );
  }

  Widget _deviceRow(PairedDevice device) {
    final l10n = context.l10n;
    final date = dateFormat(
      '${device.pairedAt}',
      ref: ref,
      context: context,
      useRelativeTimesTamps: false,
    );
    return ShioriSettingRow(
      icon: Symbols.smartphone_rounded,
      title: device.name,
      subtitle:
          '${l10n.device_sync_paired_on(date)} · ${shortFingerprint(device.fingerprint)}',
      trailing: IconButton(
        tooltip: l10n.remove,
        icon: const Icon(Symbols.delete_rounded),
        onPressed: () async {
          final confirmed = await showShioriConfirm(
            context,
            title: l10n.device_sync_forget_title(device.name),
            message: l10n.device_sync_forget_message,
            confirmLabel: l10n.remove,
            destructive: true,
          );
          if (!confirmed) return;
          await ref
              .read(syncHostControllerProvider.notifier)
              .forget(device.fingerprint);
        },
      ),
    );
  }

  Widget _backupRow(KeptBackup backup) {
    final l10n = context.l10n;
    final when = dateWithHour('${backup.madeAt}', ref: ref, context: context);
    return ShioriSettingRow(
      icon: Symbols.folder_zip_rounded,
      title: backup.deviceName,
      subtitle: '$when · ${formatBytes(backup.size)}',
      trailing: Builder(
        builder: (button) => ShioriMenuButton(
          tooltip: MaterialLocalizations.of(button).moreButtonTooltip,
          items: [
            ShioriMenuItem(
              icon: Symbols.settings_backup_restore_rounded,
              label: l10n.restore_here,
              onSelected: () => _restoreKept(backup),
            ),
            ShioriMenuItem(
              icon: Symbols.save_rounded,
              label: l10n.save_as,
              onSelected: () => _saveKept(backup, button),
            ),
            null,
            ShioriMenuItem(
              icon: Symbols.delete_rounded,
              label: l10n.delete,
              destructive: true,
              onSelected: () => _deleteKept(backup, when),
            ),
          ],
        ),
      ),
    );
  }

  Future<File> _keptFile(KeptBackup backup) async =>
      (await ref.read(syncBackupShelfProvider.future)).fileOf(backup);

  Future<void> _restoreKept(KeptBackup backup) async {
    try {
      final file = await _keptFile(backup);
      if (mounted) await restoreBackupFile(context, ref, file.path);
    } catch (error, stack) {
      toastError(error, stack: stack, source: 'sync_host');
    }
  }

  Future<void> _saveKept(KeptBackup backup, BuildContext button) async {
    final box = button.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    try {
      final file = await _keptFile(backup);
      // As a new backup leaves an iPhone: the share sheet has Save to Files.
      if (isIOS) {
        await shareOrCopy(
          ShareParams(files: [XFile(file.path)], sharePositionOrigin: origin),
        );
      } else {
        await FilePicker.saveFile(
          fileName: backup.name,
          bytes: await file.readAsBytes(),
        );
      }
    } catch (error, stack) {
      toastError(error, stack: stack, source: 'sync_host');
    }
  }

  Future<void> _deleteKept(KeptBackup backup, String when) async {
    final l10n = context.l10n;
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.device_sync_backup_delete_title,
      message: l10n.device_sync_backup_delete_message(
        backup.deviceName,
        when,
        deviceWord(context),
      ),
      confirmLabel: l10n.delete,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      final shelf = await ref.read(syncBackupShelfProvider.future);
      await shelf.delete(backup.device, backup.name);
    } catch (error, stack) {
      toastError(error, stack: stack, source: 'sync_host');
    }
    if (mounted) ref.invalidate(keptBackupsProvider);
  }

  Future<void> _setHosting(bool on, SyncPreference prefs) async {
    final l10n = context.l10n;
    final controller = ref.read(syncHostControllerProvider.notifier);
    final synching = ref.read(synchingProvider(syncId: 1).notifier);
    final server = ref.read(syncServerProvider(syncId: 1).notifier);
    if (on) {
      if (prefs.server != SyncPreference.thisDeviceHost &&
          !await confirmSyncTargetChange(context, prefs)) {
        return;
      }
      await controller.start();
      if (!ref.read(syncHostControllerProvider).running) return;
      await synching.setHostEnabled(true);
      if (prefs.server != SyncPreference.thisDeviceHost) {
        await synching.useThisDeviceAsHost();
      }
      await synching.setSyncOn(true);
      // Else the host has nothing to give the first device that pairs.
      await server.startSync(l10n, false);
      return;
    }
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.device_sync_stop_host_title,
      message: l10n.device_sync_stop_host_message,
      confirmLabel: l10n.stop_hosting,
      destructive: true,
    );
    if (!confirmed) return;
    await controller.stop();
    await synching.setHostEnabled(false);
    if (ref.read(synchingProvider(syncId: 1)).server ==
        SyncPreference.thisDeviceHost) {
      await synching.leaveHost();
    }
  }

  Future<void> _openServerDownload() async {
    final l10n = context.l10n;
    const url = DeviceSyncScreen.serverUrl;
    if (!await ExternalBrowser.open(url)) {
      AppLogger.log('Could not launch $url', logLevel: LogLevel.error);
      botToast(l10n.could_not_launch_url(url));
    }
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.device_sync_leave,
      message: l10n.device_sync_leave_message,
      confirmLabel: l10n.stop_syncing,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(synchingProvider(syncId: 1).notifier).leaveHost();
  }
}
