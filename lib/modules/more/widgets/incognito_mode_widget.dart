import 'package:shiori/shiori.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/general_state_provider.dart';
import 'package:mangayomi/modules/more/widgets/list_tile_widget.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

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

class IncognitoModeWidget extends ConsumerWidget {
  const IncognitoModeWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context);
    final incognitoMode = ref.watch(incognitoModeStateProvider);
    void set(bool value) =>
        setIncognito(ProviderScope.containerOf(context), value);
    return ListTileWidget(
      onTap: () => set(!incognitoMode),
      icon: Symbols.eyeglasses_rounded,
      subtitle: l10n!.incognito_mode_description,
      title: l10n.incognito_mode,
      trailing: Switch(value: incognitoMode, onChanged: set),
    );
  }
}
