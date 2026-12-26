import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/modules/widgets/finger_drag.dart';
import 'package:mangayomi/modules/widgets/still_while_hidden.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A tab of a kind, as the Library, Activity and Browse have them.
typedef KindTab = ({ItemType kind, Object tab});

/// What a finger turns to: every tab of every kind in one round, the tabs of
/// the kind shown, or nothing.
enum KindTurning { round, withinKind, off }

/// Where a [KindPager] stands, for the head over it.
class KindPagerPosition extends ChangeNotifier {
  KindPagerPosition(this._here);

  KindTab _here;
  KindTab? _beside;
  double _moved = 0;

  /// How much of [kind] is in sight, 0 to 1.
  double shareOf(ItemType kind) {
    final gone = _beside == null ? 0.0 : _moved.abs().clamp(0.0, 1.0);
    return (_here.kind == kind ? 1 - gone : 0) +
        (_beside?.kind == kind ? gone : 0);
  }

  void _set(KindTab here, KindTab? beside, double moved) {
    if (_here == here && _beside == beside && _moved == moved) return;
    _here = here;
    _beside = beside;
    _moved = moved;
    notifyListeners();
  }
}

/// The tabs of all kinds side by side: one finger turns to the next tab, past
/// a kind's last one to the next kind and at the end round to the start; two
/// fingers turn a whole kind. A kind's own row of tabs moves with it. Pages
/// are built when they are about to be seen, and kept.
class KindPager extends StatefulWidget {
  const KindPager({
    super.key,
    required this.position,
    required this.tabs,
    required this.shown,
    required this.tabOf,
    required this.onTurned,
    required this.words,
    this.after,
    required this.page,
    this.given,
    this.ahead,
    this.turning = KindTurning.round,
    this.keep = 9,
  });

  final KindPagerPosition position;

  /// The tabs of each kind, kinds and tabs in their order.
  final Map<ItemType, List<Object>> tabs;

  /// One of [tabs].
  final KindTab shown;

  /// The tab a kind is opened at by two fingers.
  final Object Function(ItemType kind) tabOf;

  /// Called as a finger lets go of a page that turns, and for a tab tapped.
  final ValueChanged<KindTab> onTurned;

  /// The names in the row of tabs of a kind; null for no row.
  final List<Widget>? Function(ItemType kind) words;

  /// What follows the last name in a kind's row.
  final Widget Function(ItemType kind)? after;
  final Widget Function(KindTab page) page;

  /// What [page] builds a page from besides its place: given the same again,
  /// it is not built again.
  final Object? Function(KindTab page)? given;

  /// Whether a page may be built before it is asked for, once nothing moves.
  final bool Function(KindTab page)? ahead;
  final KindTurning turning;

  /// How many pages are kept at most.
  final int keep;

  @override
  State<KindPager> createState() => _KindPagerState();
}

class _KindPagerState extends State<KindPager> with TickerProviderStateMixin {
  late KindTab _here = widget.shown;

  /// The page coming into sight while [_here] is out of its place.
  KindTab? _beside;

  /// How far the pages have moved on, in widths: 1 where the page after
  /// [_here] is wholly in sight, -1 where the one before it is.
  late final _moved = AnimationController.unbounded(vsync: this)
    ..addListener(_follow)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _rest();
    });

  /// The pages built, the ones seen last at the end.
  final _pages = <KindTab, ({Object? given, Widget child})>{};
  final _tabs = <ItemType, TabController>{};

  /// Holds the lists out of sight, so that a tap on the iPhone's clock leaves
  /// them where they are.
  final _aside = ScrollController();

  late final _drags = [
    _OneFinger(atEdge: _atEdge, debugOwner: this),
    _TwoFingers(debugOwner: this),
  ];

  Timer? _ahead;
  bool _dragging = false;

  /// Whether the drag under way is one of two fingers.
  bool _byKind = false;

  bool get _inSight => TickerMode.valuesOf(context).enabled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _drags.forEach(_wire);
    if (_inSight) _lookAhead();
  }

  @override
  void didUpdateWidget(KindPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.shown != oldWidget.shown && widget.shown != _here) {
      _go(widget.shown);
    }
    _lookAhead();
  }

  @override
  void dispose() {
    _ahead?.cancel();
    for (final drag in _drags) {
      drag.dispose();
    }
    _moved.dispose();
    _aside.dispose();
    for (final tabs in _tabs.values) {
      tabs.dispose();
    }
    super.dispose();
  }

  List<KindTab> get _line => [
    for (final MapEntry(key: kind, value: tabs) in widget.tabs.entries)
      for (final tab in tabs) (kind: kind, tab: tab),
  ];

  /// The page after [_here] for a [way] of 1, before it for -1: the next tab,
  /// or that of the next [kind]. Null where nothing turns.
  KindTab? _next(int way, {required bool kind}) {
    final round = widget.turning == KindTurning.round;
    final line = switch (widget.turning) {
      KindTurning.off => const <KindTab>[],
      KindTurning.withinKind => [
        if (!kind)
          for (final page in _line)
            if (page.kind == _here.kind) page,
      ],
      KindTurning.round when kind => [
        for (final other in widget.tabs.keys)
          other == _here.kind ? _here : (kind: other, tab: widget.tabOf(other)),
      ],
      KindTurning.round => _line,
    };
    final at = line.indexOf(_here);
    if (at == -1) return null;
    final next = round ? (at + way) % line.length : at + way;
    if (next < 0 || next >= line.length || next == at) return null;
    return line[next];
  }

  /// What one turn leads to, by a finger, by two, or by a tap on one of a few
  /// tabs.
  Set<KindTab> get _neighbors {
    final tabs = widget.tabs[_here.kind] ?? const [];
    return {
      ?_next(1, kind: false),
      ?_next(-1, kind: false),
      ?_next(1, kind: true),
      ?_next(-1, kind: true),
      if (tabs.length <= 3)
        for (final tab in tabs) (kind: _here.kind, tab: tab),
    };
  }

  int _indexOf(KindTab page) =>
      (widget.tabs[page.kind] ?? const []).indexOf(page.tab);

  void _follow() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // The head may already be built in this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _follow();
      });
      return;
    }
    widget.position._set(_here, _beside, _moved.value);
    final beside = _beside;
    final tabs = _tabs[_here.kind];
    if (beside == null || beside.kind != _here.kind || tabs == null) return;
    final way = _indexOf(beside) - _indexOf(_here);
    if (way.abs() == 1 && !tabs.indexIsChanging) {
      tabs.offset = way * _moved.value.abs().clamp(0.0, 1.0);
    }
  }

  /// Puts the line under the tabs of [page]'s kind to it, seen to [slide]
  /// there or not.
  void _point(KindTab page, {required bool slide}) {
    final tabs = _tabs[page.kind];
    final index = _indexOf(page);
    if (tabs == null || index < 0 || index >= tabs.length) return;
    if (slide) {
      tabs.animateTo(index);
    } else if (tabs.index != index) {
      tabs.index = index;
    }
  }

  /// Slides to [to], from the side it lies on; at once where that can't be
  /// seen or is not wanted.
  void _go(KindTab to) {
    final from = _here;
    final line = _line;
    final way = line.indexOf(to) > line.indexOf(from) ? 1 : -1;
    final slides =
        line.contains(from) && _inSight && !ShioriMotion.reducedOf(context);
    _dragging = false;
    _here = to;
    _beside = slides ? from : null;
    _point(to, slide: slides && to.kind == from.kind);
    _moved.value = slides ? -way.toDouble() : 0;
    if (slides) {
      unawaited(
        _moved.animateTo(
          0,
          duration: ShioriMotion.enter,
          curve: ShioriMotion.standardCurve,
        ),
      );
    }
  }

  void _rest() {
    if (_beside != null) setState(() => _beside = null);
    _lookAhead();
  }

  /// Builds the pages a finger may turn to, one after the other.
  void _lookAhead() {
    _ahead?.cancel();
    final wanted = widget.ahead;
    if (wanted == null) return;
    _ahead = Timer(ShioriMotion.enter, () {
      if (_beside != null || !_inSight) return;
      for (final page in _neighbors) {
        if (_pages.containsKey(page) || !wanted(page)) continue;
        setState(() => _build(page));
        return _lookAhead();
      }
    });
  }

  void _build(KindTab page) {
    final given = widget.given?.call(page);
    final built = _pages.remove(page);
    _pages[page] = built != null && widget.given != null && built.given == given
        ? built
        : (given: given, child: widget.page(page));
  }

  /// How far [pixels] of a finger move the pages on, in widths.
  double _widths(double pixels) {
    final way = Directionality.of(context) == TextDirection.rtl ? 1 : -1;
    return way * pixels / context.size!.width;
  }

  void _onStart({required bool kind}) {
    _moved.stop();
    _dragging = true;
    _byKind = kind;
  }

  void _onUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    var moved = (_moved.value + _widths(details.primaryDelta!)).clamp(
      -1.0,
      1.0,
    );
    if (_beside == null || moved.sign != _moved.value.sign) {
      final beside = moved == 0
          ? null
          : _next(moved > 0 ? 1 : -1, kind: _byKind);
      if (beside == null) {
        moved = 0;
      } else if (beside.kind != _here.kind) {
        _point(beside, slide: false);
      }
      setState(() => _beside = beside);
    }
    _moved.value = moved;
  }

  void _onEnd(DragEndDetails details) {
    if (!_dragging) return;
    _dragging = false;
    final beside = _beside;
    if (beside == null) return _lookAhead();
    final speed = _widths(details.primaryVelocity ?? 0);
    final way = _moved.value.sign;
    if ((_moved.value + speed.sign / 2) * way >= 0.5) {
      final from = _here;
      setState(() {
        _here = beside;
        _beside = from;
      });
      // Two tabs that lie apart are a round of this kind alone.
      final apart = (_indexOf(from) - _indexOf(beside)).abs() > 1;
      _point(beside, slide: from.kind == beside.kind && apart);
      _moved.value -= way;
      widget.onTurned(beside);
    }
    _settle(speed);
  }

  /// Lets go of the pages at [speed], in widths a second.
  void _settle([double speed = 0]) {
    final pixel =
        1 / MediaQuery.devicePixelRatioOf(context) / context.size!.width;
    unawaited(
      _moved.animateWith(
        // As a [PageView] comes to rest.
        ScrollSpringSimulation(
          const ScrollPhysics().spring,
          _moved.value,
          0,
          speed,
          tolerance: Tolerance(distance: pixel, velocity: pixel * 20),
        ),
      ),
    );
  }

  bool _atEdge(double x) => x < pageEdge || x > context.size!.width - pageEdge;

  void _wire(_PageDrag drag) {
    final behavior = ScrollConfiguration.of(context);
    drag
      // Caught on its way.
      ..onDown = ((_) => _moved.stop())
      ..onStart = ((_) => _onStart(kind: drag is _TwoFingers))
      ..onUpdate = _onUpdate
      ..onEnd = _onEnd
      ..onCancel = (() {
        if (!_dragging && _beside != null) _settle();
      })
      ..gestureSettings = MediaQuery.maybeGestureSettingsOf(context)
      ..multitouchDragStrategy = behavior.getMultitouchDragStrategy(context)
      ..velocityTrackerBuilder = behavior.velocityTrackerBuilder(context);
  }

  TabController _tabsOf(ItemType kind) {
    final count = widget.tabs[kind]!.length;
    final kept = _tabs[kind];
    if (kept != null && kept.length == count) return kept;
    if (kept != null) {
      // What was drawn last still paints from it until this frame is done.
      WidgetsBinding.instance.addPostFrameCallback((_) => kept.dispose());
    }
    final page = [_here, ?_beside].where((p) => p.kind == kind).firstOrNull;
    return _tabs[kind] = TabController(
      length: count,
      initialIndex: page == null ? 0 : _indexOf(page).clamp(0, count - 1),
      animationDuration: ShioriMotion.of(context, ShioriMotion.enter),
      vsync: this,
    );
  }

  Widget _row(ItemType kind) {
    final words = widget.words(kind);
    if (words == null) return const SizedBox.shrink();
    final after = widget.after;
    Widget row = ShioriTabBar(
      controller: _tabsOf(kind),
      onTap: (i) {
        final to = (kind: kind, tab: widget.tabs[kind]![i]);
        if (to == _here) return;
        setState(() => _go(to));
        widget.onTurned(to);
      },
      tabs: words,
    );
    if (after != null) {
      row = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // A row of tabs takes all the room it is given.
          Flexible(child: IntrinsicWidth(child: row)),
          after(kind),
        ],
      );
    }
    return OffWhileSelecting(
      selecting: widget.turning == KindTurning.off,
      child: Align(alignment: AlignmentDirectional.centerStart, child: row),
    );
  }

  @override
  Widget build(BuildContext context) {
    final here = _here, beside = _beside;
    for (final page in [?beside, here]) {
      _build(page);
    }
    final near = {here, ?beside, ..._neighbors};
    // A tab gone for the time of a search comes back as it was left.
    _pages.removeWhere((page, _) => !widget.tabs.containsKey(page.kind));
    for (final page in _pages.keys.toList()) {
      if (_pages.length <= widget.keep) break;
      if (!near.contains(page)) _pages.remove(page);
    }
    final crosses = beside != null && beside.kind != here.kind;
    final side = _moved.value < 0 ? -1 : 1;
    final turns = widget.turning != KindTurning.off;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) {
        for (final drag in _drags) {
          if (turns) drag.addPointer(event);
        }
      },
      onPointerPanZoomStart: (event) {
        for (final drag in _drags) {
          if (turns) drag.addPointerPanZoom(event);
        }
      },
      onPointerMove: (event) {
        for (final drag in _drags) {
          drag.foresee(event);
        }
      },
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (final kind in widget.tabs.keys)
              if (_pages.keys.any((page) => page.kind == kind))
                _Place(
                  key: ValueKey(kind),
                  moved: crosses ? _moved : null,
                  side: side,
                  beside: kind != here.kind,
                  inSight: kind == here.kind || kind == beside?.kind,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _row(kind),
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            for (final MapEntry(key: page, value: built)
                                in _pages.entries)
                              if (page.kind == kind)
                                _Place(
                                  key: ValueKey(page.tab),
                                  moved: crosses ? null : _moved,
                                  side: side,
                                  beside: page != here,
                                  inSight: page == here || page == beside,
                                  child: _Kept(
                                    shown: page == here,
                                    awake: near.contains(page),
                                    aside: _aside,
                                    child: built.child,
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// A drag of the pages that hears of each move before what lies under the
/// fingers does, and may take them first.
abstract class _PageDrag extends FingerDrag {
  _PageDrag({super.debugOwner, super.supportedDevices});

  Offset _moved = Offset.zero;

  /// Whether fingers moved by [by] are taken from a list under them.
  bool takesFirst(Offset by);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (fingers == 0) _moved = Offset.zero;
    super.addAllowedPointer(event);
  }

  void foresee(PointerMoveEvent event) {
    if (!tracks(event.pointer)) return;
    _moved += event.delta;
    final across = _moved.dx.abs();
    if (across > computeHitSlop(event.kind, gestureSettings) &&
        across > _moved.dy.abs() &&
        takesFirst(_moved)) {
      resolve(GestureDisposition.accepted);
    }
  }
}

/// Leaves the finger to a sideways list under it, but takes it first where that
/// list stands at its end or the finger began at the screen's edge.
class _OneFinger extends _PageDrag {
  _OneFinger({required this.atEdge, super.debugOwner})
    : super(
        // Not a mouse, which selects and drags things.
        supportedDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.trackpad,
        },
      );

  /// Whether a finger that begins at [x] is at an edge.
  final bool Function(double x) atEdge;

  var _lists = const <ScrollPosition>[];
  bool _fromEdge = false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    final under = HitTestResult();
    WidgetsBinding.instance.hitTestInView(under, event.position, event.viewId);
    _lists = [
      for (final HitTestEntry(:target) in under.path)
        // Left there by [AppScrollBehavior].
        if (target case RenderMetaData(metaData: final ScrollController list)
            when list.positions.length == 1)
          list.position,
    ];
    _fromEdge = atEdge(event.localPosition.dx);
    super.addAllowedPointer(event);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _lists = const [];
    super.didStopTrackingLastPointer(pointer);
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) =>
      fingers < 2 &&
      super.hasSufficientGlobalDistanceToAccept(
        pointerDeviceKind,
        deviceTouchSlop,
      );

  @override
  bool takesFirst(Offset by) =>
      fingers == 1 &&
      _lists.isNotEmpty &&
      !_lists.any((list) => _keeps(list, by.dx));

  /// Whether [list] moves on with a finger that went [by]. The months of a
  /// calendar turn from the screen's edge too.
  bool _keeps(ScrollPosition list, double by) {
    if (_fromEdge && list is! PageMetrics) return false;
    return (list.axisDirection == AxisDirection.right) == by < 0
        ? list.extentAfter > 1
        : list.extentBefore > 1;
  }
}

class _TwoFingers extends _PageDrag {
  _TwoFingers({super.debugOwner})
    : super(supportedDevices: const {PointerDeviceKind.touch});

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) =>
      fingers > 1 &&
      super.hasSufficientGlobalDistanceToAccept(
        pointerDeviceKind,
        deviceTouchSlop,
      );

  @override
  bool takesFirst(Offset by) => fingers > 1;
}

/// [child] in its place, or on its way to it or from it.
class _Place extends StatelessWidget {
  const _Place({
    super.key,
    required this.moved,
    required this.side,
    required this.beside,
    required this.inSight,
    required this.child,
  });

  /// How far the pages have moved on, null while this one doesn't.
  final Animation<double>? moved;

  /// Where the page [beside] the one shown lies: 1 after it, -1 before it.
  final int side;
  final bool beside;
  final bool inSight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final way = Directionality.of(context) == TextDirection.rtl ? -side : side;
    final moved = this.moved;
    return Offstage(
      offstage: !inSight,
      child: AnimatedBuilder(
        animation: moved ?? kAlwaysDismissedAnimation,
        builder: (context, child) {
          // Coming to rest a little past its place shows an empty strip.
          final gone = moved == null
              ? 0.0
              : (moved.value * side).clamp(0.0, 1.0);
          return FractionalTranslation(
            translation: moved == null
                ? Offset.zero
                : Offset(way * (beside ? 1 - gone : -gone), 0),
            child: child,
          );
        },
        child: RepaintBoundary(child: child),
      ),
    );
  }
}

/// A page as it is kept: [shown] in its place, or [awake] and ready for a
/// finger to turn to it.
class _Kept extends StatelessWidget {
  const _Kept({
    required this.shown,
    required this.awake,
    required this.aside,
    required this.child,
  });

  final bool shown;
  final bool awake;
  final ScrollController aside;
  final Widget child;

  @override
  Widget build(BuildContext context) => TickerMode(
    enabled: awake,
    // A title on two pages must fly from the one in sight only.
    child: HeroMode(
      enabled: shown,
      child: ExcludeFocus(
        excluding: !shown,
        child: PrimaryScrollController(
          controller:
              (shown ? PrimaryScrollController.maybeOf(context) : null) ??
              aside,
          child: StillWhileHidden(child: child),
        ),
      ),
    ),
  );
}
