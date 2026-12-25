import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Pills on a TV: a d-pad doesn't reach a SegmentedButton's segments reliably.
class OnboardingChoiceRow<T> extends StatelessWidget {
  const OnboardingChoiceRow({
    super.key,
    required this.values,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final List<T> values;
  final String Function(T) label;
  final bool Function(T) isSelected;
  final void Function(T)? onTap;

  @override
  Widget build(BuildContext context) {
    if (isTv) {
      return Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final value in values)
            TvPill(
              label: label(value),
              selected: isSelected(value),
              onTap: () => onTap?.call(value),
            ),
        ],
      );
    }
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final value in values)
          FilterChip(
            label: Text(label(value)),
            selected: isSelected(value),
            // A tick would change each chip's width, and the row would jump.
            showCheckmark: false,
            labelStyle: TextStyle(
              color: context.shiori.color.fg,
              fontWeight: isSelected(value) ? FontWeight.w700 : null,
            ),
            onSelected: onTap == null ? null : (_) => onTap!(value),
          ),
      ],
    );
  }
}

/// Where the user is in the flow. A TV has one step fewer.
class OnboardingStepDots extends StatelessWidget {
  const OnboardingStepDots({
    super.key,
    required this.steps,
    required this.current,
    required this.duration,
  });

  final int steps;
  final int current;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < steps; i++)
          AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: ShioriSpace.s4),
            height: 6,
            // The one you are on is a bar, the rest are dots, so it reads at a
            // glance without colour having to carry it alone.
            width: i == current ? 20 : 6,
            decoration: BoxDecoration(
              color: i == current
                  ? scheme.primary
                  : scheme.onSurfaceVariant.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(ShioriShape.badge),
            ),
          ),
      ],
    );
  }
}

/// The ways in for someone with a library already: a backup, or another
/// device.
class OnboardingRestore extends StatelessWidget {
  const OnboardingRestore({
    super.key,
    required this.onRestore,
    required this.onPair,
  });

  final VoidCallback? onRestore;
  final VoidCallback? onPair;

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.onboarding_coming_from,
          textAlign: TextAlign.center,
          style: context.shiori.caption,
        ),
        const SizedBox(height: ShioriSpace.s8),
        ShioriButton.secondary(
          expand: true,
          onPressed: onRestore,
          icon: Symbols.restore_rounded,
          label: l10n.onboarding_restore,
          maxLines: 2,
        ),
        const SizedBox(height: ShioriSpace.s8),
        ShioriButton.secondary(
          expand: true,
          onPressed: onPair,
          icon: Symbols.qr_code_scanner_rounded,
          label: l10n.onboarding_pair,
          maxLines: 2,
        ),
      ],
    );
  }
}

class OnboardingAddedRepo extends StatelessWidget {
  const OnboardingAddedRepo({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Symbols.check_circle_rounded,
          size: 18,
          color: context.shiori.color.fgMuted,
        ),
        const SizedBox(width: ShioriSpace.s8),
        Flexible(
          child: Text(
            name,
            overflow: TextOverflow.ellipsis,
            style: context.shiori.caption,
          ),
        ),
      ],
    );
  }
}
