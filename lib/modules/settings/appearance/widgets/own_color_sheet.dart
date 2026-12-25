import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/providers/color_sets.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

const _minLightness = 0.2;
const _maxLightness = 0.8;

/// Picks the user's own color, starting from [initial]; null when dismissed.
Future<Color?> showOwnColorSheet(BuildContext context, Color initial) =>
    showShioriSheet<Color>(
      context,
      title: context.l10n.own_color,
      builder: (_) => _OwnColorPicker(initial: initial),
    );

class _OwnColorPicker extends StatefulWidget {
  const _OwnColorPicker({required this.initial});

  final Color initial;

  @override
  State<_OwnColorPicker> createState() => _OwnColorPickerState();
}

class _OwnColorPickerState extends State<_OwnColorPicker> {
  late Color _color = widget.initial.withValues(alpha: 1);
  late HSLColor _hsl = HSLColor.fromColor(_color);
  late final _hex = TextEditingController(text: _code(_color));
  bool _whole = true;

  static String _code(Color color) => color
      .toARGB32()
      .toRadixString(16)
      .padLeft(8, '0')
      .substring(2)
      .toUpperCase();

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _slide(HSLColor hsl) {
    setState(() {
      _hsl = hsl;
      _color = hsl.toColor();
      _hex.text = _code(_color);
      _whole = true;
    });
  }

  void _type(String text) {
    setState(() {
      _whole = text.length == 6;
      if (!_whole) return;
      _color = Color(0xFF000000 | int.parse(text, radix: 16));
      _hsl = HSLColor.fromColor(_color);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    // A gray has no hue to turn: moving along the hues gives it one.
    final saturation = _hsl.saturation < 0.15 ? 0.6 : _hsl.saturation;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Row(
              spacing: ShioriSpace.s8,
              children: [
                Expanded(child: _Preview(_color, Brightness.light)),
                Expanded(child: _Preview(_color, Brightness.dark)),
              ],
            ),
          ),
          const SizedBox(height: ShioriSpace.s16),
          _ChannelSlider(
            label: l10n.own_color_hue,
            // 360 is 0 again, which would send the thumb back to the start.
            value: _hsl.hue.clamp(0, 359),
            min: 0,
            max: 359,
            spoken: (v) => '${v.round()}°',
            thumb: _color,
            track: [
              for (var hue = 0; hue <= 360; hue += 60)
                HSLColor.fromAHSL(
                  1,
                  hue.toDouble(),
                  saturation,
                  _hsl.lightness.clamp(_minLightness, _maxLightness),
                ).toColor(),
            ],
            onChanged: (hue) => _slide(
              _hsl
                  .withHue(hue)
                  .withSaturation(saturation)
                  .withLightness(
                    _hsl.lightness.clamp(_minLightness, _maxLightness),
                  ),
            ),
          ),
          _ChannelSlider(
            label: l10n.own_color_lightness,
            value: _hsl.lightness.clamp(_minLightness, _maxLightness),
            min: _minLightness,
            max: _maxLightness,
            spoken: (v) => '${(v * 100).round()}%',
            thumb: _color,
            track: [
              for (final lightness in [_minLightness, 0.5, _maxLightness])
                _hsl.withLightness(lightness).toColor(),
            ],
            onChanged: (lightness) => _slide(_hsl.withLightness(lightness)),
          ),
          const SizedBox(height: ShioriSpace.s8),
          TextField(
            controller: _hex,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
              LengthLimitingTextInputFormatter(6),
            ],
            style: tokens.text.body.copyWith(color: tokens.color.fg),
            decoration: InputDecoration(
              labelText: l10n.own_color_hex,
              prefixText: '#',
              helperText: _whole ? null : l10n.own_color_hex_help,
              helperMaxLines: 3,
            ),
            onChanged: _type,
          ),
          const SizedBox(height: ShioriSpace.s16),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            spacing: ShioriSpace.s8,
            overflowSpacing: ShioriSpace.s8,
            children: [
              ShioriButton.quiet(
                label: l10n.cancel,
                onPressed: () => Navigator.of(context).pop(),
              ),
              ShioriButton(
                label: l10n.own_color_use,
                onPressed: _whole
                    ? () => Navigator.of(context).pop(_color)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// How the color looks in one brightness.
class _Preview extends StatelessWidget {
  const _Preview(this.color, this.brightness);

  final Color color;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final scheme = ownColorScheme(color);
    final accent = brightness == Brightness.light
        ? scheme.light.primary
        : scheme.dark.primary;
    final neutrals = ShioriNeutrals.of(brightness);
    Widget pill(Color color, Widget child) => Container(
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(ShioriShape.pill),
      ),
      child: child,
    );
    return Container(
      padding: const EdgeInsets.all(ShioriSpace.s12),
      decoration: BoxDecoration(
        color: neutrals.ground,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        border: Border.all(color: context.shiori.color.hairline),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: ShioriSpace.s8,
        children: [
          pill(
            accent,
            Icon(
              Symbols.play_arrow_rounded,
              fill: 1,
              color: ShioriColors.onFill(accent),
            ),
          ),
          pill(
            ShioriColors.chosenOn(
              accent,
              neutrals.fg,
              neutrals.ground,
              neutrals.base,
            ),
            Text(
              'Aa',
              style: context.shiori.text.row.copyWith(
                color: neutrals.fg,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A slider over one dimension of the color, its track showing where it leads.
class _ChannelSlider extends StatelessWidget {
  const _ChannelSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.track,
    required this.thumb,
    required this.spoken,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final List<Color> track;
  final Color thumb;
  final String Function(double) spoken;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 12,
              trackShape: _GradientTrack(track),
              thumbColor: tokens.color.fg,
              overlayColor: thumb.withValues(alpha: Alphas.tint),
              padding: EdgeInsets.zero,
            ),
            child: SizedBox(
              height: tokens.density.minTarget,
              child: Slider(
                value: value,
                min: min,
                max: max,
                semanticFormatterCallback: spoken,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientTrack extends SliderTrackShape with BaseSliderTrackShape {
  const _GradientTrack(this.colors);

  final List<Color> colors;

  @override
  bool get isRounded => true;

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(rect.height / 2)),
      Paint()
        ..shader = LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: colors,
        ).createShader(rect, textDirection: textDirection),
    );
  }
}
