import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// When the subtitles come and how fast they run on, over the video they are
/// set by.
class SubtitleTiming extends StatefulWidget {
  const SubtitleTiming({
    super.key,
    required this.delay,
    required this.speed,
    this.secondMs,
    this.onSecond,
  });

  /// The second line's delay, where it has a timing of its own.
  final int? secondMs;
  final ValueChanged<int>? onSecond;

  /// The player's own, in milliseconds, which hands them to mpv.
  final TextEditingController delay;
  final TextEditingController speed;

  @override
  State<SubtitleTiming> createState() => _SubtitleTimingState();
}

class _SubtitleTimingState extends State<SubtitleTiming> {
  /// As it is read: in seconds, with its sign.
  late final _delay = TextEditingController(text: _delayText);
  late final _speed = TextEditingController(text: _short(_rate));
  late int _secondMs = widget.secondMs ?? 0;
  late final _second = TextEditingController(text: _signed(_secondMs));

  int get _ms => int.tryParse(widget.delay.text) ?? 0;
  double get _rate => (double.tryParse(widget.speed.text) ?? 1).clamp(0.1, 10);

  String get _delayText => _signed(_ms);

  static String _signed(int ms) => '${ms > 0 ? '+' : ''}${_short(ms / 1000)}';

  static String _short(double value) =>
      value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

  static double? _typed(String text) =>
      double.tryParse(text.trim().replaceFirst(',', '.'));

  void _setDelay(double seconds) {
    widget.delay.text = '${(seconds * 1000).round()}';
    _delay.text = _delayText;
  }

  void _setSecond(double seconds) {
    _secondMs = (seconds * 1000).round();
    _second.text = _signed(_secondMs);
    widget.onSecond!(_secondMs);
  }

  void _setSpeed(double speed) {
    widget.speed.text = speed.clamp(0.1, 10).toStringAsFixed(2);
    _speed.text = _short(_rate);
  }

  @override
  void dispose() {
    _delay.dispose();
    _speed.dispose();
    _second.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SizedBox(width: ShioriSpace.s16),
              Expanded(
                child: Text(
                  l10n.subtitle_timing,
                  style: tokens.text.section.copyWith(color: tokens.color.fg),
                ),
              ),
              IconButton(
                tooltip: l10n.reset,
                color: tokens.color.fgMuted,
                onPressed: () {
                  _setDelay(0);
                  _setSpeed(1);
                  if (widget.onSecond != null) _setSecond(0);
                },
                icon: const Icon(Symbols.restart_alt_rounded),
              ),
              const SizedBox(width: ShioriSpace.s4),
            ],
          ),
          SettingsStepperRow(
            label: l10n.subtitle_delay,
            controller: _delay,
            suffix: 's',
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            onDecrement: () => _setDelay(_ms / 1000 - 0.1),
            onIncrement: () => _setDelay(_ms / 1000 + 0.1),
            onSubmitted: (text) => _setDelay(_typed(text) ?? _ms / 1000),
          ),
          SettingsStepperRow(
            label: l10n.subtitle_speed,
            controller: _speed,
            suffix: '×',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onDecrement: () => _setSpeed(_rate - 0.01),
            onIncrement: () => _setSpeed(_rate + 0.01),
            onSubmitted: (text) => _setSpeed(_typed(text) ?? _rate),
          ),
          if (widget.onSecond != null)
            SettingsStepperRow(
              label: l10n.subtitle_second_delay,
              controller: _second,
              suffix: 's',
              keyboardType: const TextInputType.numberWithOptions(
                signed: true,
                decimal: true,
              ),
              onDecrement: () => _setSecond(_secondMs / 1000 - 0.1),
              onIncrement: () => _setSecond(_secondMs / 1000 + 0.1),
              onSubmitted: (text) =>
                  _setSecond(_typed(text) ?? _secondMs / 1000),
            ),
        ],
      ),
    );
  }
}
