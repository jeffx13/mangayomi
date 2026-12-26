import 'dart:ui' show ColorFilter, ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// Whether [ShioriGlass] may be translucent: not where the person asked for
/// less transparency or more contrast, nor on a device that can't keep up.
class ShioriGlassScope extends InheritedWidget {
  const ShioriGlassScope({
    super.key,
    required this.clear,
    required super.child,
  });

  final bool clear;

  static bool of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<ShioriGlassScope>();
    return (scope?.clear ?? true) &&
        !(MediaQuery.maybeHighContrastOf(context) ?? false);
  }

  @override
  bool updateShouldNotify(ShioriGlassScope oldWidget) =>
      oldWidget.clear != clear;
}

/// Blurs what lies under it anew every frame, so for small surfaces only; solid
/// where [ShioriGlassScope] says no.
class ShioriGlass extends StatefulWidget {
  const ShioriGlass({
    super.key,
    required this.child,
    this.radius = ShioriShape.sheet,
    this.ground,
    this.opacity = 1,
    this.overWebView = false,
  });

  final Widget child;
  final double radius;

  /// The color of the glass, for a surface over a picture that has its own;
  /// else the theme's.
  final Color? ground;

  /// How much of it is there while it comes and goes. An [Opacity] around it
  /// would hide the page from the blur.
  final double opacity;

  /// Over a web view iOS can blur, but not deepen the colors.
  final bool overWebView;

  /// How many blur what is under them now, for whoever judges what they cost.
  static int blurring = 0;

  /// The least of [ground] that keeps [ShioriColors.fg] legible at 4.5:1 and
  /// an icon in [ShioriColors.fgMuted] at 3:1 over any page.
  static const lightTint = 0.64, darkTint = 0.76;

  @override
  State<ShioriGlass> createState() => _ShioriGlassState();
}

class _ShioriGlassState extends State<ShioriGlass> {
  static const _blur = 20.0;

  /// More color than the blur leaves, as glass has it.
  static const _deepen = ColorFilter.matrix(<double>[
    1.39, -0.36, -0.04, 0, 0, //
    -0.11, 1.14, -0.04, 0, 0, //
    -0.11, -0.36, 1.46, 0, 0, //
    0, 0, 0, 1, 0, //
  ]);

  bool _blurs = false;

  void _count(bool blurs) {
    if (blurs == _blurs) return;
    _blurs = blurs;
    ShioriGlass.blurring += blurs ? 1 : -1;
  }

  @override
  void dispose() {
    _count(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ShioriGlass(:ground, :opacity, :child) = widget;
    final clear = ShioriGlassScope.of(context);
    // Tickers rest where another page covers this one.
    _count(clear && opacity > 0 && TickerMode.valuesOf(context).enabled);
    if (opacity <= 0) return const SizedBox.shrink();
    final c = context.shiori.color;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final color = ground ?? (dark ? c.ink1 : c.ink0);
    final shape = BorderRadius.circular(widget.radius);
    final tint = clear
        ? (dark ? ShioriGlass.darkTint : ShioriGlass.lightTint)
        : 1.0;
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: tint * opacity),
        borderRadius: shape,
        border: Border.all(
          color: const Color(0xFFFFFFFF)
              .withValues(alpha: (dark ? 0.1 : 0.5) * opacity),
        ),
      ),
      // Always there, or what it holds is built anew, and loses the focus, as
      // the glass arrives.
      child: Opacity(opacity: opacity, child: child),
    );
    if (clear) {
      final blur = ImageFilter.blur(
        sigmaX: _blur * opacity,
        sigmaY: _blur * opacity,
      );
      surface = BackdropFilter.grouped(
        filter: widget.overWebView
            ? blur
            : ImageFilter.compose(outer: _deepen, inner: blur),
        child: surface,
      );
    }
    surface = ClipRRect(borderRadius: shape, child: surface);
    return DecoratedBox(
      // Outside the clip, which would cut it off.
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: ShioriScrim.shadow.withValues(
              alpha: (dark ? 0.34 : 0.16) * opacity,
            ),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: surface,
    );
  }
}
