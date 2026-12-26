import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Scrolls to the row titled [row], found in the built tree, and flashes it.
/// With [group] it is the one under that label; without [row], the label.
class SettingsHighlight extends StatefulWidget {
  const SettingsHighlight({
    super.key,
    this.row,
    this.group,
    required this.child,
  });

  final String? row;
  final String? group;
  final Widget child;

  @override
  State<SettingsHighlight> createState() => _SettingsHighlightState();
}

class _SettingsHighlightState extends State<SettingsHighlight>
    with SingleTickerProviderStateMixin {
  late final _flash = AnimationController(
    vsync: this,
    duration: ShioriMotion.ambient * 2,
  );
  Element? _found;

  @override
  void initState() {
    super.initState();
    if (widget.row != null || widget.group != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    }
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  Future<void> _show() async {
    await _arrived();
    // Rows may wait for the database, or be built only near the screen.
    for (var tries = 0; tries < 40 && mounted; tries++) {
      final target = _find();
      if (target != null) return _reveal(target);
      _scrollOn();
      // shiori: a retry interval, not an animation
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  /// Waits for the page to stop sliding in, so the row is measured in place.
  Future<void> _arrived() {
    final animation = mounted ? ModalRoute.of(context)?.animation : null;
    if (animation == null || animation.isCompleted) return Future.value();
    final done = Completer<void>();
    void listen(AnimationStatus status) {
      if (!status.isCompleted) return;
      animation.removeStatusListener(listen);
      done.complete();
    }

    animation.addStatusListener(listen);
    return done.future;
  }

  Element? _find() {
    Element? found;
    var inGroup = widget.group == null;
    void visit(Element element) {
      if (found != null) return;
      final child = element.widget;
      // The app bar's title often repeats a row's.
      if (child is AppBar) return;
      if (child is ShioriGroupLabel) {
        if (child.title == widget.group) {
          inGroup = true;
          if (widget.row == null) found = element;
        } else if (inGroup && child.title == widget.row) {
          // A section named for the one setting it holds.
          found = element;
        }
        return;
      }
      // A group may also be a plain heading.
      if (!inGroup && child is Text && child.data == widget.group) {
        inGroup = true;
        if (widget.row == null) found = element;
      } else if (inGroup && child is Text && child.data == widget.row) {
        found = element;
        return;
      }
      element.visitChildElements(visit);
    }

    context.visitChildElements(visit);
    return found;
  }

  void _scrollOn() {
    ScrollableState? list;
    void visit(Element element) {
      if (list != null) return;
      if (element is StatefulElement &&
          element.state is ScrollableState &&
          (element.state as ScrollableState).position.axis == Axis.vertical) {
        list = element.state as ScrollableState;
        return;
      }
      element.visitChildElements(visit);
    }

    context.visitChildElements(visit);
    final position = list?.position;
    if (position == null || position.pixels >= position.maxScrollExtent) return;
    position.jumpTo(position.pixels + position.viewportDimension * 0.8);
  }

  Future<void> _reveal(Element title) async {
    // The whole row, where the title sits in one.
    var row = title;
    title.visitAncestorElements((ancestor) {
      final widget = ancestor.widget;
      if (widget is ListTile || widget is ShioriSliderRow) {
        row = ancestor;
        return false;
      }
      return widget is! Scrollable;
    });
    final reduced = MediaQuery.disableAnimationsOf(context);
    final object = row.renderObject;
    if (object == null) return;
    // Only the row's own list: the tabs would stop between two pages.
    await Scrollable.maybeOf(row, axis: Axis.vertical)?.position.ensureVisible(
      object,
      alignment: 0.3,
      duration: reduced ? Duration.zero : ShioriMotion.enter,
      curve: ShioriMotion.enterCurve,
    );
    if (!mounted || !row.mounted) return;
    setState(() => _found = row);
    await _flash.forward(from: 0).orCancel.catchError((_) {});
    if (mounted) setState(() => _found = null);
  }

  @override
  Widget build(BuildContext context) {
    final found = _found;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (found != null)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _FlashPainter(
                  row: found,
                  over: this.context,
                  progress: _flash,
                  color: context.shiori.color.accent,
                  still: MediaQuery.disableAnimationsOf(context),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _FlashPainter extends CustomPainter {
  _FlashPainter({
    required this.row,
    required this.over,
    required this.progress,
    required this.color,
    required this.still,
  }) : super(repaint: progress);

  final Element row;
  final BuildContext over;
  final Animation<double> progress;
  final Color color;

  /// Reduced motion: shown, then gone, without fading.
  final bool still;

  @override
  void paint(Canvas canvas, Size size) {
    if (!row.mounted) return;
    final box = row.renderObject;
    final base = over.findRenderObject();
    if (box is! RenderBox || base is! RenderBox || !box.attached) return;
    final t = progress.value;
    final strength = still
        ? 1.0
        : t < 0.1
        ? t / 0.1
        : t < 0.6
        ? 1.0
        : (1 - t) / 0.4;
    final rect = RRect.fromRectAndRadius(
      (box.localToGlobal(Offset.zero, ancestor: base) & box.size).deflate(2),
      const Radius.circular(ShioriShape.card),
    );
    canvas
      ..drawRRect(
        rect,
        Paint()..color = color.withValues(alpha: Alphas.accentTint * strength),
      )
      ..drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: strength),
      );
  }

  @override
  bool shouldRepaint(_FlashPainter old) => old.row != row || old.color != color;
}
