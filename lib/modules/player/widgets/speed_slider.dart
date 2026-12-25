import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/speed_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A speed as a row, by the steps and between the ends set for them all.
class SpeedSlider extends ConsumerWidget {
  const SpeedSlider({
    super.key,
    this.title,
    required this.speed,
    required this.onSelect,
    this.usual,
  });

  final String? title;
  final double speed;
  final ValueChanged<double> onSelect;

  /// Offers a way back to it.
  final double? usual;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scale = ref.watch(speedScaleStateProvider);
    return ShioriSliderRow(
      title: title ?? context.l10n.speed,
      value: speed.clamp(scale.slowest, scale.fastest),
      min: scale.slowest,
      max: scale.fastest,
      divisions: ((scale.fastest - scale.slowest) / scale.step).round(),
      saveOnEnd: true,
      stepTooltips: isTv
          ? null
          : (context.l10n.decrease, context.l10n.increase),
      valueLabel: speedText,
      defaultValue: usual,
      onReset: usual == null ? null : () => onSelect(usual!),
      resetTooltip: context.l10n.reset,
      onChanged: (v) => onSelect(scale.nearest(v)),
    );
  }
}
