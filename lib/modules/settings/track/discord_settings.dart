import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/general_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/discord_rpc.dart';

/// What Discord shows of the reading and watching, on desktop.
class DiscordSettings extends ConsumerWidget {
  const DiscordSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final enableDiscordRpc = ref.watch(enableDiscordRpcStateProvider);
    final hideDiscordRpcInIncognito = ref.watch(
      hideDiscordRpcInIncognitoStateProvider,
    );
    final rpcShowReadingWatchingProgress = ref.watch(
      rpcShowReadingWatchingProgressStateProvider,
    );
    final rpcShowTitleState = ref.watch(rpcShowTitleStateProvider);
    final rpcShowCoverImage = ref.watch(rpcShowCoverImageStateProvider);
    return ShioriSettingsGroup(
      title: l10n.group_discord,
      children: [
        ShioriSwitchRow(
          title: l10n.enable_discord_rpc,
          value: enableDiscordRpc,
          onChanged: (value) {
            ref.read(enableDiscordRpcStateProvider.notifier).set(value);
            if (value) {
              discordRpc?.connect(ref);
            } else {
              discordRpc?.disconnect();
            }
          },
        ),
        if (enableDiscordRpc) ...[
          ShioriSwitchRow(
            title: l10n.hide_discord_rpc_incognito,
            value: hideDiscordRpcInIncognito,
            onChanged: (v) => ref
                .read(hideDiscordRpcInIncognitoStateProvider.notifier)
                .set(v),
          ),
          ShioriSwitchRow(
            title: l10n.rpc_show_reading_watching_progress,
            value: rpcShowReadingWatchingProgress,
            onChanged: (v) => ref
                .read(rpcShowReadingWatchingProgressStateProvider.notifier)
                .set(v),
          ),
          ShioriSwitchRow(
            title: l10n.rpc_show_title,
            value: rpcShowTitleState,
            onChanged: (v) =>
                ref.read(rpcShowTitleStateProvider.notifier).set(v),
          ),
          ShioriSwitchRow(
            title: l10n.rpc_show_cover_image,
            value: rpcShowCoverImage,
            onChanged: (v) =>
                ref.read(rpcShowCoverImageStateProvider.notifier).set(v),
          ),
        ],
      ],
    );
  }
}
