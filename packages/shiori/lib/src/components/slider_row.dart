import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../alphas.dart';
import '../tokens.dart';
import 'setting_changes.dart';

/// [onReset] shows only while the value differs from the default.
class ShioriSliderRow extends StatelessWidget {
  const ShioriSliderRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.onChanged,
    this.onChangeEnd,
    this.valueLabel,
    this.defaultValue,
    this.onReset,
    this.resetTooltip,
    this.stepTooltips,
    this.saveOnEnd = false,
    this.inline = false,
  });

  final String title;

  /// What the setting does, under the title.
  final String? subtitle;
  final IconData? icon;
  final double value;
  final double min;
  final double max;
  final int? divisions;

  /// Null disables the row.
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;

  /// Keeps the value being dragged in the row and calls [onChanged] once,
  /// when the drag ends, for a value that is saved with every change.
  final bool saveOnEnd;

  /// Name, track and value on one line, for a panel that leaves what it
  /// changes in sight. The name takes two lines rather than be cut.
  final bool inline;

  /// How the value reads: "1.5×", "120%". Defaults to the number; an
  /// empty label shows none, for a title that already says the value.
  final String Function(double value)? valueLabel;
  final double? defaultValue;
  final VoidCallback? onReset;

  /// Names the reset button; required with [onReset].
  final String? resetTooltip;

  /// Adds − and + buttons on either side of the slider, one step each, for
  /// a value that is set precisely (a font size); the pair names them.
  final (String decrease, String increase)? stepTooltips;

  @override
  Widget build(BuildContext context) {
    if (saveOnEnd) {
      return _SaveOnEndSlider(
        value: value,
        builder: (shown, live, end) => ShioriSliderRow(
          title: title,
          subtitle: subtitle,
          icon: icon,
          value: shown,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged == null ? null : live,
          onChangeEnd: (v) {
            end(v);
            onChanged?.call(v);
            onChangeEnd?.call(v);
          },
          valueLabel: valueLabel,
          defaultValue: defaultValue,
          onReset: onReset,
          resetTooltip: resetTooltip,
          stepTooltips: stepTooltips,
          inline: inline,
        ),
      );
    }
    final tokens = context.shiori;
    final c = tokens.color;
    final enabled = onChanged != null;
    final tell = ShioriSettingChanges.of(context);
    // Once a drag or a step is over, not for every value on the way.
    void end(double v) {
      tell?.call(title);
      onChangeEnd?.call(v);
    }

    String plain(double v) =>
        v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
    final label = valueLabel?.call(value) ?? plain(value);
    // What a screen reader says: the label, or the number where the title
    // already shows the value.
    String spoken(double v) {
      final text = valueLabel?.call(v) ?? '';
      return text.isEmpty ? plain(v) : text;
    }

    final showReset =
        onReset != null && defaultValue != null && value != defaultValue;
    final fg = enabled ? c.fg : c.fg.withValues(alpha: Alphas.disabled);
    final slider = _DpadSlider(
      enabled: enabled && tokens.density == ShioriDensity.tv,
      step: _step,
      value: value,
      min: min,
      max: max,
      onChanged: (v) {
        onChanged?.call(v);
        end(v);
      },
      child: ShioriSliderSemantics(
        label: title,
        value: value,
        min: min,
        max: max,
        step: _step,
        format: spoken,
        onChanged: onChanged == null
            ? null
            : (v) {
                onChanged?.call(v);
                end(v);
              },
        child: SliderTheme(
          // Dots would only perforate the line.
          data: SliderTheme.of(context).copyWith(
            tickMarkShape: SliderTickMarkShape.noTickMark,
            padding: inline
                ? const EdgeInsets.symmetric(vertical: ShioriSpace.s12)
                : null,
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            label: label.isEmpty ? null : label,
            onChanged: onChanged,
            onChangeEnd: end,
          ),
        ),
      ),
    );
    if (inline) return _line(context, slider, label, fg, end);
    return Padding(
      padding: const EdgeInsets.only(top: ShioriSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            // Always as tall as the reset button, so the slider stays put.
            constraints: const BoxConstraints(
              minHeight: kMinInteractiveDimension,
            ),
            padding: EdgeInsetsDirectional.only(
              start: ShioriSpace.s16,
              end: ShioriSpace.s16 - (showReset ? _besideIcon : 0),
            ),
            child: Row(
              spacing: ShioriSpace.s16,
              children: [
                if (icon != null)
                  Icon(icon, color: c.fgMuted, size: tokens.scaled(24)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      // Read as the slider's name, and its value with it.
                      ExcludeSemantics(
                        child: Text(
                          title,
                          style: tokens.text.body.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: tokens.text.meta.copyWith(color: c.fgMuted),
                        ),
                    ],
                  ),
                ),
                if (label.isNotEmpty)
                  ExcludeSemantics(
                    child: Text(
                      label,
                      style: tokens.text.row.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                if (showReset)
                  IconButton(
                    tooltip: resetTooltip,
                    color: c.fgMuted,
                    onPressed: enabled
                        ? () {
                            tell?.call(title);
                            onReset!();
                          }
                        : null,
                    icon: const Icon(Symbols.restart_alt_rounded),
                  ),
              ],
            ),
          ),
          _withSteps(context, slider, end),
        ],
      ),
    );
  }

  Widget _line(
    BuildContext context,
    Widget slider,
    String label,
    Color fg,
    ValueChanged<double> end,
  ) {
    final tokens = context.shiori;
    final scaler = MediaQuery.textScalerOf(context);
    Widget step(int direction, IconData icon, String tooltip) => IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      iconSize: tokens.scaled(20),
      onPressed: onChanged == null ? null : () => _stepBy(direction, end),
      icon: Icon(icon),
    );
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.density.minTarget),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
        child: LayoutBuilder(
          // The same columns in every row of a panel, so the tracks line up.
          builder: (context, box) => Row(
            children: [
              SizedBox(
                width: math.min(box.maxWidth * .3, scaler.scale(88)),
                child: ExcludeSemantics(
                  child: _whole(title, tokens.text.row.copyWith(color: fg)),
                ),
              ),
              const SizedBox(width: ShioriSpace.s12),
              if (stepTooltips case (final decrease, _))
                step(-1, Symbols.remove_rounded, decrease),
              Expanded(child: slider),
              if (stepTooltips case (_, final increase))
                step(1, Symbols.add_rounded, increase),
              const SizedBox(width: ShioriSpace.s8),
              SizedBox(
                width: math.min(box.maxWidth * .2, scaler.scale(48)),
                child: ExcludeSemantics(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      label,
                      style: tokens.text.row.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// On two lines, and smaller where one word is wider than the column.
  static Widget _whole(String text, TextStyle style) => LayoutBuilder(
    builder: (context, box) {
      final words = TextPainter(
        text: TextSpan(
          text: text.replaceAll(' ', '\n'),
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final longest = words.width.ceilToDouble();
      words.dispose();
      final shown = Text(text, style: style);
      return longest <= box.maxWidth
          ? shown
          : FittedBox(
              alignment: AlignmentDirectional.centerStart,
              fit: BoxFit.scaleDown,
              child: SizedBox(width: longest, child: shown),
            );
    },
  );

  double get _step => (max - min) / (divisions ?? 20);

  /// What a [Slider] and an [IconButton] keep free at their ends.
  static const _besideThumb = 14.0, _besideIcon = 12.0;

  void _stepBy(int direction, ValueChanged<double> end) {
    final next = (value + direction * _step).clamp(min, max);
    if (next == value) return;
    onChanged?.call(next);
    end(next);
  }

  /// The slider's ends, or the signs beside it, stand on the row's margin.
  Widget _withSteps(
    BuildContext context,
    Widget slider,
    ValueChanged<double> end,
  ) {
    final tooltips = stepTooltips;
    if (tooltips == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s16 - _besideThumb,
        ),
        child: slider,
      );
    }
    final enabled = onChanged != null;
    // Said, not taken from around the row: a sheet over the video inherits
    // the player's white icons.
    final color = context.shiori.color.fgMuted;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16 - _besideIcon,
      ),
      child: Row(
        children: [
          IconButton(
            color: color,
            tooltip: tooltips.$1,
            onPressed: enabled && value > min ? () => _stepBy(-1, end) : null,
            icon: const Icon(Symbols.remove_rounded),
          ),
          Expanded(child: slider),
          IconButton(
            color: color,
            tooltip: tooltips.$2,
            onPressed: enabled && value < max ? () => _stepBy(1, end) : null,
            icon: const Icon(Symbols.add_rounded),
          ),
        ],
      ),
    );
  }
}

/// A [Slider] alone reads as a percentage with no name: one node named [label],
/// read by [format].
class ShioriSliderSemantics extends StatelessWidget {
  const ShioriSliderSemantics({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.step,
    required this.format,
    required this.onChanged,
    required this.child,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final double step;
  final String Function(double value) format;

  /// Null disables it.
  final ValueChanged<double>? onChanged;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final set = onChanged;
    double to(double v) => v.clamp(min, max);
    return Semantics(
      container: true,
      slider: true,
      enabled: set != null,
      label: label,
      value: format(to(value)),
      increasedValue: format(to(value + step)),
      decreasedValue: format(to(value - step)),
      onIncrease: set == null ? null : () => set(to(value + step)),
      onDecrease: set == null ? null : () => set(to(value - step)),
      child: ExcludeSemantics(child: child),
    );
  }
}

/// A [Slider] takes all four arrows and traps a remote, so on a TV this takes
/// the focus: Left and Right step.
class _DpadSlider extends StatefulWidget {
  const _DpadSlider({
    required this.enabled,
    required this.step,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.child,
  });

  final bool enabled;
  final double step;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final Widget child;

  @override
  State<_DpadSlider> createState() => _DpadSliderState();
}

class _DpadSliderState extends State<_DpadSlider> {
  bool _focused = false;

  /// The last value sent, until the row rebuilds with it: a held key
  /// repeats faster than frames, and each step must start from the last.
  double? _sent;

  @override
  void didUpdateWidget(_DpadSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sent = null;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final direction = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft => -1,
      LogicalKeyboardKey.arrowRight => 1,
      _ => 0,
    };
    if (direction == 0) return KeyEventResult.ignored;
    final current = _sent ?? widget.value;
    final next = (current + direction * widget.step).clamp(
      widget.min,
      widget.max,
    );
    if (next != current) widget.onChanged(_sent = next);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;
    final accent = context.shiori.color.accent;
    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      onKeyEvent: _onKey,
      child: AnimatedContainer(
        duration: ShioriMotion.fast,
        // The border is always there, transparent at rest, so focusing
        // never moves the slider.
        decoration: BoxDecoration(
          color: _focused
              ? accent.withValues(alpha: Alphas.focus)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(ShioriShape.card),
          border: Border.all(
            color: _focused ? accent : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: ExcludeFocus(child: widget.child),
      ),
    );
  }
}

class _SaveOnEndSlider extends StatefulWidget {
  const _SaveOnEndSlider({required this.value, required this.builder});

  final double value;
  final Widget Function(
    double shown,
    ValueChanged<double> live,
    ValueChanged<double> end,
  )
  builder;

  @override
  State<_SaveOnEndSlider> createState() => _SaveOnEndSliderState();
}

class _SaveOnEndSliderState extends State<_SaveOnEndSlider> {
  double? _dragging;

  @override
  Widget build(BuildContext context) => widget.builder(
    _dragging ?? widget.value,
    (v) => setState(() => _dragging = v),
    (_) => setState(() => _dragging = null),
  );
}
