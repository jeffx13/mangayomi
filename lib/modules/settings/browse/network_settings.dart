import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/settings/general/providers/doh_provider_notifier.dart';
import 'package:mangayomi/providers/general_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/services/http/cf_proxy_store.dart';
import 'package:mangayomi/services/http/doh/doh_custom_store.dart';
import 'package:mangayomi/services/http/doh/doh_providers.dart';
import 'package:mangayomi/utils/constant.dart';

class NetworkSettings extends ConsumerStatefulWidget {
  const NetworkSettings({super.key});

  @override
  ConsumerState<NetworkSettings> createState() => _NetworkSettingsState();
}

class _NetworkSettingsState extends ConsumerState<NetworkSettings> {
  @override
  void initState() {
    super.initState();
    // Cached app-wide: cleared so that a browser installed since shows.
    ExternalBrowser.refreshAvailable();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final userAgent = ref.watch(userAgentStateProvider);
    final doHState = ref.watch(doHProviderStateProvider);
    final availableProviders = ref.watch(availableDoHProvidersProvider);
    return ShioriSettingsGroup(
      title: l10n.group_network,
      children: [
        ShioriSwitchRow(
          title: l10n.dns_over_https,
          value: doHState.enabled,
          onChanged: (v) =>
              ref.read(doHProviderStateProvider.notifier).setDoHEnabled(v),
        ),
        if (doHState.enabled)
          ShioriSettingRow(
            title: l10n.dns_provider,
            arrow: true,
            value: doHState.providerId == DoHProviders.customId
                ? (DohCustomStore.url.trim().isEmpty
                      ? l10n.custom
                      : '${l10n.custom} · ${DohCustomStore.url.trim()}')
                : (DoHProviders.byId[doHState.providerId ?? 0]?.name ??
                      DoHProviders.cloudflare.name),
            onTap: () => _pickDohProvider(
              // Cloudflare (id 0) when unset, to match the subtitle.
              doHState.providerId ?? 0,
              availableProviders,
            ),
          ),
        ShioriSettingRow(
          title: l10n.default_user_agent,
          value: userAgent,
          onTap: () => _editUserAgent(userAgent),
        ),
        ShioriSettingRow(
          title: l10n.cloudflare_bypass_proxy,
          value: CfProxyStore.url,
          subtitle: CfProxyStore.url.isEmpty
              ? l10n.cloudflare_bypass_proxy_hint
              : null,
          arrow: true,
          onTap: _editCfProxy,
        ),
        // Only Linux can open a named browser; others take the system's.
        if (isLinux)
          ShioriValueRow<String>(
            title: l10n.external_browser,
            value: ExternalBrowser.savedId,
            description: ExternalBrowser.available().isEmpty
                ? l10n.no_browsers_detected
                : null,
            options: [
              ShioriChoice('', l10n.system_default),
              for (final browser in ExternalBrowser.available())
                ShioriChoice(browser.id, browser.name),
            ],
            onChanged: (id) {
              ExternalBrowser.save(id);
              setState(() {});
            },
          ),
      ],
    );
  }

  Future<void> _pickDohProvider(
    int current,
    List<DoHProvider> providers,
  ) async {
    final picked = await showShioriChoice<int>(
      context,
      title: context.l10n.dns_provider,
      selected: current,
      options: [
        for (final provider in providers)
          ShioriChoice(provider.id, provider.name),
        ShioriChoice(DoHProviders.customId, context.l10n.custom),
      ],
    );
    if (picked == null || !mounted) return;
    if (picked == DoHProviders.customId) {
      final url = await showShioriPrompt(
        context,
        title: context.l10n.custom_doh_url,
        message: context.l10n.custom_doh_url_helper,
        confirmLabel: context.l10n.save,
        initialValue: DohCustomStore.url,
        hint: 'https://example.com/dns-query',
        keyboardType: TextInputType.url,
        paste: true,
        validator: (text) {
          final parsed = Uri.tryParse(text.trim());
          return parsed != null &&
                  parsed.scheme == 'https' &&
                  parsed.host.isNotEmpty
              ? null
              : context.l10n.invalid_url('https://');
        },
      );
      if (url == null) return;
      ref.read(doHProviderStateProvider.notifier).setCustomDoH(url.trim());
    } else {
      ref.read(doHProviderStateProvider.notifier).setDoHProvider(picked);
    }
  }

  Future<void> _editCfProxy() async {
    final url = await showShioriPrompt(
      context,
      title: context.l10n.cloudflare_bypass_proxy,
      message: context.l10n.cloudflare_bypass_proxy_message,
      confirmLabel: context.l10n.save,
      initialValue: CfProxyStore.url,
      hint: 'http://localhost:8191/v1',
      keyboardType: TextInputType.url,
      paste: true,
      allowEmpty: true,
      validator: (text) {
        final t = text.trim();
        return t.isEmpty || t.startsWith('http://') || t.startsWith('https://')
            ? null
            : context.l10n.invalid_url('http(s)://');
      },
    );
    if (url == null) return;
    CfProxyStore.setUrl(url.trim());
    if (mounted) setState(() {});
  }

  Future<void> _editUserAgent(String current) async {
    final ua = await showShioriPrompt(
      context,
      title: context.l10n.default_user_agent,
      confirmLabel: context.l10n.save,
      message: context.l10n.user_agent_reset_hint,
      initialValue: current,
      hint: defaultUserAgent,
      maxLines: 3,
      allowEmpty: true,
    );
    if (ua == null) return;
    // Empty resets it to the default.
    ref
        .read(userAgentStateProvider.notifier)
        .set(ua.trim().isEmpty ? defaultUserAgent : ua.trim());
  }
}
