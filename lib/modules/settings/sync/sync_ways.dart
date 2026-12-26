import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The ways to sync: with one's devices, or through a storage of one's own.
class SyncWays extends ConsumerWidget {
  const SyncWays({super.key, this.onPicked});

  /// Opens a way's page; by itself where not given.
  final void Function(String route)? onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    void open(String route) =>
        onPicked == null ? context.push(route) : onPicked!(route);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ShioriSettingsGroup(
          title: l10n.sync_between_devices,
          children: [
            ShioriSettingRow(
              icon: Symbols.qr_code_scanner_rounded,
              title: l10n.sync_pair_with,
              subtitle: l10n.sync_pair_with_summary,
              arrow: true,
              onTap: () => open('/devicePair'),
            ),
            ShioriSettingRow(
              icon: Symbols.devices_rounded,
              title: l10n.sync_let_others(deviceWord(context)),
              subtitle: l10n.sync_let_others_summary,
              arrow: true,
              onTap: () => open('/deviceHost'),
            ),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.sync_through_storage,
          children: [
            if (ref.watch(googleClientProvider) != null)
              ShioriSettingRow(
                icon: Symbols.cloud_rounded,
                title: 'Google Drive',
                subtitle: l10n.drive_summary,
                arrow: true,
                onTap: () => open('/drive'),
              ),
            ShioriSettingRow(
              icon: Symbols.dns_rounded,
              title: 'WebDAV',
              subtitle: l10n.webdav_summary,
              arrow: true,
              onTap: () => open('/webdav'),
            ),
          ],
        ),
      ],
    );
  }
}
