import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/sync_progress_provider.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';
import 'package:mangayomi/services/sync/storage/storage_sync.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The devices whose files lie in the storage, each but this one with a
/// button to take its files out.
Future<void> showStorageDevices(BuildContext context) => showShioriSheet<void>(
  context,
  title: context.l10n.sync_devices,
  builder: (_) => const StorageDeviceList(),
);

class StorageDeviceList extends ConsumerWidget {
  const StorageDeviceList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final devices = ref.watch(storageDevicesProvider);
    final busy = ref.watch(syncProgressProvider(syncId: 1)).active;
    return devices.when(
      skipLoadingOnReload: true,
      loading: () => const Padding(
        padding: EdgeInsets.all(ShioriSpace.s32),
        child: ShioriLoading(),
      ),
      error: (error, _) => ErrorState(
        message: _words(context, error),
        compact: true,
        onRetry: () => ref.invalidate(storageDevicesProvider),
      ),
      data: (found) => found.isEmpty
          ? ShioriEmptyState(
              mood: ShioriMood.smiling,
              title: l10n.storage_devices_none,
              compact: true,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final device in found)
                  _row(context, ref, device, busy: busy),
              ],
            ),
    );
  }

  String _words(BuildContext context, Object error) => switch (error) {
    SyncHostUnreachable() => context.l10n.storage_away,
    StorageRefused() => storageProblemText(context.l10n, error.problem.name),
    _ => errorToastMessage(error, maxLength: 120),
  };

  Widget _row(
    BuildContext context,
    WidgetRef ref,
    StorageDevice device, {
    required bool busy,
  }) {
    final l10n = context.l10n;
    final name = device.name.isEmpty
        ? l10n.storage_device_unnamed
        : device.name;
    final at = device.lastSync?.millisecondsSinceEpoch;
    return ShioriSettingRow(
      icon: Symbols.smartphone_rounded,
      title: device.isThis ? l10n.sync_backups_this_device(name) : name,
      subtitle: at == null
          ? null
          : l10n.sync_last(dateWithHour('$at', ref: ref, context: context)),
      trailing: device.isThis
          ? null
          : IconButton(
              tooltip: l10n.remove,
              icon: const Icon(Symbols.delete_rounded),
              onPressed: busy
                  ? null
                  : () => _forget(
                      context,
                      ref,
                      device.id,
                      name,
                      named: device.name.isNotEmpty,
                    ),
            ),
    );
  }

  Future<void> _forget(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name, {
    required bool named,
  }) async {
    final l10n = context.l10n;
    final server = ref.read(syncServerProvider(syncId: 1).notifier);
    final confirmed = await showShioriConfirm(
      context,
      title: named
          ? l10n.device_sync_forget_title(name)
          : l10n.storage_forget_unnamed,
      message: l10n.storage_forget_message,
      confirmLabel: l10n.remove,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await server.forgetStorageDevice(id);
    } catch (error, stack) {
      toastError(
        error,
        stack: stack,
        source: 'sync',
        message: context.mounted ? _words(context, error) : null,
      );
    }
    if (context.mounted) ref.invalidate(storageDevicesProvider);
  }
}
