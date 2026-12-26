import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:shiori/shiori.dart';

/// [active] marks a state that is on: in the library, tracked.
class DetailHeaderAction extends StatelessWidget {
  const DetailHeaderAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.onLongPress,
    this.active = false,
    this.figure,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  final VoidCallback? onLongPress;
  final bool active;

  /// In the icon's place: a count.
  final String? figure;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final color = active ? tokens.color.accentInk : tokens.color.fgMuted;
    return InkWell(
      onTap: onPressed,
      onLongPress: onLongPress == null
          ? null
          : () {
              // InkWell buzzes for a long press on Android only.
              if (defaultTargetPlatform == TargetPlatform.iOS) {
                selectionHaptic();
              }
              onLongPress!();
            },
      onSecondaryTap: onLongPress,
      borderRadius: BorderRadius.circular(ShioriShape.card),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: tokens.density.minTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ShioriSpace.s4,
            vertical: ShioriSpace.s8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: ShioriSpace.s4,
            children: [
              if (figure case final figure?)
                SizedBox(
                  height: tokens.scaled(22),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      figure,
                      textScaler: TextScaler.noScaling,
                      style: tokens.text.row.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                )
              else
                Icon(
                  icon,
                  fill: active ? 1 : 0,
                  size: tokens.scaled(22),
                  color: color,
                ),
              // A column holds its longest word up to about this size.
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: WholeText(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: tokens.text.meta.copyWith(
                    color: active ? tokens.color.fg : color,
                    fontWeight: active ? FontWeight.w700 : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
