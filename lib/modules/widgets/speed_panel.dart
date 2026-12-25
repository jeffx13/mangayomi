import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/utils/speed_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A speed: what it is, a slider for it, the way back to the usual one, and
/// behind a button the steps and the ends of the slider.
class SpeedPanel extends ConsumerStatefulWidget {
  const SpeedPanel({
    super.key,
    required this.speed,
    required this.usual,
    required this.onSet,
    this.onDrag,
    this.within = (0.25, 8),
  });

  final ValueListenable<double> speed;

  /// What Reset goes back to.
  final double usual;

  final ValueChanged<double> onSet;

  /// The slowest and the fastest there is at all.
  final (double, double) within;

  /// Each speed the slider passes under a finger; [onSet] is told the last.
  final ValueChanged<double>? onDrag;

  @override
  ConsumerState<SpeedPanel> createState() => _SpeedPanelState();
}

class _SpeedPanelState extends ConsumerState<SpeedPanel> {
  double? _dragged;

  /// Whether the slider's own settings show in its place.
  bool _scale = false;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: ShioriSpace.s4,
      vertical: ShioriSpace.s8,
    ),
    child: AnimatedSize(
      duration: ShioriMotion.of(context, ShioriMotion.standard),
      curve: ShioriMotion.standardCurve,
      alignment: Alignment.bottomCenter,
      child: _scale ? _settings(context) : _slider(context),
    ),
  );

  /// The slider's scale, as far as what plays goes.
  SpeedScale _cut(SpeedScale scale) {
    final (from, to) = widget.within;
    return (
      step: scale.step,
      slowest: scale.slowest.clamp(from, to),
      fastest: scale.fastest.clamp(from, to),
    );
  }

  Widget _slider(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: widget.speed,
    builder: (context, set, _) {
      final tokens = context.shiori;
      final c = tokens.color;
      final l10n = context.l10n;
      final scale = _cut(ref.watch(speedScaleStateProvider));
      final speed = _dragged ?? set;
      final slower = scale.next(speed, faster: false);
      final faster = scale.next(speed, faster: true);
      Widget step(IconData icon, String name, double to, {required bool can}) =>
          IconButton(
            tooltip: name,
            color: c.fgMuted,
            onPressed: can ? () => widget.onSet(to) : null,
            icon: Icon(icon),
          );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: '${l10n.reset}: ${speedText(widget.usual)}',
                color: c.fgMuted,
                onPressed: speed == widget.usual
                    ? null
                    : () => widget.onSet(widget.usual),
                icon: const Icon(Symbols.restart_alt_rounded),
              ),
              Expanded(
                child: ExcludeSemantics(
                  child: Text(
                    speedText(speed),
                    textAlign: TextAlign.center,
                    style: tokens.text.seriesTitle.copyWith(
                      color: c.fg,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.speed_slider,
                color: c.fgMuted,
                onPressed: () => setState(() => _scale = true),
                icon: const Icon(Symbols.tune_rounded),
              ),
            ],
          ),
          Row(
            children: [
              step(
                Symbols.remove_rounded,
                l10n.decrease,
                slower,
                can: slower < speed,
              ),
              Expanded(
                child: Semantics(
                  slider: true,
                  label: l10n.playback_speed,
                  value: speedText(speed),
                  increasedValue: speedText(faster),
                  decreasedValue: speedText(slower),
                  onIncrease: () => widget.onSet(faster),
                  onDecrease: () => widget.onSet(slower),
                  excludeSemantics: true,
                  child: Slider(
                    min: scale.slowest,
                    max: scale.fastest,
                    value: speed.clamp(scale.slowest, scale.fastest),
                    onChanged: (v) {
                      final to = scale.nearest(v);
                      if (to == speed) return;
                      setState(() => _dragged = to);
                      widget.onDrag?.call(to);
                    },
                    onChangeEnd: (v) {
                      setState(() => _dragged = null);
                      widget.onSet(scale.nearest(v));
                    },
                  ),
                ),
              ),
              step(
                Symbols.add_rounded,
                l10n.increase,
                faster,
                can: faster > speed,
              ),
            ],
          ),
        ],
      );
    },
  );

  static const _steps = [0.05, 0.1, 0.2, 0.25, 0.5];
  static const _slowest = [0.25, 0.5, 0.75, 1.0];
  static const _fastest = [1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 5.0, 6.0, 8.0];

  Widget _settings(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final l10n = context.l10n;
    final SpeedScale(:step, :slowest, :fastest) = _cut(
      ref.watch(speedScaleStateProvider),
    );
    final (from, to) = widget.within;
    bool there(double speed) => speed >= from && speed <= to;
    void set({double? to, double? from, double? by}) {
      final now = ref.read(speedScaleStateProvider);
      ref.read(speedScaleStateProvider.notifier).set((
        step: by ?? now.step,
        slowest: from ?? now.slowest,
        fastest: to ?? now.fastest,
      ));
    }

    Widget row(
      String name,
      List<double> choices,
      double value,
      ValueChanged<double> onSet,
    ) {
      final less = choices.where((v) => v < value).lastOrNull;
      final more = choices.where((v) => v > value).firstOrNull;
      Widget button(IconData icon, String what, double? to) => IconButton(
        tooltip: '$name: $what',
        color: c.fg,
        onPressed: to == null ? null : () => onSet(to),
        icon: Icon(icon),
      );
      return Row(
        children: [
          const SizedBox(width: ShioriSpace.s16),
          Expanded(
            child: Text(name, style: tokens.text.row.copyWith(color: c.fg)),
          ),
          button(Symbols.remove_rounded, l10n.decrease, less),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: ShioriSpace.s48),
            child: Text(
              speedText(value),
              textAlign: TextAlign.center,
              style: tokens.text.row.copyWith(
                color: c.fg,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          button(Symbols.add_rounded, l10n.increase, more),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              color: c.fg,
              onPressed: () => setState(() => _scale = false),
              icon: const BackButtonIcon(),
            ),
            Expanded(
              child: Text(
                l10n.speed_slider,
                style: tokens.text.section.copyWith(color: c.fg),
              ),
            ),
          ],
        ),
        row(l10n.speed_step, _steps, step, (v) => set(by: v)),
        row(
          l10n.speed_slowest,
          [..._slowest.where(there)],
          slowest,
          (v) => set(from: v),
        ),
        row(
          l10n.speed_fastest,
          [..._fastest.where(there)],
          fastest,
          (v) => set(to: v),
        ),
      ],
    );
  }
}
