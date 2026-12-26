import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Where the shape isn't known, else a skeleton. [inline] is small, for a row's
/// end or a button.
class ShioriLoading extends StatelessWidget {
  const ShioriLoading({super.key, this.label, this.value}) : inline = false;

  const ShioriLoading.inline({super.key, this.value})
    : label = null,
      inline = true;

  final String? label;

  /// Progress from 0 to 1, when known.
  final double? value;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final size = tokens.scaled(inline ? 20 : 32);
    final indicator = SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        value: value,
        strokeWidth: inline ? 2.5 : 3.5,
        strokeCap: StrokeCap.round,
        color: tokens.color.accent,
        backgroundColor: value == null ? null : tokens.color.ink2,
      ),
    );
    if (inline) return indicator;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(ShioriSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: ShioriSpace.s16,
          children: [
            indicator,
            if (label != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  label!,
                  textAlign: TextAlign.center,
                  style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// [value] from 0 to 1, or null while the end is not known.
class ShioriProgressBar extends StatelessWidget {
  const ShioriProgressBar({
    super.key,
    this.value,
    this.height = 6,
    this.color,
    this.raised = false,
  });

  final double? value;
  final double height;
  final Color? color;

  /// On a raised card, which has the track's own color.
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return ClipRRect(
      borderRadius: BorderRadius.circular(ShioriShape.pill),
      child: LinearProgressIndicator(
        value: value?.clamp(0.0, 1.0),
        minHeight: height,
        color: color ?? tokens.color.accent,
        backgroundColor: raised ? tokens.color.ink1 : tokens.color.ink3,
      ),
    );
  }
}
