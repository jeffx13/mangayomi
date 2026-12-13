// The page curl on iOS and Android. The page, captured from the web view
// ahead of time, bends round a cylinder after the finger
// (shaders/page_curl.frag) over the page the web view has already turned
// to; turning back, the page before is captured once the web view shows it
// and uncurls over this one. The page script reports the drags and the
// edge taps and turns at once when asked (reader.js, nativeCurl); Windows
// and the other systems keep the page script's own curl.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Whether the app draws the page curl on this device.
bool get appCurl =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.android;

const _shaderAsset = 'shaders/page_curl.frag';

/// A turn under way: a drag, or an edge tap's whole turn.
class _Turn {
  _Turn({required this.forward, required this.start, required this.tap});

  final bool forward;

  /// Where the finger went down.
  final Offset start;
  final bool tap;

  /// The finger now.
  Offset? last;

  /// Its speed along the page when it lifted, in pixels a millisecond.
  double velocity = 0;
  bool released = false;
  bool cancelled = false;

  /// Whether the web view has turned under the curl.
  bool ready = false;
}

/// The curl, over the web view. The reader view hands it the page script's
/// `curl` messages ([onMessage]) and tells it when the page changed
/// ([changed]), so it is captured again once settled.
class BookCurl extends StatefulWidget {
  const BookCurl({
    super.key,
    required this.paper,
    required this.capture,
    required this.turn,
  });

  /// The page's colour, for its back.
  final Color paper;

  /// The web view as it shows now; null when it can't be captured.
  final Future<ui.Image?> Function() capture;

  /// Turns the web view's page at once, forward or back. Resolves once the
  /// new page shows, with whether there was one.
  final Future<bool> Function(bool forward) turn;

  @override
  State<BookCurl> createState() => BookCurlState();
}

class BookCurlState extends State<BookCurl>
    with SingleTickerProviderStateMixin {
  static Future<ui.FragmentProgram>? _program;
  ui.FragmentShader? _shader;
  late final _motion = AnimationController(vsync: this);

  /// The page as it shows now, captured ahead of a turn.
  ui.Image? _page;

  /// Bumped by each change, so a capture begun before one isn't kept as
  /// current.
  int _version = 0;
  int _captured = -1;
  Future<ui.Image?>? _capturing;
  Timer? _settle;

  /// What is drawn: a page lying flat, and the page that curls over it.
  ui.Image? _under, _sheet;
  Offset _corner = Offset.zero;
  final _finger = ValueNotifier(Offset.zero);
  _Turn? _turn;

  /// An edge tap that came during a turn: the next one.
  ({bool forward, bool rtl})? _queued;

  @override
  void dispose() {
    _settle?.cancel();
    _motion.dispose();
    _finger.dispose();
    _shader?.dispose();
    for (final image in {_page, _under, _sheet}.nonNulls) {
      image.dispose();
    }
    super.dispose();
  }

  Size get _size =>
      (context.findRenderObject() as RenderBox?)?.size ?? Size.zero;

  /// The cylinder's radius: a tenth of the page, within reason.
  double get _radius => (_size.width * 0.09).clamp(22, 60);

  /// The page changed: captured again once it has settled.
  void changed() {
    _version++;
    _settle?.cancel();
    _settle = Timer(const Duration(milliseconds: 300), () {
      if (_turn == null) unawaited(_fresh());
    });
  }

  /// The page as it shows now, captured again if it changed since.
  Future<ui.Image?> _fresh() {
    if (_captured == _version && _page != null) return Future.value(_page);
    return _capturing ??= () async {
      final version = _version;
      try {
        final image = await widget.capture();
        if (image == null) return null;
        if (!mounted) {
          image.dispose();
          return null;
        }
        final old = _page;
        _page = image;
        _captured = version;
        _drop(old);
        return image;
      } finally {
        _capturing = null;
      }
    }();
  }

  /// Frees [image] unless something still draws it.
  void _drop(ui.Image? image) {
    if (image == null || identical(image, _page)) return;
    if (identical(image, _under) || identical(image, _sheet)) return;
    image.dispose();
  }

  /// A `curl` message from the page script: a drag's start, moves and end,
  /// or an edge tap.
  void onMessage(Map<String, dynamic> m) {
    final at = Offset(
      (m['x'] as num?)?.toDouble() ?? 0,
      (m['y'] as num?)?.toDouble() ?? 0,
    );
    final turn = _turn;
    switch (m['phase']) {
      case 'start' || 'tap':
        _begin(
          forward: m['forward'] == true,
          rtl: m['rtl'] == true,
          at: at,
          tap: m['phase'] == 'tap',
        );
      // A drag begun while a turn still settles is not that turn's.
      case 'move' when turn != null && !turn.tap && !turn.released:
        turn.last = at;
        _follow(turn);
      case 'end' || 'cancel' when turn != null && !turn.tap && !turn.released:
        turn
          ..last = at
          ..released = true
          ..cancelled = m['phase'] == 'cancel'
          ..velocity = (m['v'] as num?)?.toDouble() ?? 0;
        if (turn.ready) _release(turn);
    }
  }

  /// Turns the page as an edge tap does: for the volume buttons.
  void turnPage({required bool forward, required bool rtl}) =>
      _begin(forward: forward, rtl: rtl, at: Offset.zero, tap: true);

  /// Whether a turn is under way, which takes the next one's place.
  bool get turning => _turn != null;

  void _begin({
    required bool forward,
    required bool rtl,
    required Offset at,
    required bool tap,
  }) {
    final size = _size;
    if (_turn != null) {
      if (tap) _queued = (forward: forward, rtl: rtl);
      return;
    }
    if (size.isEmpty) return;
    // A tap curls from low on the edge, as a thumb turns a page; a drag
    // from where it took hold.
    final y = tap ? size.height * 0.86 : at.dy.clamp(0.0, size.height);
    final turn = _turn = _Turn(
      forward: forward,
      start: Offset(at.dx, y),
      tap: tap,
    );
    _corner = Offset(rtl ? 0 : size.width, y);
    unawaited(_prepare(turn));
  }

  /// Covers the web view with the page as it shows, turns it underneath,
  /// and, turning back, captures the page before.
  Future<void> _prepare(_Turn t) async {
    final page = await _fresh();
    if (!mounted) return;
    if (page == null) return _turnPlain(t);
    try {
      _shader ??= (await (_program ??= ui.FragmentProgram.fromAsset(
        _shaderAsset,
      ))).fragmentShader();
    } catch (e) {
      // ponytail: no shader (an old GPU, a test without the asset): the
      // page turns without the curl.
      return _turnPlain(t);
    }
    if (!mounted) return;
    _finger.value = _corner;
    setState(() {
      if (t.forward) {
        _sheet = page;
      } else {
        _under = page;
      }
    });
    // On screen over the web view before it turns underneath.
    await _frames();
    if (!mounted) return;
    if (!await widget.turn(t.forward)) return _end();
    if (!t.forward) {
      final before = await widget.capture();
      if (!mounted) {
        before?.dispose();
        return;
      }
      if (before == null) return _end();
      // The page it was on stays, under the curl, until the turn ends.
      _page = before;
      _captured = _version;
      _finger.value = _away;
      setState(() => _sheet = before);
    }
    t.ready = true;
    if (t.tap) return _finish(t, complete: true);
    _follow(t);
    if (t.released) _release(t);
  }

  /// Turns without the curl, when the page can't be captured.
  Future<void> _turnPlain(_Turn t) async {
    await widget.turn(t.forward);
    _end();
  }

  /// Two frames: the curl is on screen, over the web view, after them.
  Future<void> _frames() async {
    await SchedulerBinding.instance.endOfFrame;
    await SchedulerBinding.instance.endOfFrame;
  }

  /// Where the turned page's point goes to leave the screen: past the far
  /// side, level with where it was. Level, the fold lies three radii beyond
  /// the screen's edge, its shadow with it; a slant would leave a wedge of
  /// the page in a far corner, gone at once when the turn ends.
  Offset get _away {
    final size = _size;
    final far = _corner.dx == 0
        ? 2 * size.width + 3 * _radius
        : -size.width - 3 * _radius;
    return Offset(far, _corner.dy);
  }

  /// Moves the curl after the finger: turning forward, the finger holds the
  /// point it took; turning back, the fold follows it.
  void _follow(_Turn t) {
    final at = t.last;
    if (at == null || !t.ready) return;
    final delta = at - t.start;
    _finger.value = _bound(
      t.forward
          ? _corner + delta
          : Offset(2 * at.dx - _corner.dx, _corner.dy + delta.dy),
    );
  }

  /// [p], kept where a page bound at its spine can reach: no farther from
  /// either end of the spine than the point being turned is.
  Offset _bound(Offset p) {
    final size = _size;
    final spine = _corner.dx == 0 ? size.width : 0.0;
    for (final end in [Offset(spine, 0), Offset(spine, size.height)]) {
      final most = (_corner - end).distance;
      final from = p - end;
      if (from.distance > most) p = end + from * (most / from.distance);
    }
    return p;
  }

  /// The finger lifted: on to the turn's end if it went far enough or was
  /// flicked that way, else back.
  void _release(_Turn t) {
    final width = _size.width;
    final rtl = _corner.dx == 0;
    // Which way along the page the turn goes on.
    final onward = t.forward == rtl ? 1.0 : -1.0;
    // Turning forward, how far the point held has come; turning back, how
    // far the fold has, which follows the finger.
    final finger = _finger.value.dx;
    final progress = t.forward
        ? (_corner.dx - finger).abs() / width
        : 1 - (_corner.dx - (finger + _corner.dx) / 2).abs() / width;
    final speed = t.velocity * onward;
    final complete =
        !t.cancelled && (speed > 0.25 || (speed > -0.25 && progress > 0.4));
    unawaited(_finish(t, complete: complete));
  }

  /// Ends the turn: the page curls away or back, and the web view, turned
  /// underneath, is uncovered.
  Future<void> _finish(_Turn t, {required bool complete}) async {
    // Turning forward the sheet leaves; turning back it lands.
    final leaves = t.forward == complete;
    final from = _finger.value;
    final to = leaves ? _away : _corner;
    final curve = t.tap ? Curves.easeInOutCubic : ShioriMotion.standardCurve;
    final tween = Tween(begin: from, end: to).chain(CurveTween(curve: curve));
    void move() => _finger.value = tween.evaluate(_motion);
    _motion
      ..duration = ShioriMotion.of(
        context,
        complete ? ShioriMotion.enter : ShioriMotion.standard,
      )
      ..addListener(move);
    try {
      await _motion.forward(from: 0);
    } finally {
      _motion.removeListener(move);
    }
    if (!mounted) return;
    if (!complete) {
      // Back to the page it was on, under the cover.
      await widget.turn(!t.forward);
      if (!mounted) return;
      if (!t.forward) {
        final sheet = _sheet;
        _page = _under;
        _captured = _version;
        _sheet = null;
        _drop(sheet);
      }
    } else if (t.forward) {
      // The page now showing is captured once settled.
      changed();
    }
    _end();
  }

  void _end() {
    final under = _under, sheet = _sheet;
    _turn = null;
    if (!mounted) return;
    setState(() => _under = _sheet = null);
    _drop(under);
    _drop(sheet);
    if (_queued case final next?) {
      _queued = null;
      _begin(forward: next.forward, rtl: next.rtl, at: Offset.zero, tap: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shader = _shader;
    final sheet = _sheet;
    if (_under == null && (sheet == null || shader == null)) {
      return const SizedBox.expand();
    }
    return CustomPaint(
      size: Size.infinite,
      painter: _CurlPainter(
        under: _under,
        sheet: sheet,
        shader: shader,
        corner: _corner,
        finger: _finger,
        radius: _radius,
        paper: widget.paper,
      ),
    );
  }
}

class _CurlPainter extends CustomPainter {
  _CurlPainter({
    required this.under,
    required this.sheet,
    required this.shader,
    required this.corner,
    required this.finger,
    required this.radius,
    required this.paper,
  }) : super(repaint: finger);

  final ui.Image? under, sheet;
  final ui.FragmentShader? shader;
  final Offset corner;
  final ValueListenable<Offset> finger;
  final double radius;
  final Color paper;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (under case final image?) {
      paintImage(
        canvas: canvas,
        rect: rect,
        image: image,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.medium,
      );
    }
    final image = sheet, s = shader;
    if (image == null || s == null) return;
    final p = finger.value;
    var i = 0;
    for (final v in [
      size.width,
      size.height,
      corner.dx,
      corner.dy,
      p.dx,
      p.dy,
      radius,
      paper.r,
      paper.g,
      paper.b,
      paper.a,
    ]) {
      s.setFloat(i++, v);
    }
    // Filtered: the capture is drawn bent and at other scales.
    s.setImageSampler(0, image, filterQuality: FilterQuality.medium);
    canvas.drawRect(rect, Paint()..shader = s);
  }

  @override
  bool shouldRepaint(_CurlPainter old) =>
      old.under != under ||
      old.sheet != sheet ||
      old.corner != corner ||
      old.radius != radius ||
      old.paper != paper;
}
