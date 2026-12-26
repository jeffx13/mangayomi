// The app's page curl (iOS, Android); elsewhere the page script draws its own.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_curl_geometry.dart';
import 'package:mangayomi/modules/book_reader/book_curl_painter.dart';
import 'package:mangayomi/modules/book_reader/book_curl_pictures.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:shiori/shiori.dart';

bool get appCurl =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.android;

const _shaderAsset = 'shaders/page_curl.frag';

/// [later]: a web chapter still to be fetched is only turned to once let go.
enum CurlTurn { turned, none, later }

/// Neither picture nor none: now is not the time.
typedef CurlLook = ({ui.Image? image, bool none});

/// What changed: the pages, what lies over this one, or room for a picture.
enum CurlChange { page, shown, room }

class BookCurl extends StatefulWidget {
  const BookCurl({
    super.key,
    required this.paper,
    required this.capture,
    required this.look,
    required this.turn,
    required this.settle,
    required this.end,
  });

  /// For the page's back.
  final Color paper;

  /// Null when the view can't be captured.
  final Future<ui.Image?> Function() capture;

  /// The web view shows that page for as long as its picture takes.
  final Future<CurlLook> Function(int step) look;

  /// What a [provisional] turn reports waits for [settle].
  final Future<CurlTurn> Function(bool forward, {required bool provisional})
  turn;

  final void Function(bool keep) settle;

  final VoidCallback end;

  @override
  State<BookCurl> createState() => BookCurlState();
}

class BookCurlState extends State<BookCurl>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  late final _motion = AnimationController(vsync: this);

  late final _pictures = CurlPictures(
    look: (step) => widget.look(step),
    free: () => _free,
    webTurns: () => _webTurns,
    redraw: () {
      if (mounted) setState(() {});
    },
    inHand: () => [_turn?.sheet, _turn?.under],
  );
  String? _place;

  Future<void> _web = Future.value();
  int _behind = 0, _webTurns = 0;

  /// While the reader is told what this curl's own turn reported.
  bool _own = false;

  TurnInHand? _turn;

  /// Edge taps that came while a turn could not be finished yet.
  final _queued = <({bool forward, bool rtl})>[];
  Offset _corner = Offset.zero;
  final _finger = ValueNotifier(Offset.zero);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadShader());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pictures.dispose();
    _motion.dispose();
    _finger.dispose();
    _shader?.dispose();
    super.dispose();
  }

  Future<void> _loadShader() async {
    try {
      final program = _program ??= await ui.FragmentProgram.fromAsset(
        _shaderAsset,
      );
      if (mounted) _shader ??= program.fragmentShader();
    } catch (e) {
      // Without a shader (an old GPU, a test) the page turns without the curl.
    }
  }

  Size get _size =>
      (context.findRenderObject() as RenderBox?)?.size ?? Size.zero;

  CurlGeometry get _geometry => CurlGeometry(_size, _corner);

  @override
  void didChangeMetrics() => changed();

  @override
  void didHaveMemoryPressure() => _pictures.dropNeighbours();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _pictures.dropNeighbours();
    if (state == AppLifecycleState.resumed) _pictures.schedule();
  }

  /// Pictures are taken again once the page has settled.
  void changed([CurlChange what = CurlChange.page]) {
    switch (what) {
      case CurlChange.page:
        _pictures.pagesChanged();
        // While the web view catches up, its picture is what is drawn.
        if (_behind > 0) setState(() {});
      case CurlChange.shown:
        _pictures.shownChanged();
      case CurlChange.room:
        if (!_pictures.roomAgain()) return;
    }
    _pictures.wanted();
  }

  /// A [reflow] may have redrawn the page where it was.
  void moved(
    String place, {
    required bool reflow,
    required bool atStart,
    required bool atEnd,
  }) {
    _pictures
      ..atStart = atStart
      ..atEnd = atEnd;
    final elsewhere = place != _place;
    _place = place;
    // Its own turns take the pictures with them.
    if (_behind > 0 || _own) return;
    if (elsewhere) {
      changed();
    } else if (reflow) {
      changed(CurlChange.shown);
    }
  }

  bool get _free =>
      mounted &&
      _turn == null &&
      _behind == 0 &&
      (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
          AppLifecycleState.resumed;

  /// Takes the page under [t] again, where what lies over it has changed.
  Future<void> _refresh(TurnInHand t) async {
    final layout = _pictures.layout, shown = _pictures.shown;
    final image = await widget.capture();
    // Only while it is still of the page on screen.
    if (image == null ||
        !mounted ||
        _turn != t ||
        layout != _pictures.layout ||
        _behind > 0 ||
        t.sent ||
        t.provisional) {
      return image?.dispose();
    }
    final old = _pictures.cur;
    setState(() {
      _pictures
        ..cur = image
        ..curShown = shown;
      if (identical(t.sheet, old)) t.sheet = image;
      if (identical(t.under, old)) t.under = image;
    });
    _pictures.drop([old]);
  }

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

  /// For the volume buttons.
  void turnPage({required bool forward, required bool rtl}) =>
      _begin(forward: forward, rtl: rtl, at: Offset.zero, tap: true);

  bool get turning => _turn != null;

  void _begin({
    required bool forward,
    required bool rtl,
    required Offset at,
    required bool tap,
  }) {
    final size = _size;
    // A drag takes the place of taps still waiting.
    if (!tap) _queued.clear();
    if (_turn case final running?) {
      // One on its way to its end gets there at once.
      if (running.complete != null) _conclude(running);
      if (_turn != null) {
        if (tap) _queued.add((forward: forward, rtl: rtl));
        return;
      }
    }
    if (size.isEmpty) return;
    // Where the web view has yet to turn, it isn't known to be at an end.
    final beyond = _behind == 0 && _pictures.isLast(forward: forward);
    if (tap && forward && beyond) return widget.end();
    // A tap curls from low on the edge, as a thumb turns a page.
    final y = tap ? size.height * 0.86 : at.dy.clamp(0.0, size.height);
    _corner = Offset(rtl ? 0 : size.width, y);
    final turn = _turn = TurnInHand(
      forward: forward,
      start: Offset(at.dx, y),
      tap: tap,
      layout: _pictures.layout,
      rubber: beyond,
    );
    unawaited(_prepare(turn));
  }

  Future<void> _prepare(TurnInHand t) async {
    if (_shader == null) {
      await _loadShader();
      if (_turn != t) return;
    }
    if (_pictures.cur == null) {
      await _web;
      final shown = _pictures.shown;
      final image = await widget.capture();
      if (!mounted || _turn != t) return image?.dispose();
      if (image != null) {
        _pictures
          ..cur = image
          ..curShown = shown;
      }
    } else if (!_pictures.current && _behind == 0) {
      unawaited(_refresh(t));
    }
    final cur = _shader == null ? null : _pictures.cur;
    // Without a picture or a shader the page turns plain, once let go.
    if (cur == null) {
      _show(t);
      return _ready(t);
    }
    if (t.rubber) {
      _show(t, under: _pictures.blank(widget.paper), sheet: cur);
      return _ready(t);
    }
    final beside = t.forward ? _pictures.next : _pictures.prev;
    if (beside == null) return _underneath(t, cur);
    _show(t, sheet: t.forward ? cur : beside, under: t.forward ? beside : cur);
    _ready(t);
  }

  /// Without a picture of the neighbor, the web view turns under the curl.
  Future<void> _underneath(TurnInHand t, ui.Image cur) async {
    final blank = t.tap ? null : _pictures.blank(widget.paper);
    _show(t, sheet: t.forward ? cur : blank, under: t.forward ? blank : cur);
    // The cover is on screen before the web view turns under it.
    await _web;
    await twoFrames();
    if (_turn != t) return;
    // Let go and taken back already: nothing to turn.
    if (t.released && !_geometry.turns(t)) return _ready(t);
    final CurlTurn result;
    if (t.tap) {
      t.sent = true;
      result = await _turnWeb(t.forward);
    } else {
      t.provisional = true;
      result = await widget.turn(t.forward, provisional: true);
    }
    if (!mounted || _turn != t) return;
    if (result != CurlTurn.turned) {
      if (t.provisional) _settle(true);
      t.provisional = false;
      // [later] turns once let go.
      return result == CurlTurn.later ? _ready(t) : _abandon(t);
    }
    if (t.forward) {
      setState(() => t.under = null);
    } else {
      final image = await widget.capture();
      if (!mounted || _turn != t) return image?.dispose();
      if (image != null) {
        if (t.tap) _finger.value = _geometry.away;
        final old = _pictures.prev;
        if (t.layout == _pictures.layout) _pictures.prev = image;
        setState(() => t.sheet = image);
        _pictures.drop([old]);
      }
    }
    _ready(t);
  }

  void _show(TurnInHand t, {ui.Image? under, ui.Image? sheet}) {
    _finger.value = t.forward || t.rubber ? _corner : _geometry.away;
    setState(() {
      t
        ..under = under
        ..sheet = sheet
        ..shown = true;
    });
    _follow(t);
  }

  void _ready(TurnInHand t) {
    t.ready = true;
    if (t.tap) return _finish(t, complete: !t.rubber);
    _follow(t);
    if (t.released) _release(t);
  }

  void _follow(TurnInHand t) {
    final at = t.last;
    if (at == null || !t.shown || t.complete != null) return;
    _finger.value = _geometry.follow(t, at);
    // A tick where letting go starts to turn the page.
    final armed = _geometry.pastCommit(t, at) && (t.forward || !t.rubber);
    if (armed && !t.armed) selectionHaptic();
    t.armed = armed;
  }

  void _release(TurnInHand t) => _finish(t, complete: _geometry.turns(t));

  /// Runs [t] to its end: the page curls away or back.
  void _finish(TurnInHand t, {required bool complete}) {
    if (t.complete != null) return;
    t.complete = complete;
    // The web view turns while the curl covers it.
    if (complete && !t.rubber && !t.provisional && !t.sent) {
      t.sent = true;
      unawaited(_turnWeb(t.forward));
    }
    // Turning forward the sheet leaves; turning back it lands.
    final leaves = !t.rubber && t.forward == complete;
    final from = _finger.value;
    final Animatable<Offset> path;
    if (t.rubber && t.tap) {
      final bump =
          from +
          Offset(_geometry.sign(t) * _geometry.give(_size.width * 0.2), 0);
      path = TweenSequence([
        TweenSequenceItem(
          tween: Tween(begin: from, end: bump),
          weight: 1,
        ),
        TweenSequenceItem(
          tween: Tween(begin: bump, end: from),
          weight: 1,
        ),
      ]);
    } else {
      final curve = t.tap ? Curves.easeInOutCubic : ShioriMotion.standardCurve;
      path = Tween(
        begin: from,
        end: leaves ? _geometry.away : _corner,
      ).chain(CurveTween(curve: curve));
    }
    void move() => _finger.value = path.evaluate(_motion);
    t.move = move;
    _motion
      ..duration = ShioriMotion.of(
        context,
        complete ? ShioriMotion.enter : ShioriMotion.standard,
      )
      ..addListener(move);
    unawaited(_motion.forward(from: 0).then((_) => _conclude(t)));
  }

  /// Ends [t], which has been let go: the pictures move along with a turn.
  void _conclude(TurnInHand t) {
    if (_turn != t || !mounted) return;
    _motion.stop();
    if (t.move case final move?) _motion.removeListener(move);
    _turn = null;
    if (t.complete != true) {
      if (t.provisional) _turnBack(t.forward);
    } else if (t.rubber) {
      widget.end();
    } else {
      if (t.provisional) _settle(true);
      // A page on, unless the pages changed meanwhile.
      t.layout == _pictures.layout
          ? _pictures.rotate(forward: t.forward)
          : changed();
    }
    setState(() {});
    _pictures.drop([t.sheet, t.under]);
    _after();
  }

  void _abandon(TurnInHand t) {
    _turn = null;
    setState(() {});
    _pictures.drop([t.sheet, t.under]);
    _after();
  }

  void _after() {
    if (_queued.isEmpty) return _pictures.schedule();
    final next = _queued.removeAt(0);
    _begin(forward: next.forward, rtl: next.rtl, at: Offset.zero, tap: true);
  }

  void _settle(bool keep) {
    _own = true;
    try {
      widget.settle(keep);
    } finally {
      _own = false;
    }
  }

  /// Turns the web view for good, after the turns it has yet to make.
  Future<CurlTurn> _turnWeb(bool forward) {
    _behind++;
    _webTurns++;
    final turn = _web.then((_) async {
      final result = await widget.turn(forward, provisional: false);
      // Painted before the curl uncovers it.
      await SchedulerBinding.instance.endOfFrame;
      return result;
    });
    _web = turn.then((result) {
      _behind--;
      if (!mounted) return;
      // Then it isn't where the pictures say.
      if (result != CurlTurn.turned) changed();
      setState(() {});
      if (_behind == 0) _pictures.schedule();
    });
    return turn;
  }

  /// Turns the web view back from a turn the finger took back.
  void _turnBack(bool forward) {
    _behind++;
    _webTurns++;
    _web = _web.then((_) async {
      await widget.turn(!forward, provisional: true);
      if (!mounted) return;
      _settle(false);
      await SchedulerBinding.instance.endOfFrame;
      _behind--;
      if (!mounted) return;
      setState(() {});
      if (_behind == 0) _pictures.schedule();
    });
  }

  @override
  Widget build(BuildContext context) {
    ui.Image? under, sheet;
    var rubber = false;
    final turn = _turn;
    if (turn != null && turn.shown) {
      under = turn.under;
      sheet = turn.sheet;
      rubber = turn.rubber;
    } else if (_behind > 0) {
      under = _pictures.cur ?? _pictures.blank(widget.paper);
    } else {
      under = _pictures.cover;
    }
    if (under == null && sheet == null) return const SizedBox.expand();
    return CustomPaint(
      size: Size.infinite,
      painter: CurlPainter(
        under: under,
        sheet: sheet,
        rubber: rubber,
        shader: _shader,
        corner: _corner,
        finger: _finger,
        radius: _geometry.radius,
        paper: widget.paper,
      ),
    );
  }
}
