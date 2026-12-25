import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/repositories/sync_preference_repository.dart';
import 'package:mangayomi/modules/settings/sync/providers/sync_connection_status_provider.dart';
import 'package:mangayomi/providers/sync_progress_provider.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/join_host.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/sync_server.dart';

class SyncSettings extends ConsumerWidget {
  const SyncSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final frequencyChoices = [
      ShioriChoice(0, l10n.sync_auto_off),
      ShioriChoice(300, l10n.sync_auto_5_minutes),
      ShioriChoice(600, l10n.sync_auto_10_minutes),
      ShioriChoice(1800, l10n.sync_auto_30_minutes),
      ShioriChoice(3600, l10n.sync_auto_1_hour),
      ShioriChoice(10800, l10n.sync_auto_3_hours),
      ShioriChoice(21600, l10n.sync_auto_6_hours),
      ShioriChoice(43200, l10n.sync_auto_12_hours),
    ];
    return StreamBuilder(
      stream: syncPreferenceRepository.watchAllWithSyncId(),
      builder: (context, snapshot) {
        final syncPreference = snapshot.data?.firstOrNull ?? SyncPreference();
        final bool isLogged = syncPreference.isConnected;
        final connectionStatus = ref.watch(
          syncConnectionStateProvider(syncId: 1),
        );
        final bool connected =
            connectionStatus == SyncConnectionStatus.connected;
        final progress = ref.watch(syncProgressProvider(syncId: 1));
        final enabled = syncPreference.syncOn && connected && !progress.active;
        return Column(
          children: [
            ShioriSettingsGroup(
              title: l10n.services,
              children: [
                ShioriSettingRow(
                  icon: Symbols.devices_rounded,
                  title: l10n.device_sync,
                  value: isLogged
                      ? syncTargetLabel(context, syncPreference)
                      : null,
                  subtitle: isLogged ? null : l10n.device_sync_summary,
                  arrow: true,
                  onTap: () => context.push('/deviceSync'),
                ),
                if (isLogged)
                  _connectionStatusTile(context, ref, connectionStatus),
              ],
            ),
            ShioriSettingsGroup(
              title: l10n.sync_section_general,
              footer: l10n.sync_when_info,
              children: [
                ShioriSwitchRow(
                  icon: Symbols.sync_rounded,
                  title: l10n.sync_on,
                  value: syncPreference.syncOn,
                  onChanged: !isLogged
                      ? null
                      : (value) => ref
                            .read(synchingProvider(syncId: 1).notifier)
                            .setSyncOn(value),
                ),
                ShioriValueRow<int>(
                  icon: Symbols.schedule_rounded,
                  title: l10n.sync_auto,
                  value: syncPreference.autoSyncFrequency,
                  options: frequencyChoices,
                  onChanged: !syncPreference.syncOn
                      ? null
                      : (v) => ref
                            .read(synchingProvider(syncId: 1).notifier)
                            .setAutoSyncFrequency(v),
                ),
                if (syncPreference.lastSync != null)
                  ShioriSettingRow(
                    icon: Symbols.history_toggle_off_rounded,
                    title: l10n.last_sync,
                    value: dateWithHour(
                      '${syncPreference.lastSync}',
                      ref: ref,
                      context: context,
                    ),
                  ),
                ShioriSettingRow(
                  icon: Symbols.sync_rounded,
                  title: l10n.sync_button_sync,
                  enabled: enabled,
                  onTap: () => ref
                      .read(syncServerProvider(syncId: 1).notifier)
                      .startSync(l10n, false),
                ),
                ShioriSettingRow(
                  icon: Symbols.file_upload_rounded,
                  title: l10n.sync_button_upload,
                  enabled: enabled,
                  onTap: () => _confirmOneWay(context, ref, true),
                ),
                ShioriSettingRow(
                  icon: Symbols.file_download_rounded,
                  title: l10n.sync_button_download,
                  enabled: enabled,
                  onTap: () => _confirmOneWay(context, ref, false),
                ),
              ],
            ),
            if (progress.active)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s16,
                  vertical: ShioriSpace.s8,
                ),
                child: Column(
                  spacing: ShioriSpace.s8,
                  children: [
                    ShioriProgressBar(value: progress.fraction),
                    Text(
                      progress.fraction != null
                          ? l10n.sync_progress_percent(
                              (progress.fraction! * 100).round(),
                            )
                          : l10n.sync_progress_indeterminate,
                      style: context.shiori.caption,
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _connectionStatusTile(
    BuildContext context,
    WidgetRef ref,
    SyncConnectionStatus status,
  ) {
    final l10n = l10nLocalizations(context)!;
    final (icon, color, label) = switch (status) {
      SyncConnectionStatus.notConfigured => (
        Symbols.link_off_rounded,
        context.shiori.color.fgMuted,
        l10n.sync_status_not_configured,
      ),
      SyncConnectionStatus.checking => (
        Symbols.sync_rounded,
        context.shiori.color.fgMuted,
        l10n.sync_status_checking,
      ),
      SyncConnectionStatus.connected => (
        Symbols.check_circle_rounded,
        context.shiori.color.completed.foreground,
        l10n.sync_status_connected,
      ),
      SyncConnectionStatus.unauthorized => (
        Symbols.error_rounded,
        context.shiori.color.error.foreground,
        l10n.sync_status_unauthorized,
      ),
      SyncConnectionStatus.unreachable => (
        Symbols.error_rounded,
        context.shiori.color.offline.foreground,
        l10n.sync_status_unreachable,
      ),
    };
    return ListTile(
      dense: true,
      leading: Icon(icon, color: color, size: 20),
      title: Text(label, style: context.shiori.text.row.copyWith(color: color)),
      trailing: IconButton(
        tooltip: context.l10n.refresh,
        icon: const Icon(Symbols.refresh_rounded, fill: 1, size: 20),
        onPressed: () {
          ref.read(syncConnectionStateProvider(syncId: 1).notifier).recheck();
        },
      ),
    );
  }

  /// Upload or download replaces one side with the other: asks first.
  Future<void> _confirmOneWay(
    BuildContext context,
    WidgetRef ref,
    bool isUpload,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showShioriConfirm(
      context,
      title: isUpload ? l10n.sync_button_upload : l10n.sync_button_download,
      message: isUpload
          ? l10n.sync_button_upload_info
          : l10n.sync_button_download_info,
      confirmLabel: l10n.dialog_confirm,
      destructive: true,
    );
    if (!confirmed) return;
    ref
        .read(syncServerProvider(syncId: 1).notifier)
        .startSync(l10n, false, upload: isUpload, download: !isUpload);
  }
}
