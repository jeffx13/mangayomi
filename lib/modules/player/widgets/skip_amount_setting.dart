import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:shiori/shiori.dart';

/// How far a skip can be set to go.
const skipAmounts = [5, 10, 15, 20, 30, 45, 60];

/// The same as a section of the player's settings.
class SkipAmountSection extends ConsumerWidget {
  const SkipAmountSection({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(defaultDoubleTapToSkipLengthStateProvider);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final s in skipAmounts)
          SettingsOptionRow(
            label: context.l10n.seconds_short(s),
            selected: s == current,
            onTap: () {
              ref
                  .read(defaultDoubleTapToSkipLengthStateProvider.notifier)
                  .set(s);
              onDone();
            },
          ),
      ],
    );
  }
}

/// The row for how far a skip goes: the player's buttons and double tap, the
/// lock screen's buttons and read aloud's.
class SkipAmountSetting extends ConsumerWidget {
  const SkipAmountSetting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final seconds = ref.watch(defaultDoubleTapToSkipLengthStateProvider);
    return ShioriValueRow<int>(
      title: l10n.skip_back_forward_by,
      description: l10n.skip_back_forward_by_info,
      value: seconds,
      // One kept from an older list stays until another is picked.
      unknownLabel: l10n.seconds_short(seconds),
      options: [
        for (final s in skipAmounts) ShioriChoice(s, l10n.seconds_short(s)),
      ],
      onChanged: (v) =>
          ref.read(defaultDoubleTapToSkipLengthStateProvider.notifier).set(v),
    );
  }
}
