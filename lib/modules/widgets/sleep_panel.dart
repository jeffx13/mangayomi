import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// An end the sleep timer can wait for: its [name] in a box, [said] where it is
/// what was set, and its [place] among others, such as "2 of 12".
typedef SleepStop = ({
  SleepEnd end,
  String name,
  String said,
  String? place,
  Duration? length,
  Duration? left,
});

/// The name of a book for the lock screen, and when the timer [stop]s it.
String withStop(String? book, DateTime? stop) => [
  ?book,
  if (stop != null)
    if (navigatorKey.currentContext case final app?)
      localizedMessage(
        (l10n) => l10n.sleep_stops_at_time(timeOfDay(app, stop)),
      ),
].join(' · ');

/// Minutes at the places of the slider, closer together at first.
const _stops = <int>[
  0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 75, 90, 105, 120, //
];

/// Where [time] stands among [_stops].
double _placeOf(Duration time) {
  final minutes = time.inMilliseconds / Duration.millisecondsPerMinute;
  for (var i = 1; i < _stops.length; i++) {
    if (minutes > _stops[i]) continue;
    final (from, to) = (_stops[i - 1], _stops[i]);
    return i - 1 + (minutes - from) / (to - from);
  }
  return _stops.length - 1;
}

/// The sleep timer: how long is left, how long it was set for and when it
/// stops, each under its name, and what sets it.
class SleepPanel extends ConsumerStatefulWidget {
  const SleepPanel({
    super.key,
    required this.timer,
    required this.stops,
    required this.onSet,
    this.guessed = false,
  });

  final SleepTimer timer;

  /// Whether how far off the ends are is a guess, from the pace of a voice:
  /// told without the seconds.
  final bool guessed;

  /// The ends there are, as far off as they are now.
  final List<SleepStop> Function() stops;

  /// Null turns it off.
  final ValueChanged<Sleep?> onSet;

  @override
  ConsumerState<SleepPanel> createState() => _SleepPanelState();
}

class _SleepPanelState extends ConsumerState<SleepPanel> {
  /// The place in [_stops] the moon is dragged to.
  int? _dragged;

  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // The time of day goes on while nothing plays.
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  /// What is [left] of [sleep].
  String _said(AppLocalizations l10n, Sleep sleep, Duration left) =>
      left == sleep.length || widget.guessed && sleep.end != null
      ? listeningTime(l10n, left)
      : countdown(l10n, left);

  void _setMinutes(int minutes) {
    if (minutes <= 0) return widget.onSet(null);
    ref.read(sleepMinutesStateProvider.notifier).set(minutes);
    widget.onSet(Sleep.after(Duration(minutes: minutes)));
  }

  @override
  Widget build(BuildContext context) {
    final last = Duration(minutes: ref.watch(sleepMinutesStateProvider));
    return ValueListenableBuilder<Sleep?>(
      valueListenable: widget.timer,
      builder: (context, sleep, _) => _build(context, sleep, last),
    );
  }

  Widget _build(BuildContext context, Sleep? sleep, Duration last) {
    final tokens = context.shiori;
    final c = tokens.color;
    final l10n = context.l10n;
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final dragged = switch (_dragged) {
      final at? => Duration(minutes: _stops[at]),
      null => null,
    };
    final shown = dragged == null
        ? sleep
        : dragged == Duration.zero
        ? null
        : Sleep.after(dragged);
    final stops = widget.stops();
    final stopsAt = dragged == null
        ? widget.timer.stopsAt
        : shown == null
        ? null
        : widget.timer.clock().add(dragged);
    final left = shown?.left;
    final facts = [
      _Fact(
        name: l10n.sleep_time_left,
        value: left == null ? '–' : _said(l10n, shown!, left),
        mark: c.accent,
        across: large,
      ),
      _Fact(
        name: l10n.sleep_set_for,
        value: switch (shown?.end) {
          null => listeningTime(l10n, shown?.length ?? last),
          final end =>
            stops.where((s) => s.end == end).firstOrNull?.said ??
                l10n.n_files(1),
        },
        mark: c.accent.withValues(alpha: _setAlpha),
        across: large,
      ),
      _Fact(
        name: l10n.sleep_stops_at,
        value: stopsAt == null ? '–' : timeOfDay(context, stopsAt),
        across: large,
      ),
    ];
    final ends = [
      for (final stop in stops)
        _End(
          stop: stop,
          chosen: dragged == null && sleep?.end == stop.end,
          onTap: () => widget.onSet(
            Sleep.at(stop.end, length: stop.length, left: stop.left),
          ),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s16,
        ShioriSpace.s12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.book_sleep_timer,
                    style: tokens.text.section.copyWith(color: c.fg),
                  ),
                ),
                Switch(
                  value: sleep != null,
                  onChanged: (on) =>
                      widget.onSet(on ? Sleep.after(last) : null),
                ),
              ],
            ),
          ),
          const SizedBox(height: ShioriSpace.s4),
          if (large)
            ...facts
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: ShioriSpace.s8,
              children: [for (final fact in facts) Flexible(child: fact)],
            ),
          _slider(context, shown, left ?? dragged ?? last),
          if (ends.isNotEmpty) ...[
            const SizedBox(height: ShioriSpace.s4),
            Text(l10n.sleep_or_at_end, style: tokens.caption),
            const SizedBox(height: ShioriSpace.s8),
            if (large)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ShioriSpace.s8,
                children: ends,
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: ShioriSpace.s8,
                  children: [for (final end in ends) Expanded(child: end)],
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// [time] is what is left, or would be were the timer on.
  Widget _slider(BuildContext context, Sleep? sleep, Duration time) {
    final c = context.shiori.color;
    final l10n = context.l10n;
    final on = sleep != null;
    final left = _placeOf(time);
    final minutes = time.inMilliseconds / Duration.millisecondsPerMinute;
    final less = _stops.lastIndexWhere((stop) => stop < minutes);
    // Set a moment ago, 30 goes on to 35, not to 30 again.
    final more = _stops.indexWhere((stop) => stop > minutes + 1);
    String said(int minutes) => listeningTime(l10n, Duration(minutes: minutes));
    Widget step(IconData icon, String name, int to, double shift) =>
        Transform.translate(
          // Its sign, not its room for a finger, stands at the panel's edge.
          offset: Offset(
            Directionality.of(context) == TextDirection.rtl ? -shift : shift,
            0,
          ),
          child: IconButton(
            tooltip: name,
            color: c.fgMuted,
            onPressed: to < 1 ? null : () => _setMinutes(_stops[to]),
            icon: Icon(icon),
          ),
        );
    final set = sleep == null || sleep.end != null
        ? null
        : _placeOf(sleep.length!);
    return Row(
      children: [
        step(Symbols.remove_rounded, l10n.decrease, less, -ShioriSpace.s12),
        Expanded(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: left),
            duration: _dragged == null
                ? ShioriMotion.of(context, ShioriMotion.standard)
                : Duration.zero,
            curve: ShioriMotion.standardCurve,
            builder: (context, left, _) => SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 6,
                trackShape: const _SleepTrack(),
                thumbShape: _Moon(
                  lit: sleep?.end == null ? sleep?.share ?? 1 : 1,
                  light: c.accent,
                  dark: c.ink3,
                  glow: on ? 0.3 : 0.12,
                ),
                overlayShape: SliderComponentShape.noOverlay,
                activeTrackColor: on
                    ? c.accent
                    : c.accent.withValues(alpha: 0.5),
                secondaryActiveTrackColor: c.accent.withValues(
                  alpha: _setAlpha,
                ),
                inactiveTrackColor: c.fg.withValues(alpha: 0.13),
              ),
              child: Semantics(
                slider: true,
                label: l10n.sleep_time_left,
                value: sleep?.left == null
                    ? l10n.off
                    : _said(l10n, sleep!, sleep.left!),
                increasedValue: more < 1 ? null : said(_stops[more]),
                decreasedValue: less < 1 ? null : said(_stops[less]),
                onIncrease: more < 1 ? null : () => _setMinutes(_stops[more]),
                onDecrease: less < 1 ? null : () => _setMinutes(_stops[less]),
                excludeSemantics: true,
                child: Slider(
                  max: _stops.length - 1,
                  value: left,
                  secondaryTrackValue: set,
                  onChanged: (at) => setState(() => _dragged = at.round()),
                  onChangeEnd: (at) {
                    setState(() => _dragged = null);
                    _setMinutes(_stops[at.round()]);
                  },
                ),
              ),
            ),
          ),
        ),
        step(Symbols.add_rounded, l10n.increase, more, ShioriSpace.s12),
      ],
    );
  }
}

/// How strong the accent of the time set is beside that of the time left.
const _setAlpha = 0.42;

/// A number under its name, with the [mark] that says which bar it is.
class _Fact extends StatelessWidget {
  const _Fact({
    required this.name,
    required this.value,
    this.mark,
    required this.across,
  });

  final String name, value;
  final Color? mark;

  /// The name before the number rather than over it, for large text.
  final bool across;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final names = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mark case final mark?)
          Container(
            width: 10,
            height: 5,
            margin: const EdgeInsetsDirectional.only(end: 6),
            decoration: ShapeDecoration(
              color: mark,
              shape: const StadiumBorder(),
            ),
          ),
        Flexible(child: Text(name, style: tokens.caption)),
      ],
    );
    final number = Text(
      value,
      style: tokens.text.section.copyWith(
        color: c.fg,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return MergeSemantics(
      child: across
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s4),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: ShioriSpace.s8,
                children: [names, number],
              ),
            )
          : FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [names, number],
              ),
            ),
    );
  }
}

class _End extends StatelessWidget {
  const _End({required this.stop, required this.chosen, required this.onTap});

  final SleepStop stop;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final l10n = context.l10n;
    final shape = BorderRadius.circular(ShioriShape.card);
    final about = [
      ?stop.place,
      if (stop.left case final left?) l10n.sleep_in(listeningTime(l10n, left)),
    ].join(' · ');
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: chosen,
        child: Material(
          color: chosen ? c.chosen : c.fg.withValues(alpha: 0.06),
          borderRadius: shape,
          child: InkWell(
            borderRadius: shape,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: ShioriSpace.s8,
                horizontal: ShioriSpace.s12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(stop.name, style: tokens.text.row.copyWith(color: c.fg)),
                  if (about.isNotEmpty)
                    Text(
                      about,
                      style: tokens.caption.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The two bars, with a dot at the end of the one of the time set.
class _SleepTrack extends RoundedRectSliderTrackShape {
  const _SleepTrack();

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 0,
  }) {
    super.paint(
      context,
      offset,
      parentBox: parentBox,
      sliderTheme: sliderTheme,
      enableAnimation: enableAnimation,
      textDirection: textDirection,
      thumbCenter: thumbCenter,
      secondaryOffset: secondaryOffset,
      isDiscrete: isDiscrete,
      isEnabled: isEnabled,
      additionalActiveTrackHeight: 0,
    );
    if (secondaryOffset == null) return;
    final beyond = secondaryOffset.dx - thumbCenter.dx;
    // Under the moon there is nothing to see of it.
    if ((textDirection == TextDirection.rtl ? -beyond : beyond) <= 0) return;
    context.canvas.drawCircle(
      secondaryOffset,
      sliderTheme.trackHeight! / 2,
      Paint()..color = sliderTheme.activeTrackColor!,
    );
  }
}

/// The moon on the slider: full as the timer is set, dark once it is over.
class _Moon extends SliderComponentShape {
  const _Moon({
    required this.lit,
    required this.light,
    required this.dark,
    required this.glow,
  });

  final double lit, glow;
  final Color light, dark;

  static const _size = 26.0;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(_size);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final disc = Rect.fromCenter(center: center, width: _size, height: _size);
    canvas
      ..drawCircle(
        center,
        _size * 0.7,
        Paint()
          ..color = light.withValues(alpha: glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawOval(disc, Paint()..color = dark)
      ..drawOval(
        disc.deflate(0.6),
        Paint()
          ..color = light.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawPath(moonPhase(disc, lit), Paint()..color = light);
  }
}

/// The lit part of the moon [disc], waning from full to new.
Path moonPhase(Rect disc, double lit) {
  // The lit half, and the edge of the shadow as half an ellipse.
  final edge = disc.width * (0.5 - lit);
  return Path()
    ..moveTo(disc.center.dx, disc.top)
    ..arcTo(disc, -math.pi / 2, -math.pi, false)
    ..arcTo(
      Rect.fromCenter(
        center: disc.center,
        width: edge.abs() * 2,
        height: disc.height,
      ),
      math.pi / 2,
      edge >= 0 ? math.pi : -math.pi,
      false,
    )
    ..close();
}

/// The timer in a bar: a moon with the minutes set last, and while it runs a
/// ring that empties round those left.
class SleepGlyph extends ConsumerWidget {
  const SleepGlyph(this.timer, {super.key});

  final SleepTimer timer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.shiori;
    final c = tokens.color;
    final last = ref.watch(sleepMinutesStateProvider);
    Widget number(String text, {required double size}) => Text(
      text,
      maxLines: 1,
      textScaler: TextScaler.noScaling,
      style: tokens.text.badge.copyWith(
        color: c.fg,
        fontSize: tokens.scaled(size),
        height: 1,
        letterSpacing: -0.3,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    return ValueListenableBuilder<Sleep?>(
      valueListenable: timer,
      builder: (context, sleep, _) {
        if (sleep == null) {
          return SizedBox(
            width: tokens.scaled(40),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Symbols.bedtime_rounded),
                // In the hollow of the moon.
                Positioned(
                  left: tokens.scaled(22),
                  top: tokens.scaled(1),
                  child: number('$last', size: 10.5),
                ),
              ],
            ),
          );
        }
        final minutes = sleep.minutes;
        return SizedBox.square(
          dimension: tokens.scaled(27),
          child: CustomPaint(
            painter: _Ring(
              left: sleep.share,
              color: c.accent,
              track: c.accent.withValues(alpha: 0.22),
            ),
            child: Padding(
              padding: EdgeInsets.all(tokens.scaled(4)),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: minutes == null
                    ? Icon(Symbols.bedtime_rounded, fill: 1, color: c.fg)
                    : number(
                        minutes <= 120
                            ? '$minutes'
                            : context.l10n.duration_hours(
                                (minutes / 60).ceil(),
                              ),
                        size: 11.5,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Ring extends CustomPainter {
  const _Ring({required this.left, required this.color, required this.track});

  final double left;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 2.5;
    final box = (Offset.zero & size).deflate(width / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawOval(box, paint..color = track)
      ..drawArc(
        box,
        -math.pi / 2,
        math.pi * 2 * left,
        false,
        paint..color = color,
      );
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.left != left || old.color != color || old.track != track;
}
