import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/android_proxy_address.dart';

/// Asks for the Android proxy's address; an empty one unsets it.
Future<void> showAndroidProxyServerDialog(
  BuildContext context, {
  required String proxyServer,
  required ValueChanged<String> onConfirm,
}) async {
  final l10n = context.l10n;
  final server = await showShioriPrompt(
    context,
    title: l10n.android_proxy_server,
    confirmLabel: l10n.dialog_confirm,
    initialValue: proxyServer,
    hint: l10n.proxy_server_ip_hint,
    keyboardType: TextInputType.url,
    allowEmpty: true,
    validator: (text) =>
        isValidAndroidProxyAddress(text) ? null : l10n.invalid_url_format,
  );
  if (server != null) onConfirm(server);
}
