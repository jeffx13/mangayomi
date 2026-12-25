import 'package:mangayomi/modules/book_reader/book_themes.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Where the card is and how tall: gestures change it, [LookupCardFrame] draws
/// it.
class CardMotion extends ChangeNotifier {
  CardMotion(
    TickerProvider vsync, {
    required this.duration,
    required this.onLeaving,
    required this.onGone,
  }) : _offset = AnimationController.unbounded(vsync: vsync),
       _room = AnimationController.unbounded(vsync: vsync);

  /// None where motion is reduced.
  final Duration Function() duration;

  /// As the card starts to close, and once it has.
  final VoidCallback onLeaving, onGone;

  /// Toward its edge; a drag moves it each frame without a rebuild.
  final AnimationController _offset;

  /// The height allowed while [_moving], from [_rest] to [_most].
  final AnimationController _room;
  bool _moving = false;
  double _rest = 0, _most = 0;

  bool _held = false;
  final _body = GlobalKey();

  /// Its drags move the card where [_pull] says.
  late final ScrollController text = _CardTextController(this);

  bool _top = false;
  bool get top => _top;

  bool _expanded = false;
  bool get expanded => _expanded;

  /// How much of the screen the card's own keyboard takes.
  double _keyboard = 0;

  /// Set when a lookup arrives: the next build picks its edge.
  bool _place = true;
  bool _shown = false;
  bool _closing = false;
  bool _gone = false;

  @override
  void dispose() {
    _gone = true;
    _offset.dispose();
    _room.dispose();
    text.dispose();
    super.dispose();
  }

  void place() => _place = true;

  /// Brings back a card on its way out, for a new lookup.
  void stay() {
    if (!_closing) return;
    _closing = false;
    unawaited(_glide(_offset, 0));
  }

  /// At rest and as short as a lookup begins.
  void reset() {
    _expanded = _moving = false;
    _room.stop();
  }

  void unfold() => _settle(open: !_expanded);

  /// As tall as there is room for.
  void open() {
    if (!_expanded) _settle(open: true);
  }

  /// Slides in from the other edge.
  void flip() {
    _top = !_top;
    notifyListeners();
    _offset.value = _height + _shadow;
    unawaited(_glide(_offset, 0));
  }

  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 41, // just enough not to swing past
  );

  /// What the card's shadow takes beyond its height.
  static const _shadow = 24.0;

  TickerFuture _glide(
    AnimationController what,
    double to, {
    double velocity = 0,
    Tolerance tolerance = const Tolerance(distance: 0.5, velocity: 10),
  }) {
    if (duration() == Duration.zero) {
      what.value = to;
      return TickerFuture.complete();
    }
    return what.animateWith(
      SpringSimulation(
        _spring,
        what.value,
        to,
        velocity,
        snapToEnd: true,
        tolerance: tolerance,
      ),
    );
  }

  /// Closes it, unless a finger catches it or a new lookup arrives first.
  void dismiss([double velocity = 0]) {
    if (_closing) return;
    _closing = true;
    onLeaving();
    _glide(
      _offset,
      _height + _shadow,
      velocity: velocity,
      tolerance: const Tolerance(distance: _shadow, velocity: double.infinity),
    ).then((_) {
      if (_closing && !_gone) onGone();
    });
  }

  double get _height => _body.currentContext?.size?.height ?? 0;

  /// With all of its text, as far as there is room.
  double get _full => math.min(
    _most,
    _height + (text.hasClients ? text.position.maxScrollExtent : 0),
  );

  /// Has the card's height follow [_room], from what it is now.
  void _take() {
    if (_moving) return;
    _room.value = _height;
    if (!_expanded) _rest = _height;
    _moving = true;
    notifyListeners();
  }

  /// Away from its edge the card grows; toward it, it shrinks back and, where
  /// [slide], then slides off.
  void _follow(double dy, {bool slide = false}) {
    _take();
    _held = true;
    _closing = false;
    var toward = _top ? -dy : dy;
    if (toward < 0) {
      final back = math.min(_offset.value, -toward);
      _offset.value -= back;
      toward += back;
      if (toward == 0) return;
      if (_expanded) {
        _room.value = math.min(_room.value - toward, _full);
      } else {
        // How tall it can get is known once the rest of its text is laid out.
        _room.value -= toward;
        _expanded = true;
        notifyListeners();
      }
    } else {
      final less = slide
          ? 0.0
          : math.min(toward, math.max(0.0, _room.value - _rest));
      _room.value -= less;
      _offset.value = math.min(
        _offset.value + toward - less,
        _height + _shadow,
      );
    }
  }

  void _release(double velocity) {
    if (!_held) return;
    _held = false;
    if (_offset.value > 72 || velocity > 700 && _room.value <= _rest + 1) {
      return dismiss(velocity);
    }
    _settle(velocity: velocity);
  }

  /// Rests with all its text or as it was ([open]), else at the nearer of them
  /// to where [velocity] was taking it.
  void _settle({bool? open, double velocity = 0}) {
    _take();
    if (open ?? false) {
      _expanded = true;
      notifyListeners();
    }
    // Once the text is laid out, so its height is known.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (_gone || _held || !_moving) return;
        final left = _room.value - _offset.value - velocity * 0.3;
        if (open == null && left < _rest / 2) return dismiss(velocity);
        final opens = open ?? (_expanded && left > (_rest + _full) / 2);
        if (!opens && text.hasClients && text.offset > 0) {
          final motion = duration();
          motion == Duration.zero
              ? text.jumpTo(0)
              : unawaited(
                  text.animateTo(
                    0,
                    duration: motion,
                    curve: Curves.easeOutCubic,
                  ),
                );
        }
        unawaited(_glide(_offset, 0, velocity: velocity));
        _glide(_room, opens ? _full : _rest, velocity: -velocity).then((_) {
          if (_gone) return;
          _expanded = opens;
          _moving = false;
          notifyListeners();
        });
      })
      ..ensureVisualUpdate();
  }

  /// The card, not the text, takes a drag past the text's end, and one that
  /// grows a card at the bottom before its text scrolls.
  bool _pull(double dy, ScrollMetrics text) {
    final up = dy < 0;
    final takes =
        _offset.value > 0 ||
        (up != _top
            ? (!_top || text.extentBefore == 0) &&
                  (!_expanded || _height < _full - 0.5)
            : (up ? text.extentAfter : text.extentBefore) == 0);
    if (takes) _follow(dy, slide: _top);
    return takes;
  }
}

class _CardTextController extends ScrollController {
  _CardTextController(this.card);
  final CardMotion card;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _CardTextPosition(
    card,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _CardTextPosition extends ScrollPositionWithSingleContext {
  _CardTextPosition(
    this.card, {
    required super.physics,
    required super.context,
    super.oldPosition,
  });
  final CardMotion card;

  /// Whether this drag last moved the card.
  bool _pulled = false;

  @override
  void applyUserOffset(double delta) {
    _pulled = card._pull(delta, this);
    if (!_pulled) super.applyUserOffset(delta);
  }

  @override
  void goBallistic(double velocity) {
    // The finger's speed, the other way.
    final speed = _pulled ? velocity : 0.0;
    if (activity is DragScrollActivity) {
      card._release(card._top ? speed : -speed);
    }
    super.goBallistic(_pulled ? 0 : velocity);
    _pulled = false;
  }
}

/// Scrolls when taller than the card, its foot fading over the padding under
/// it.
class CardText extends StatelessWidget {
  const CardText(this.motion, {super.key, required this.child});

  final CardMotion motion;
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [Colors.black, Colors.black, Colors.transparent],
      stops: [0, r.height > 24 ? 1 - 10 / r.height : 0.5, 1],
    ).createShader(Offset.zero & r.size),
    child: SingleChildScrollView(
      controller: motion.text,
      physics: const AlwaysScrollableScrollPhysics(
        parent: ClampingScrollPhysics(),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 16, 12),
      child: child,
    ),
  );
}

/// The surface: handle, [head], [body] in the room left and, unless the
/// keyboard is up, [foot].
class LookupCardFrame extends StatelessWidget {
  const LookupCardFrame(
    this.motion, {
    super.key,
    required this.lookup,
    required this.edge,
    required this.tall,
    required this.colors,
    required this.head,
    required this.body,
    required this.foot,
  });

  final CardMotion motion;
  final BookLookup lookup;

  /// The reader's choice: `top`, `bottom` or `auto`.
  final String edge;

  /// May rest taller, as a conversation needs.
  final bool tall;
  final BookTheme colors;
  final Widget Function(BuildContext context, {required bool wide}) head, foot;
  final WidgetBuilder body;

  /// The edge chosen, or the half away from the words, unless the card would
  /// cover them there and not at the other.
  bool _atTop(BuildContext context, Size size, EdgeInsets pad) {
    final top = switch (edge) {
      'top' => true,
      'bottom' => false,
      _ => lookup.lower,
    };
    final from = lookup.top, to = lookup.bottom;
    if (from == null || to == null) return top;
    final height = _restingHeight(context, size);
    bool covers(bool atTop) => atTop
        ? from < height + pad.top
        : to > size.height - height - pad.bottom;
    return covers(top) && !covers(!top) ? !top : top;
  }

  /// Its share of the screen, but enough for a sense or two on a low one.
  double _restingHeight(BuildContext context, Size size) {
    final (share, least) = tall ? (0.6, 340.0) : (0.4, 260.0);
    final large = math.max(1, MediaQuery.textScalerOf(context).scale(16) / 16);
    return math.max(
      size.height * share,
      math.min(least * large, size.height * 0.85),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = motion;
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.viewPaddingOf(context);
    // The card stands on its own keyboard, not on that of a sheet over it.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    m._keyboard = ModalRoute.isCurrentOf(context) ?? true
        ? keyboard
        : math.min(m._keyboard, keyboard);
    var slideIn = false;
    if (m._place) {
      m._place = false;
      final top = _atTop(context, size, pad);
      slideIn = !m._shown || top != m._top;
      m._top = top;
      m._shown = true;
    }
    final inset = m._top
        ? pad.top
        : m._keyboard > 0
        ? 0.0
        : pad.bottom;
    // As much of the screen as the reader sees, the inset under it included.
    m._most = math.min(size.height * 0.85, size.height - m._keyboard - pad.top);
    final max = m._expanded
        ? m._most
        : math.min(
            m._most,
            // As much room for its text under the clock as at the bottom.
            _restingHeight(context, size) + math.max(0, inset - pad.bottom),
          );
    if (slideIn) {
      // Start off screen and slide in.
      m._offset.value = max + CardMotion._shadow;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!m._gone) unawaited(m._glide(m._offset, 0));
      });
    }
    return Positioned(
      left: 0,
      right: 0,
      top: m._top ? 0 : null,
      bottom: m._top ? null : m._keyboard,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Theme(
            data: bookPageTheme(context, colors),
            child: AnimatedBuilder(
              animation: m._offset,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, m._top ? -m._offset.value : m._offset.value),
                child: child,
              ),
              // Below the Theme, so everything reads the page's colors.
              child: RepaintBoundary(
                child: Builder(
                  builder: (context) =>
                      _surface(context, max, inset, wide: size.width >= 560),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _surface(
    BuildContext context,
    double max,
    double inset, {
    required bool wide,
  }) {
    final m = motion;
    const radius = Radius.circular(ShioriShape.sheet);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.shiori.color.ink1,
        borderRadius: m._top
            ? const BorderRadius.vertical(bottom: radius)
            : const BorderRadius.vertical(top: radius),
        boxShadow: const [BoxShadow(blurRadius: 10, color: ShioriScrim.shadow)],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: (d) => m._follow(d.delta.dy),
          onVerticalDragEnd: (d) {
            final v = d.velocity.pixelsPerSecond.dy;
            m._release(m._top ? -v : v);
          },
          child: AnimatedBuilder(
            animation: m._room,
            builder: (context, child) => ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: m._moving ? math.max(m._room.value, m._rest) : max,
              ),
              child: child,
            ),
            child: AnimatedSize(
              duration: m.duration(),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Padding(
                key: m._body,
                padding: EdgeInsets.only(
                  top: m._top ? inset : 0,
                  bottom: m._top ? 0 : inset,
                ),
                child: Stack(
                  children: [
                    // The grabber's touch reaches under what the card holds,
                    // which keeps its taps.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: m._top ? null : 0,
                      bottom: m._top ? 0 : null,
                      height: 44,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        excludeFromSemantics: true,
                        onTap: m.unfold,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!m._top) _grabber(context),
                        // Large enough as is: the room goes to the text, which
                        // grows freely.
                        MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.5,
                          child: Builder(
                            builder: (context) => head(context, wide: wide),
                          ),
                        ),
                        Flexible(child: body(context)),
                        // The keyboard leaves the answers no room for them.
                        if (m._keyboard == 0) foot(context, wide: wide),
                        if (m._top) _grabber(context),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _grabber(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: motion.expanded ? l10n.book_lookup_less : l10n.book_lookup_more,
      excludeSemantics: true,
      onTap: motion.unfold,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: motion.unfold,
        child: SizedBox(
          height: 18,
          child: Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.shiori.color.fgMuted.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(ShioriShape.pill),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
