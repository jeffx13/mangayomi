import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/android_proxy_address.dart';
import 'package:shiori/shiori.dart';

/// The address of a server on another device, for Mihon extensions.
class AndroidProxyGroup extends ConsumerWidget {
  const AndroidProxyGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.shiori.color;
    final inUse = ref.watch(androidProxyServerStateProvider);
    // The typed one, also while the local server stands in for it.
    final address =
        settingsRepository.currentOrNull?.androidProxyServer ?? inUse;

    return ShioriSettingsGroup(
      title: l10n.advanced,
      footer: l10n.android_proxy_description,
      children: [
        ShioriSettingRow(
          icon: Symbols.edit_rounded,
          title: l10n.set_proxy_address,
          value: address.isEmpty ? l10n.not_configured : address,
          trailing: Icon(
            address.isNotEmpty
                ? Symbols.check_circle_rounded
                : Symbols.error_rounded,
            fill: 1,
            color: address.isNotEmpty
                ? c.completed.foreground
                : c.offline.foreground,
          ),
          onTap: () => _ask(context, ref, address),
        ),
      ],
    );
  }

  /// Asks for the address; an empty one unsets it.
  Future<void> _ask(BuildContext context, WidgetRef ref, String address) async {
    final l10n = context.l10n;
    final server = await showShioriPrompt(
      context,
      title: l10n.android_proxy_server,
      confirmLabel: l10n.save,
      initialValue: address,
      hint: l10n.proxy_server_ip_hint,
      keyboardType: TextInputType.url,
      paste: true,
      allowEmpty: true,
      validator: (text) =>
          isValidAndroidProxyAddress(text) ? null : l10n.invalid_url_format,
    );
    if (server != null) {
      ref.read(androidProxyServerStateProvider.notifier).set(server);
    }
  }
}
