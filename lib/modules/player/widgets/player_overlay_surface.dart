import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Dark with white on it over any video: a theme surface turns white over
/// the picture in the light theme.
class PlayerOverlaySurface extends StatelessWidget {
  const PlayerOverlaySurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: ShioriSpace.s12,
      vertical: ShioriSpace.s4,
    ),
    this.radius = ShioriShape.pill,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ShioriScrim.underText,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: IconTheme.merge(
        data: const IconThemeData(color: Colors.white),
        child: DefaultTextStyle.merge(
          style: tokens.text.row.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// The video waiting on its stream: the readers' ring for a page on its way,
/// in the accent, rather than Material's own in white.
class PlayerBuffering extends StatelessWidget {
  const PlayerBuffering({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return SizedBox.square(
      dimension: tokens.scaled(36),
      child: CircularProgressIndicator(
        strokeWidth: 3.5,
        strokeCap: StrokeCap.round,
        color: tokens.color.accent,
      ),
    );
  }
}

/// The darkening behind the controls at the top of the video.
class PlayerTopScrim extends StatelessWidget {
  const PlayerTopScrim({super.key});

  @override
  Widget build(BuildContext context) {
    final scrim = Theme.of(context).colorScheme.scrim;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            scrim.withValues(alpha: 0.75),
            scrim.withValues(alpha: 0.35),
            Colors.transparent,
          ],
          stops: const [0.0, 0.65, 1.0],
        ),
      ),
    );
  }
}

/// [PlayerBuffering] in the middle of the video, between the two bars, while
/// [shown].
class PlayerBufferingLayer extends StatelessWidget {
  const PlayerBufferingLayer({
    super.key,
    required this.shown,
    required this.fade,
    this.padding = EdgeInsets.zero,
  });

  final bool shown;
  final Duration fade;
  final EdgeInsets padding;

  static const _bar = SizedBox(height: 100);

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Padding(
      padding: padding,
      child: Column(
        children: [
          _bar,
          Expanded(
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: shown ? 1.0 : 0.0),
                duration: fade,
                // Not built while unseen: the ring would spin on.
                builder: (context, value, child) => value > 0.0
                    ? Opacity(opacity: value, child: child)
                    : const SizedBox.shrink(),
                child: const PlayerBuffering(),
              ),
            ),
          ),
          _bar,
        ],
      ),
    ),
  );
}
