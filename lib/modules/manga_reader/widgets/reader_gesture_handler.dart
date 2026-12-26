import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// Mihon's tap zone layouts, by their setting's number: 0 default, 1 L-shaped,
/// 2 Kindle, 3 edge, 4 right and left, 5 none; mirrored reading right to left.
class ReaderGestureHandler extends StatelessWidget {
  final bool usePageTapZones;

  final bool isRTL;

  final int navigationLayout;

  /// Tapping zone inversion mode (0 = None, 1 = Horizontal, 2 = Vertical, 3 = Both)
  final int tappingInversion;

  final VoidCallback onToggleUI;

  final VoidCallback onPreviousPage;

  final VoidCallback onNextPage;

  /// The strip under the zones: a tap that stops its fling does nothing else.
  final ScrollController? strip;

  /// A long press anywhere, taken from the page under the zones.
  final VoidCallback? onLongPress;

  /// What the zones a screen reader names keep free: the bars, while up.
  final EdgeInsets namedPadding;

  const ReaderGestureHandler({
    super.key,
    required this.usePageTapZones,
    required this.isRTL,
    required this.onToggleUI,
    required this.onPreviousPage,
    required this.onNextPage,
    this.strip,
    this.onLongPress,
    this.namedPadding = EdgeInsets.zero,
    this.navigationLayout = 0,
    this.tappingInversion = 0,
  });

  @override
  Widget build(BuildContext context) {
    // Unnamed, the zones tell a screen reader nothing: it gets three that
    // say what they do, whatever the layout.
    if (MediaQuery.accessibleNavigationOf(context)) return _buildNamed(context);
    // Sides of the screen, whichever way the app's language is read.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: switch (navigationLayout) {
        1 => _buildLShaped(context),
        2 => _buildKindle(context),
        3 => _buildEdge(context),
        4 => _buildRightAndLeft(context),
        5 => _buildDisabled(context),
        _ => _buildDefault(context),
      },
    );
  }

  bool get _shouldInvertHorizontal =>
      tappingInversion == 1 || tappingInversion == 3;
  bool get _shouldInvertVertical =>
      tappingInversion == 2 || tappingInversion == 3;

  VoidCallback _prev() => isRTL ? onNextPage : onPreviousPage;
  VoidCallback _next() => isRTL ? onPreviousPage : onNextPage;

  Widget _zone(VoidCallback onTap) =>
      _tapZone(usePageTapZones ? onTap : onToggleUI);

  Widget _uiZone() => _tapZone(onToggleUI);

  Widget _tapZone(VoidCallback onTap) =>
      _TapZone(onTap: onTap, onLongPress: onLongPress, strip: strip);

  Widget _buildNamed(BuildContext context) {
    final l10n = context.l10n;
    Widget named(String label, VoidCallback onTap) => Expanded(
      child: Semantics(
        container: true,
        button: true,
        label: label,
        child: _tapZone(onTap),
      ),
    );
    final previous = named(l10n.tap_zone_previous, onPreviousPage);
    final next = named(l10n.tap_zone_next, onNextPage);
    return Padding(
      padding: namedPadding,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          isRTL ? next : previous,
          named(l10n.tap_zone_menu, onToggleUI),
          isRTL ? previous : next,
        ],
      ),
    );
  }

  Widget _buildDefault(BuildContext context) {
    return Stack(
      children: [
        _buildDefaultHorizontalZones(context),
        _buildDefaultVerticalZones(context),
      ],
    );
  }

  Widget _buildDefaultHorizontalZones(BuildContext context) {
    final leftAction = _shouldInvertHorizontal ? _next() : _prev();
    final rightAction = _shouldInvertHorizontal ? _prev() : _next();
    return Row(
      children: [
        Expanded(flex: 2, child: _zone(leftAction)),
        Expanded(flex: 2, child: _uiZone()),
        Expanded(flex: 2, child: _zone(rightAction)),
      ],
    );
  }

  Widget _buildDefaultVerticalZones(BuildContext context) {
    final topAction = _shouldInvertVertical ? onNextPage : onPreviousPage;
    final bottomAction = _shouldInvertVertical ? onPreviousPage : onNextPage;
    return Column(
      children: [
        Expanded(flex: 2, child: _zone(topAction)),
        const Expanded(flex: 5, child: SizedBox.shrink()),
        Expanded(flex: 2, child: _zone(bottomAction)),
      ],
    );
  }

  Widget _buildLShaped(BuildContext context) {
    final action1 = (_shouldInvertHorizontal ^ _shouldInvertVertical)
        ? _next()
        : _prev();
    final action2 = (_shouldInvertHorizontal ^ _shouldInvertVertical)
        ? _prev()
        : _next();
    return Column(
      children: [
        Expanded(
          flex: 1,
          child: Row(
            children: [
              Expanded(flex: 1, child: _zone(action1)),
              Expanded(flex: 2, child: _uiZone()),
            ],
          ),
        ),
        Expanded(flex: 2, child: _uiZone()),
        Expanded(
          flex: 1,
          child: Row(
            children: [
              Expanded(flex: 2, child: _uiZone()),
              Expanded(flex: 1, child: _zone(action2)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildKindle(BuildContext context) {
    final leftAction = _shouldInvertHorizontal ? _next() : _prev();
    final rightAction = _shouldInvertHorizontal ? _prev() : _next();
    return Column(
      children: [
        Expanded(flex: 1, child: _uiZone()),
        Expanded(
          flex: 3,
          child: Row(
            children: [
              Expanded(child: _zone(leftAction)),
              Expanded(child: _zone(rightAction)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEdge(BuildContext context) {
    final leftAction = _shouldInvertHorizontal ? _next() : _prev();
    final rightAction = _shouldInvertHorizontal ? _prev() : _next();
    return Row(
      children: [
        Expanded(flex: 1, child: _zone(leftAction)),
        Expanded(flex: 5, child: _uiZone()),
        Expanded(flex: 1, child: _zone(rightAction)),
      ],
    );
  }

  Widget _buildRightAndLeft(BuildContext context) {
    final leftAction = _shouldInvertHorizontal ? _next() : _prev();
    final rightAction = _shouldInvertHorizontal ? _prev() : _next();
    return Row(
      children: [
        Expanded(child: _zone(leftAction)),
        Expanded(child: _zone(rightAction)),
      ],
    );
  }

  Widget _buildDisabled(BuildContext context) {
    return SizedBox.expand(child: _uiZone());
  }
}

class _TapZone extends StatefulWidget {
  const _TapZone({
    required this.onTap,
    required this.onLongPress,
    required this.strip,
  });

  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final ScrollController? strip;

  @override
  State<_TapZone> createState() => _TapZoneState();
}

class _TapZoneState extends State<_TapZone> {
  bool _stopped = false;

  /// Moving on from a fling; the reader's own scrolls are driven ones.
  bool get _coasting =>
      widget.strip?.positions.any(
        // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
        (position) => position.activity is BallisticScrollActivity,
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    // Asked as the finger lands: lying over the strip, the zone hears of it
    // before the strip does and stops.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _stopped = _coasting,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          if (!_stopped) widget.onTap();
        },
        onLongPress: widget.onLongPress,
        onSecondaryTap: widget.onLongPress,
      ),
    );
  }
}
