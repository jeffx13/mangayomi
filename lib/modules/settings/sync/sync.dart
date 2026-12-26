import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/repositories/sync_preference_repository.dart';
import 'package:mangayomi/modules/settings/sync/providers/sync_connection_status_provider.dart';
import 'package:mangayomi/providers/sync_progress_provider.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/sync_host/sync_host_controller.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/storage_books.dart';
import 'package:mangayomi/modules/settings/sync/storage_devices.dart';
import 'package:mangayomi/modules/settings/sync/sync_ways.dart';
import 'package:mangayomi/modules/settings/sync/sync_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/sync/storage/book_files.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The Sync tab: how it stands and the one button, then the rest. Without
/// anything to sync with, only the ways to set it up.
class SyncSettings extends ConsumerStatefulWidget {
  const SyncSettings({super.key});

  @override
  ConsumerState<SyncSettings> createState() => _SyncSettingsState();
}

class _SyncSettingsState extends ConsumerState<SyncSettings> {
  @override
  void initState() {
    super.initState();
    // The names beside Devices, where this device hosts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(synchingProvider(syncId: 1)).hostEnabled) {
        ref.read(syncHostControllerProvider.notifier).loadDevices();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return StreamBuilder(
      stream: syncPreferenceRepository.watchAllWithSyncId(),
      builder: (context, snapshot) {
        final SyncPreference prefs =
            snapshot.data?.firstOrNull ?? ref.read(synchingProvider(syncId: 1));
        if (!prefs.isConnected) return const SyncWays();
        final status = ref.watch(syncConnectionStateProvider(syncId: 1));
        final progress = ref.watch(syncProgressProvider(syncId: 1));
        final state = SyncState.of(prefs, status, syncing: progress.active);
        final ownHost = prefs.server == SyncPreference.thisDeviceHost;
        final storage = prefs.storage != null;
        final names = storage
            ? ref.watch(storageNamesProvider).asData?.value ?? const <String>[]
            : const <String>[];
        final devices = ownHost
            ? ref.watch(syncHostControllerProvider.select((s) => s.devices))
            : const [];
        final frequencies = [
          ShioriChoice(0, l10n.sync_auto_off),
          ShioriChoice(300, l10n.sync_auto_5_minutes),
          ShioriChoice(600, l10n.sync_auto_10_minutes),
          ShioriChoice(1800, l10n.sync_auto_30_minutes),
          ShioriChoice(3600, l10n.sync_auto_1_hour),
          ShioriChoice(10800, l10n.sync_auto_3_hours),
          ShioriChoice(21600, l10n.sync_auto_6_hours),
          ShioriChoice(43200, l10n.sync_auto_12_hours),
        ];
        final word = deviceWord(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SyncStateHead(
              state: state,
              prefs: prefs,
              progress: progress,
              onCheck: () => ref
                  .read(syncConnectionStateProvider(syncId: 1).notifier)
                  .recheck(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
              child: state == SyncState.unpaired
                  ? ShioriButton(
                      label: l10n.sync_pair_anew,
                      icon: Symbols.link_rounded,
                      expand: true,
                      onPressed: () => context.push('/deviceSync'),
                    )
                  : ShioriButton(
                      label: l10n.sync_button_sync,
                      icon: Symbols.sync_rounded,
                      expand: true,
                      onPressed: progress.active
                          ? null
                          : () => ref
                                .read(syncServerProvider(syncId: 1).notifier)
                                .startSync(l10n, false),
                    ),
            ),
            const SizedBox(height: ShioriSpace.s16),
            ShioriSwitchRow(
              title: l10n.sync_on,
              subtitle: l10n.sync_when_info,
              value: prefs.syncOn,
              onChanged: (value) => ref
                  .read(synchingProvider(syncId: 1).notifier)
                  .setSyncOn(value),
            ),
            if (storage) ...[
              ShioriSettingRow(
                title: l10n.books_too,
                subtitle: booksSummary(l10n, ref.watch(bookFilesProvider)),
                trailing: Switch(
                  value: prefs.booksToo == true,
                  onChanged: (value) => _booksToo(value, progress.active),
                ),
                onTap: () => context.push('/syncBooks'),
              ),
              ShioriSwitchRow(
                title: l10n.books_wifi_only,
                value: prefs.booksWifiOnly != false,
                onChanged: prefs.booksToo != true
                    ? null
                    : (value) => ref
                          .read(synchingProvider(syncId: 1).notifier)
                          .setBooksWifiOnly(value),
              ),
              ShioriSettingRow(
                title: prefs.storage == SyncPreference.googleDrive
                    ? l10n.drive_sign_in_again
                    : l10n.webdav_change,
                arrow: true,
                onTap: () => context.push(
                  prefs.storage == SyncPreference.googleDrive
                      ? '/drive'
                      : '/webdav',
                ),
              ),
            ],
            ShioriValueRow<int>(
              title: l10n.sync_auto,
              value: prefs.autoSyncFrequency,
              options: frequencies,
              onChanged: !prefs.syncOn
                  ? null
                  : (v) => ref
                        .read(synchingProvider(syncId: 1).notifier)
                        .setAutoSyncFrequency(v),
            ),
            ShioriSettingRow(
              title: l10n.sync_devices,
              value: storage
                  ? names.join(', ')
                  : ownHost
                  ? devices.isEmpty
                        ? l10n.device_sync_no_paired
                        : devices.map((d) => d.name).join(', ')
                  : prefs.hostName ?? hostAddressOf(prefs),
              arrow: true,
              onTap: () => storage
                  ? showStorageDevices(context)
                  : context.push('/deviceSync'),
            ),
            ShioriSettingsGroup(
              title: l10n.sync_once,
              children: [
                ShioriSettingRow(
                  icon: Symbols.upload_rounded,
                  title: l10n.sync_button_upload,
                  subtitle: storage
                      ? l10n.sync_upload_storage_what(word)
                      : l10n.sync_upload_what(word),
                  enabled: !progress.active,
                  onTap: () => _confirmOneWay(true, storage: storage),
                ),
                ShioriSettingRow(
                  icon: Symbols.download_rounded,
                  title: l10n.sync_button_download,
                  subtitle: storage
                      ? l10n.sync_download_storage_what(word)
                      : l10n.sync_download_what(word),
                  enabled: !progress.active,
                  onTap: () => _confirmOneWay(false, storage: storage),
                ),
              ],
            ),
            ShioriSettingRow(
              title: l10n.sync_other_way,
              arrow: true,
              onTap: _otherWay,
            ),
            if (storage)
              ShioriSettingRow(
                title: l10n.stop_syncing,
                destructive: true,
                onTap: _stop,
              ),
          ],
        );
      },
    );
  }

  /// Turned on, the books go up now rather than with the next sync.
  Future<void> _booksToo(bool value, bool syncing) async {
    final l10n = context.l10n;
    final server = ref.read(syncServerProvider(syncId: 1).notifier);
    await ref.read(synchingProvider(syncId: 1).notifier).setBooksToo(value);
    if (value && !syncing) unawaited(server.startSync(l10n, false));
  }

  /// The other ways, as before anything was set up: taking one replaces
  /// this one.
  Future<void> _otherWay() => showShioriSheet<void>(
    context,
    title: context.l10n.sync_other_way,
    builder: (sheet) => SyncWays(
      onPicked: (route) {
        Navigator.pop(sheet);
        context.push(route);
      },
    ),
  );

  Future<void> _stop() async {
    final l10n = context.l10n;
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.stop_syncing,
      message: l10n.sync_stop_storage_message,
      confirmLabel: l10n.stop_syncing,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(synchingProvider(syncId: 1).notifier).leaveHost();
  }

  /// Upload or download replaces one side with the other: asks first.
  Future<void> _confirmOneWay(bool isUpload, {required bool storage}) async {
    final l10n = context.l10n;
    final confirmed = await showShioriConfirm(
      context,
      title: isUpload ? l10n.sync_button_upload : l10n.sync_button_download,
      message: switch ((isUpload, storage)) {
        (true, true) => l10n.sync_upload_storage_info,
        (true, false) => l10n.sync_button_upload_info,
        (false, true) => l10n.sync_download_storage_info,
        (false, false) => l10n.sync_button_download_info,
      },
      confirmLabel: isUpload ? l10n.upload : l10n.download,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    ref
        .read(syncServerProvider(syncId: 1).notifier)
        .startSync(l10n, false, upload: isUpload, download: !isUpload);
  }
}
