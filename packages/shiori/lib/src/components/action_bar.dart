import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../alphas.dart';
import '../tokens.dart';
import 'edge_fade.dart';
import 'menu.dart';

/// One button of a [ShioriActionBar].
class ShioriBarAction {
  const ShioriBarAction({
    required this.id,
    required this.icon,
    required this.label,
    this.value,
    this.on,
    this.onPressed,
    this.onHold,
    this.tooltip,
  });

  /// What the button is, for whoever keeps which buttons a bar holds.
  final String id;

  /// An [Icon] or a glyph that follows the [IconTheme] as one does.
  final Widget icon;

  /// The short name under the icon.
  final String label;

  /// Stands in the icon's place: "+85", "1.25×".
  final String? value;

  /// Whether a switch is on; null for a button that is no switch.
  final bool? on;
  final VoidCallback? onPressed;

  /// A hold or a right click on this button alone, in place of the bar's.
  final VoidCallback? onHold;

  /// The full name, where [label] shortens it.
  final String? tooltip;

  String get name => tooltip ?? label;
}

/// The icon of [action], or the value that stands in its place.
class ShioriBarGlyph extends StatelessWidget {
  const ShioriBarGlyph(this.action, {super.key});

  final ShioriBarAction action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final value = action.value;
    if (value == null) return action.icon;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        value,
        maxLines: 1,
        // A number: right to left would put "+85" as "85+".
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
        style: tokens.text.section.copyWith(
          color: tokens.color.fg,
          height: 1.2,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// [actions] as entries of a menu, for the buttons a bar leaves out.
List<ShioriMenuItem> shioriBarMenuItems(Iterable<ShioriBarAction> actions) => [
  for (final action in actions)
    ShioriMenuItem(
      label: action.name,
      glyph: ShioriBarGlyph(action),
      checked: action.on,
      enabled: action.onPressed != null,
      onSelected: action.onPressed ?? () {},
    ),
];

/// Equally wide buttons with no ground of their own; scrolls where they would
/// be narrower than a finger.
class ShioriActionBar extends StatelessWidget {
  const ShioriActionBar({
    super.key,
    required this.actions,
    this.names = true,
    this.onHold,
  });

  final List<ShioriBarAction> actions;

  /// Without them the icons stand alone, in a lower row.
  final bool names;

  /// Held anywhere, or clicked with the other mouse button.
  final VoidCallback? onHold;

  /// The narrowest a button gets, and the lowest.
  static const _target = 44.0;

  /// What keeps the outer names off the bar's rim.
  static const _end = ShioriSpace.s8;
  static const _slot = 28.0;
  static const _icon = 24.0;
  static const _gap = 2.0;
  static const _apart = 6.0;
  static const _leading = 1.3;

  /// The smallest a name is set, and how far its letters then close up, before
  /// it is cut short.
  static const _smallestName = 9.0;
  static const _closest = -0.5;

  static TextScaler _scaler(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5);

  /// The room a name has, however small it is set: icons stay in one line.
  static double _nameHeight(BuildContext context) {
    final size = _scaler(context).scale(context.shiori.text.badge.fontSize!);
    return (size * _leading).ceilToDouble();
  }

  /// How high the bar is here, for what has to make room for it.
  static double heightOf(BuildContext context, {bool names = true}) {
    final tokens = context.shiori;
    final least = tokens.density == ShioriDensity.tv
        ? tokens.density.minTarget
        : _target;
    var content = tokens.scaled(_slot);
    if (names) content += _gap + _nameHeight(context);
    return math.max(least, content + ShioriSpace.s4 * 2);
  }

  @override
  Widget build(BuildContext context) {
    final height = heightOf(context, names: names);
    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: onHold == null
            ? null
            : () {
                Feedback.forLongPress(context);
                onHold!();
              },
        onSecondaryTap: onHold,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: actions.isEmpty
              ? null
              : LayoutBuilder(
                  builder: (context, box) {
                    const ends = EdgeInsets.symmetric(horizontal: _end);
                    if (box.maxWidth / actions.length >= _target) {
                      final room = box.maxWidth - ends.horizontal;
                      return Padding(
                        padding: ends,
                        child: _row(context, room / actions.length),
                      );
                    }
                    // Half a button stays in sight, to say there are more.
                    final room = box.maxWidth - _end;
                    final whole = (room / 52 - 0.5).floor();
                    return EdgeFade(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: ends,
                        child: _row(context, room / (whole + 0.5)),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, double width) {
    final style = names ? _nameStyle(context, width) : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final action in actions)
          SizedBox(
            key: ValueKey(action.id),
            width: width,
            child: _button(context, action, width, style),
          ),
      ],
    );
  }

  Widget _button(
    BuildContext context,
    ShioriBarAction action,
    double width,
    TextStyle? nameStyle,
  ) {
    final tokens = context.shiori;
    final c = tokens.color;
    final on = action.on ?? false;
    final enabled = action.onPressed != null;

    Widget glyph = IconTheme.merge(
      data: IconThemeData(
        size: tokens.scaled(_icon),
        color: on ? c.fg : c.fgMuted,
        fill: on ? 1 : 0,
      ),
      child: ShioriBarGlyph(action),
    );
    glyph = SizedBox(
      height: tokens.scaled(_slot),
      width: math.min(tokens.scaled(48), width - ShioriSpace.s4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: on ? c.chosen : null,
          borderRadius: BorderRadius.circular(ShioriShape.pill),
        ),
        child: Center(child: glyph),
      ),
    );

    Widget content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        glyph,
        if (nameStyle != null) ...[
          const SizedBox(height: _gap),
          SizedBox(
            height: _nameHeight(context),
            child: Center(
              child: _name(context, action.label, width, nameStyle),
            ),
          ),
        ],
      ],
    );
    if (!enabled) {
      content = Opacity(opacity: Alphas.disabled, child: content);
    }

    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      toggled: action.on,
      label: action.name,
      value: action.value,
      onTap: action.onPressed,
      onLongPress: action.onHold,
      excludeSemantics: true,
      child: Tooltip(
        message: action.name,
        // A hold is the bar's, where it has a use for one.
        triggerMode: onHold == null && action.onHold == null
            ? null
            : TooltipTriggerMode.manual,
        child: InkWell(
          borderRadius: BorderRadius.circular(ShioriShape.card),
          onTap: action.onPressed,
          onLongPress: action.onHold,
          onSecondaryTap: action.onHold,
          child: content,
        ),
      ),
    );
  }

  static double _widthOf(BuildContext context, String name, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: name,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  /// One size for all the names: the one the longest of them needs to stand
  /// apart from the next.
  TextStyle _nameStyle(BuildContext context, double width) {
    final tokens = context.shiori;
    final style = tokens.text.meta.copyWith(
      fontSize: _scaler(context).scale(tokens.text.badge.fontSize!),
      color: tokens.color.fg,
      letterSpacing: 0,
      height: _leading,
    );
    final widest = actions
        .map((action) => _widthOf(context, action.label, style))
        .fold(0.0, math.max);
    if (widest <= width - _apart) return style;
    return style.copyWith(
      fontSize: math.max(
        tokens.scaled(_smallestName),
        style.fontSize! * (width - _apart) / widest - 0.1,
      ),
    );
  }

  Widget _name(
    BuildContext context,
    String name,
    double width,
    TextStyle style,
  ) {
    // One that doesn't fit even at the smallest size takes all but the last
    // points of its button, and closes its letters up.
    final wide = _widthOf(context, name, style), room = width - _apart / 3;
    return Text(
      name,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      textScaler: TextScaler.noScaling,
      style: wide <= room
          ? style
          : style.copyWith(
              letterSpacing: math.max(
                _closest,
                (room - wide) / name.characters.length,
              ),
            ),
    );
  }
}
