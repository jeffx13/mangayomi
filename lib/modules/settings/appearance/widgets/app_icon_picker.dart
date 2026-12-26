import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// The colors the app icon comes in, the default first. Each has a picture in
/// assets/app_icons, an AppIcon set on iOS and a launcher alias on Android.
const appIconColors = ['blue', 'red', 'persimmon', 'pine'];

const _channel = MethodChannel('com.kodjodevf.mangayomi.app_icon');

/// The platform keeps the choice, so it is this device's alone.
class AppIconPicker extends StatefulWidget {
  const AppIconPicker({super.key});

  @override
  State<AppIconPicker> createState() => _AppIconPickerState();
}

class _AppIconPickerState extends State<AppIconPicker> {
  String? _chosen;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final color = await _channel.invokeMethod<String>('get');
      if (mounted) setState(() => _chosen = color);
    } on PlatformException catch (_) {
    } on MissingPluginException catch (_) {}
  }

  Future<void> _choose(String color, ValueChanged<String>? tell) async {
    final failed = context.l10n.app_icon_failed;
    final title = context.l10n.app_icon;
    try {
      await _channel.invokeMethod<void>('set', color);
      if (!mounted) return;
      if (color != _chosen) tell?.call(title);
      setState(() => _chosen = color);
    } on PlatformException catch (_) {
      botToast(failed);
    } on MissingPluginException catch (_) {
      botToast(failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tell = ShioriSettingChanges.of(context);
    final names = {
      'blue': l10n.color_blue,
      'red': l10n.color_red,
      'persimmon': l10n.color_persimmon,
      'pine': l10n.color_pine,
    };
    // Two to a row once the names would not fit four.
    final columns = MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 2 : 4;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s8,
        vertical: ShioriSpace.s4,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Wrap(
          children: [
            for (final color in appIconColors)
              SizedBox(
                width: constraints.maxWidth / columns,
                child: _IconChoice(
                  color: color,
                  name: names[color]!,
                  selected: _chosen == color,
                  onTap: () => _choose(color, tell),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.color,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String color;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        child: Padding(
          padding: const EdgeInsets.all(ShioriSpace.s4),
          child: Column(
            spacing: ShioriSpace.s4,
            children: [
              Container(
                padding: const EdgeInsets.all(ShioriSpace.s4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(ShioriShape.sheet),
                  border: Border.all(
                    color: selected ? tokens.color.fg : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(ShioriShape.card),
                  child: Image.asset(
                    'assets/app_icons/tabiyomi-$color.png',
                    width: 56,
                    height: 56,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: ShioriSpace.s4,
                children: [
                  if (selected)
                    Icon(
                      Symbols.check_rounded,
                      size: tokens.scaled(14),
                      color: tokens.color.fg,
                    ),
                  Flexible(
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: tokens.text.meta.copyWith(
                        color: selected
                            ? tokens.color.fg
                            : tokens.color.fgMuted,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
