// What both storages' pages do around their own sign-in.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/join_host.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/services/sync_host/sync_host_controller.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Takes [kind] at [address] as what this device syncs with. The same storage
/// again, signed in anew say, keeps its place.
Future<void> useStorage(WidgetRef ref, String kind, String address) async {
  final prefs = ref.read(synchingProvider(syncId: 1));
  if (prefs.storage == kind && prefs.server == address) {
    ref.invalidate(syncStorageProvider);
    return;
  }
  final synching = ref.read(synchingProvider(syncId: 1).notifier);
  // A sync with what was before would note its place over the new one's start.
  await ref.read(syncServerProvider(syncId: 1).notifier).alone(() async {
    await (await ref.read(syncStorageStoreProvider.future)).clear();
    await synching.useStorage(kind, address);
  });
  ref.invalidate(syncStorageProvider);
}

/// Runs [connect], which changes nothing unless the storage works, then the
/// first sync, and leaves the page. Another way of syncing is asked about
/// first. [onError] gets what is wrong, in words.
Future<void> connectStorage(
  BuildContext context,
  WidgetRef ref, {
  required Future<void> Function(Future<void> Function()? onWorks) connect,
  required ValueChanged<bool> onBusy,
  required ValueChanged<String?> onError,
}) async {
  final l10n = context.l10n;
  final prefs = ref.read(synchingProvider(syncId: 1));
  final hosting = prefs.hostEnabled;
  if (hosting) {
    final stop = await showShioriConfirm(
      context,
      title: l10n.device_sync_stop_host_title,
      message: l10n.device_sync_stop_host_message,
      confirmLabel: l10n.stop_hosting,
      destructive: true,
    );
    if (!stop || !context.mounted) return;
  } else if (prefs.isConnected && prefs.storage == null) {
    if (!await confirmSyncTargetChange(context, prefs) || !context.mounted) {
      return;
    }
  }
  final host = ref.read(syncHostControllerProvider.notifier);
  final synching = ref.read(synchingProvider(syncId: 1).notifier);
  onBusy(true);
  onError(null);
  try {
    await connect(
      hosting
          ? () async {
              await host.stop();
              await synching.setHostEnabled(false);
            }
          : null,
    );
    if (!context.mounted) return;
    await firstSync(context, ref, l10n);
    if (context.mounted) context.pop();
  } catch (error, stack) {
    if (error is! SyncHostUnreachable && error is! StorageRefused) {
      recordError(error, stack: stack, source: 'sync');
    }
    if (!context.mounted) return;
    onError(switch (error) {
      SyncHostUnreachable() =>
        '${l10n.storage_away}. ${l10n.storage_away_help}',
      StorageRefused() => storageProblemText(l10n, error.problem.name),
      _ => errorToastMessage(error, maxLength: 160),
    });
  } finally {
    if (context.mounted) onBusy(false);
  }
}
