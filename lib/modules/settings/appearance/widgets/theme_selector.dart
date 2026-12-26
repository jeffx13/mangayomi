import 'dart:math' as math;

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/settings/appearance/widgets/own_color_sheet.dart';
import 'package:mangayomi/providers/color_sets.dart';
import 'package:mangayomi/providers/flex_scheme_color_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';

const _swatch = Size(68, 45);

// Past this a name would take more than the row can give its swatch.
const _maxTextScale = 1.6;

/// The app's color sets, its own and the newest first, the user's color last.
class ThemeSelector extends ConsumerStatefulWidget {
  const ThemeSelector({super.key});

  @override
  ConsumerState<ThemeSelector> createState() => _ThemeSelectorState();
}

class _ThemeSelectorState extends ConsumerState<ThemeSelector> {
  /// Where each set stands in the row; the stored index keeps its own place.
  static final _order = [
    for (var i = defaultSchemeIndex; i < ThemeAA.schemes.length; i++) i,
    for (var i = 0; i < defaultSchemeIndex; i++) i,
  ];

  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final choice = ref.watch(flexSchemeColorStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = context.shiori.text.meta.fontSize!;
    final l10n = context.l10n;
    final tell = ShioriSettingChanges.of(context);
    final scaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _maxTextScale);
    final width =
        context.shiori.scaled(84) *
        math.max<double>(1, scaler.scale(size) / size);
    // Two lines of name under the swatch.
    final height =
        (_swatch.height +
                ShioriSpace.s8 * 2 +
                ShioriSpace.s4 +
                scaler.scale(size) * 3)
            .ceilToDouble();
    // Opens with the set in use in view, the one before it peeking in.
    _controller ??= ScrollController(
      initialScrollOffset: choice.own != null
          ? 0
          : math.max(0, _order.indexOf(choice.index) - 1) * width,
    );
    final stored = settingsRepository.current.themeSeedColor;
    final own = choice.own ?? (stored == null ? null : Color(stored));
    FlexSchemeColor colorsOf(FlexSchemeData scheme) =>
        isDark ? scheme.dark : scheme.light;

    return SizedBox(
      height: height,
      child: Row(
        children: [
          Expanded(
            // A name cut by the line would leave a stroke of a letter.
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) {
                final shown = context.shiori.color.fg.withValues(alpha: 1);
                return LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [shown, shown, shown.withValues(alpha: 0)],
                  stops: [0, 1 - ShioriSpace.s24 / bounds.width, 1],
                ).createShader(
                  bounds,
                  textDirection: Directionality.of(context),
                );
              },
              child: ListView.builder(
                controller: _controller,
                padding: const EdgeInsetsDirectional.only(
                  start: ShioriSpace.s8,
                  end: ShioriSpace.s16,
                ),
                physics: const ClampingScrollPhysics(),
                scrollDirection: Axis.horizontal,
                itemExtent: width,
                itemCount: _order.length,
                itemBuilder: (context, i) {
                  final index = _order[i];
                  final scheme = ThemeAA.schemes[index];
                  final colors = colorsOf(scheme);
                  return _Swatch(
                    name: scheme.name,
                    selected: choice.own == null && choice.index == index,
                    onSelect: () {
                      tell?.call(context.l10n.theme);
                      ref
                          .read(flexSchemeColorStateProvider.notifier)
                          .setTheme(index);
                    },
                    child: _colorsButton(context, colors),
                  );
                },
              ),
            ),
          ),
          const VerticalDivider(
            width: ShioriSpace.s8,
            indent: ShioriSpace.s8,
            endIndent: ShioriSpace.s8,
          ),
          SizedBox(
            width: width,
            child: _Swatch(
              name: context.l10n.own_color,
              selected: choice.own != null,
              onSelect: () async {
                // The light color of a set is the one it is made from.
                final picked = await showOwnColorSheet(
                  context,
                  own ?? ThemeAA.of(choice).light.primary,
                );
                if (picked == null) return;
                tell?.call(l10n.own_color);
                ref
                    .read(flexSchemeColorStateProvider.notifier)
                    .setOwnColor(picked);
              },
              child: own == null
                  ? Container(
                      width: _swatch.width,
                      height: _swatch.height,
                      decoration: BoxDecoration(
                        color: context.shiori.color.ink2,
                        borderRadius: BorderRadius.circular(ShioriShape.cover),
                      ),
                      child: Icon(
                        Symbols.palette_rounded,
                        color: context.shiori.color.fg,
                      ),
                    )
                  : _colorsButton(context, colorsOf(ownColorScheme(own))),
            ),
          ),
          const SizedBox(width: ShioriSpace.s8),
        ],
      ),
    );
  }

  Widget _colorsButton(BuildContext context, FlexSchemeColor colors) =>
      SizedBox.fromSize(
        size: _swatch,
        child: IgnorePointer(
          child: ExcludeFocus(
            child: FlexThemeModeOptionButton(
              flexSchemeColor: colors,
              selected: false,
              unselectedBorder: BorderSide.none,
              backgroundColor: Theme.of(context).colorScheme.surface,
              width: _swatch.width / 2,
              height: _swatch.height / 2,
              padding: EdgeInsets.zero,
              borderRadius: 0,
              onSelect: () {},
              optionButtonPadding: EdgeInsets.zero,
              optionButtonMargin: EdgeInsets.zero,
            ),
          ),
        ),
      );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.name,
    required this.selected,
    required this.onSelect,
    required this.child,
  });

  final String name;
  final bool selected;
  final VoidCallback onSelect;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      onTap: onSelect,
      excludeSemantics: true,
      child: _TvSwatchFocus(
        onSelect: onSelect,
        child: InkWell(
          onTap: onSelect,
          canRequestFocus: !isTv,
          borderRadius: BorderRadius.circular(ShioriShape.card),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s4),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    DecoratedBox(
                      position: DecorationPosition.foreground,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(ShioriShape.cover),
                        border: Border.all(
                          color: selected
                              ? tokens.color.fg
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(ShioriSpace.s4),
                        child: child,
                      ),
                    ),
                    if (selected)
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: tokens.color.fg,
                        child: Icon(
                          Symbols.check_rounded,
                          color: tokens.color.ink0,
                          size: 16,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: ShioriSpace.s4),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ShioriSpace.s4,
                  ),
                  child: Text(
                    name,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: _maxTextScale),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.text.meta.copyWith(
                      color: selected ? tokens.color.fg : tokens.color.fgMuted,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Lets a TV remote focus a swatch; off TV it passes through.
class _TvSwatchFocus extends StatefulWidget {
  const _TvSwatchFocus({required this.child, required this.onSelect});
  final Widget child;
  final VoidCallback onSelect;

  @override
  State<_TvSwatchFocus> createState() => _TvSwatchFocusState();
}

class _TvSwatchFocusState extends State<_TvSwatchFocus> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    if (!isTv) return widget.child;
    return Focus(
      onFocusChange: (f) {
        setState(() => _focused = f);
        if (f && context.mounted && Scrollable.maybeOf(context) != null) {
          Scrollable.ensureVisible(
            context,
            alignment: 0.5,
            duration: ShioriMotion.standard,
          );
        }
      },
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.select ||
                event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.numpadEnter ||
                event.logicalKey == LogicalKeyboardKey.gameButtonA ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          widget.onSelect();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: AnimatedContainer(
        duration: ShioriMotion.fast,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ShioriShape.cover),
          border: Border.all(
            color: _focused ? context.primaryColor : Colors.transparent,
            width: 3,
          ),
        ),
        child: widget.child,
      ),
    );
  }
}
