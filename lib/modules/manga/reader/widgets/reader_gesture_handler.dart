import 'package:material_ui/material_ui.dart';

/// Navigation layout variants matching Mihon.
///
///  0 = Default  – current three-column + top/bottom zones
///  1 = L-shaped – top-left = prev, bottom-right = next, rest = UI
///  2 = Kindle   – top = UI, bottom split left = prev / right = next
///  3 = Edge     – thin side strips for prev/next, rest = UI
///  4 = Right & Left – simple two-zone left = prev / right = next
///  5 = Disabled – full screen = toggle UI
///
/// For horizontal reading (LTR), the default layout is:
/// ```
/// ┌─────────────────────────┐
/// │     TOP (prev page)     │
/// ├───────┬───────┬─────────┤
/// │ LEFT  │CENTER │  RIGHT  │
/// │(prev) │ (UI)  │ (next)  │
/// ├───────┴───────┴─────────┤
/// │   BOTTOM (next page)    │
/// └─────────────────────────┘
/// ```
///
/// For RTL mode, LEFT and RIGHT actions are reversed.
class ReaderGestureHandler extends StatelessWidget {
  /// Whether tap zones are enabled for navigation
  final bool usePageTapZones;

  /// Whether the reader is in RTL mode
  final bool isRTL;

  /// Navigation layout index (0-5), see class docs.
  final int navigationLayout;

  /// Tapping zone inversion mode (0 = None, 1 = Horizontal, 2 = Vertical, 3 = Both)
  final int tappingInversion;

  /// Callback when UI should be toggled
  final VoidCallback onToggleUI;

  /// Callback to go to previous page
  final VoidCallback onPreviousPage;

  /// Callback to go to next page
  final VoidCallback onNextPage;

  const ReaderGestureHandler({
    super.key,
    required this.usePageTapZones,
    required this.isRTL,
    required this.onToggleUI,
    required this.onPreviousPage,
    required this.onNextPage,
    this.navigationLayout = 0,
    this.tappingInversion = 0,
  });

  @override
  Widget build(BuildContext context) {
    return switch (navigationLayout) {
      1 => _buildLShaped(context),
      2 => _buildKindle(context),
      3 => _buildEdge(context),
      4 => _buildRightAndLeft(context),
      5 => _buildDisabled(context),
      _ => _buildDefault(context),
    };
  }

  // ── helpers ──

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
      GestureDetector(behavior: HitTestBehavior.translucent, onTap: onTap);

  // ── Layout 0: Default (original 3-col + top/bottom) ──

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

  // ── Layout 1: L-shaped ──
  // ┌───────┬───────────────┐
  // │ PREV  │               │
  // ├───────┘               │
  // │          UI           │
  // │               ┌───────┤
  // │               │ NEXT  │
  // └───────────────┴───────┘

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

  // ── Layout 2: Kindle ──
  // ┌───────────────────────┐
  // │       UI (toggle)     │
  // ├───────────┬───────────┤
  // │   PREV    │   NEXT    │
  // └───────────┴───────────┘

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

  // ── Layout 3: Edge ──
  // ┌──┬──────────────┬──┐
  // │P │              │N │
  // │R │     UI       │E │
  // │E │   (toggle)   │X │
  // │V │              │T │
  // └──┴──────────────┴──┘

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

  // ── Layout 4: Right and Left ──
  // ┌───────────┬───────────┐
  // │           │           │
  // │   PREV    │   NEXT    │
  // │           │           │
  // └───────────┴───────────┘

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

  // ── Layout 5: Disabled ──

  Widget _buildDisabled(BuildContext context) {
    return SizedBox.expand(child: _uiZone());
  }
}
