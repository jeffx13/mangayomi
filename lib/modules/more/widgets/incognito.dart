import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/general_state_provider.dart';

/// Turns Incognito on or off, and Discord's presence with it where the
/// settings have it hidden in Incognito.
void setIncognito(ProviderContainer container, bool value) {
  container.read(incognitoModeStateProvider.notifier).setIncognitoMode(value);
  if (!container.read(hideDiscordRpcInIncognitoStateProvider)) return;
  if (value) {
    discordRpc?.disconnect();
  } else {
    discordRpc?.connect(container);
  }
}
