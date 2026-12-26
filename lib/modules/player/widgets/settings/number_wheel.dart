import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/player/widgets/tv_player_focusable.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:shiori/shiori.dart';

/// Asks for a number between [from] and [to] on a wheel that opens at
/// [value]; null when canceled.
Future<int?> pickOnWheel(
  BuildContext context, {
  required String title,
  required String Function(int number) label,
  required int value,
  required int from,
  required int to,
  int step = 1,
}) {
  var picked = value.clamp(from, to);
  var turns = 0;
  return _ask(
    context,
    title: title,
    picked: () => picked,
    wheels: (context, setState) => _Wheel(
      autofocus: isTv,
      turns: turns,
      label: label,
      value: picked,
      from: from,
      to: to,
      step: step,
      onChanged: (number) => setState(() => picked = number),
      onTurned: (number) => setState(() {
        turns++;
        picked = number;
      }),
      onAccept: () => Navigator.pop(context, picked),
    ),
  );
}

/// Asks for a time between [from] and [to] seconds on a wheel of minutes and
/// one of seconds, which open at [value]; null when canceled.
Future<int?> pickTime(
  BuildContext context, {
  required String title,
  required int value,
  required int from,
  required int to,
}) {
  var picked = value.clamp(from, to);
  var turns = 0;
  return _ask(
    context,
    title: title,
    picked: () => picked,
    wheels: (context, setState) {
      // A wheel turned past a limit goes back to it.
      void pick(int seconds, {bool turned = false}) => setState(() {
        if (turned) turns++;
        picked = seconds.clamp(from, to);
      });
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ShioriSpace.s8,
        children: [
          _Wheel(
            key: const ValueKey('minutes-wheel'),
            autofocus: isTv,
            turns: turns,
            width: 72,
            label: (minutes) => '$minutes',
            value: picked ~/ 60,
            from: from ~/ 60,
            to: to ~/ 60,
            onChanged: (minutes) => pick(minutes * 60 + picked % 60),
            onTurned: (minutes) =>
                pick(minutes * 60 + picked % 60, turned: true),
            onAccept: () => Navigator.pop(context, picked),
          ),
          Text(':', style: context.shiori.text.seriesTitle),
          _Wheel(
            key: const ValueKey('seconds-wheel'),
            turns: turns,
            width: 72,
            label: (seconds) => '$seconds'.padLeft(2, '0'),
            value: picked % 60,
            from: 0,
            to: 59,
            onChanged: (seconds) => pick(picked - picked % 60 + seconds),
            onTurned: (seconds) =>
                pick(picked - picked % 60 + seconds, turned: true),
            onAccept: () => Navigator.pop(context, picked),
          ),
        ],
      );
    },
  );
}

/// NumberPicker is for a finger only: up, down and OK turn and take it for a
/// remote or keyboard.
class _Wheel extends StatefulWidget {
  const _Wheel({
    super.key,
    required this.label,
    required this.value,
    required this.from,
    required this.to,
    required this.turns,
    required this.onChanged,
    required this.onTurned,
    required this.onAccept,
    this.step = 1,
    this.width = 100,
    this.autofocus = false,
  });

  final String Function(int number) label;
  final int value, from, to, step;
  final double width;
  final bool autofocus;

  /// Counts the turns by key. The wheel is laid anew after each: scrolled to
  /// its new number, it would report the ones it passes.
  final int turns;
  final ValueChanged<int> onChanged, onTurned;
  final VoidCallback onAccept;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  bool _focused = false;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (event is KeyDownEvent && isTvPlayerSelectKey(key)) {
      widget.onAccept();
      return KeyEventResult.handled;
    }
    final step = key == LogicalKeyboardKey.arrowUp
        ? -widget.step
        : key == LogicalKeyboardKey.arrowDown
        ? widget.step
        : 0;
    if (step == 0) return KeyEventResult.ignored;
    final last = widget.to - (widget.to - widget.from) % widget.step;
    final next = (widget.value + step).clamp(widget.from, last);
    if (next != widget.value) widget.onTurned(next);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return Focus(
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ShioriShape.card),
          border: Border.all(
            color: _focused ? tokens.color.accentInk : Colors.transparent,
            width: 2,
          ),
        ),
        child: NumberPicker(
          key: ValueKey(widget.turns),
          value: widget.value,
          minValue: widget.from,
          maxValue: widget.to,
          step: widget.step,
          itemWidth: widget.width,
          haptics: true,
          textStyle: tokens.text.row.copyWith(color: tokens.color.fgMuted),
          selectedTextStyle: tokens.text.seriesTitle.copyWith(
            color: tokens.color.fg,
            fontWeight: FontWeight.w700,
          ),
          textMapper: (number) => widget.label(int.parse(number)),
          onChanged: widget.onChanged,
        ),
      ),
    );
  }
}

Future<int?> _ask(
  BuildContext context, {
  required String title,
  required int Function() picked,
  required StatefulWidgetBuilder wheels,
}) => showDialog<int>(
  context: context,
  builder: (context) => ShioriDialog(
    title: title,
    content: Center(heightFactor: 1, child: StatefulBuilder(builder: wheels)),
    actions: [
      ShioriButton.quiet(
        label: context.l10n.cancel,
        onPressed: () => Navigator.pop(context),
      ),
      ShioriButton(
        label: context.l10n.ok,
        onPressed: () => Navigator.pop(context, picked()),
      ),
    ],
  ),
);
