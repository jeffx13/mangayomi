import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_settings_controls.dart';
import 'package:mangayomi/modules/widgets/text_lines_height.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

String _hex(int argb) =>
    '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

int _argb(String hex) => 0xFF000000 | int.parse(hex.substring(1), radix: 16);

class BookThemePicker extends ConsumerWidget {
  const BookThemePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    void set(void Function(BookReaderOptions o) change) =>
        ref.read(bookReaderOptionsProvider.notifier).set(change);
    final l10n = context.l10n;
    final themeNames = {
      'auto': l10n.book_theme_auto,
      'white': l10n.book_theme_white,
      'paper': l10n.book_theme_paper,
      'calm': l10n.book_theme_calm,
      'focus': l10n.book_theme_focus,
      'quiet': l10n.book_theme_quiet,
      'night': l10n.book_theme_night,
      'custom': l10n.book_theme_custom,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Each theme in its own colors, the row as tall as their labels.
        SizedBox(
          height: 68 + textLinesHeight(context, context.shiori.text.meta, 1),
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final id in themeNames.keys)
                _ThemeSwatch(
                  label: themeNames[id]!,
                  colors: o.colorsOf(id),
                  auto: id == 'auto'
                      ? (
                          o.colorsOf(o.lightTheme).bg,
                          o.colorsOf(o.darkTheme).bg,
                        )
                      : null,
                  selected: o.theme == id,
                  onTap: () => set((x) => x.theme = id),
                ),
            ],
          ),
        ),
        if (o.theme == 'auto')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: _AutoTheme(
                    label: l10n.theme_light,
                    value: o.lightTheme,
                    names: themeNames,
                    colorsOf: o.colorsOf,
                    onSelected: (id) => set((x) => x.lightTheme = id),
                  ),
                ),
                const SizedBox(width: ShioriSpace.s8),
                Expanded(
                  child: _AutoTheme(
                    label: l10n.theme_dark,
                    value: o.darkTheme,
                    names: themeNames,
                    colorsOf: o.colorsOf,
                    onSelected: (id) => set((x) => x.darkTheme = id),
                  ),
                ),
              ],
            ),
          ),
        if (o.theme == 'custom' ||
            o.theme == 'auto' && {o.lightTheme, o.darkTheme}.contains('custom'))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: NovelColorPicker(
                    label: l10n.background,
                    color: _hex(o.customBg),
                    onColorChanged: (c) => set((x) => x.customBg = _argb(c)),
                  ),
                ),
                const SizedBox(width: ShioriSpace.s8),
                Expanded(
                  child: NovelColorPicker(
                    label: l10n.text,
                    color: _hex(o.customFg),
                    onColorChanged: (c) => set((x) => x.customFg = _argb(c)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AutoTheme extends StatelessWidget {
  const _AutoTheme({
    required this.label,
    required this.value,
    required this.names,
    required this.colorsOf,
    required this.onSelected,
  });

  final String label;
  final String value;
  final Map<String, String> names;
  final BookTheme Function(String id) colorsOf;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    Widget page(String id) => Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: colorsOf(id).bg,
        borderRadius: BorderRadius.circular(ShioriShape.cover),
        border: Border.all(color: tokens.color.hairline, width: 1.5),
      ),
    );
    return PopupMenuButton<String>(
      tooltip: label,
      initialValue: value,
      onSelected: onSelected,
      borderRadius: BorderRadius.circular(ShioriShape.card),
      itemBuilder: (_) => [
        for (final MapEntry(key: id, value: name) in names.entries)
          if (id != 'auto')
            PopupMenuItem(
              value: id,
              child: Row(
                children: [
                  page(id),
                  const SizedBox(width: ShioriSpace.s12),
                  Text(name),
                ],
              ),
            ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s12,
          vertical: ShioriSpace.s8,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: tokens.color.hairline),
          borderRadius: BorderRadius.circular(ShioriShape.card),
        ),
        child: Row(
          children: [
            page(value),
            const SizedBox(width: ShioriSpace.s8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.text.meta.copyWith(
                      color: tokens.color.fgMuted,
                    ),
                  ),
                  Text(
                    names[value] ?? value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Symbols.arrow_drop_down_rounded, size: 20),
          ],
        ),
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({
    required this.label,
    required this.colors,
    required this.auto,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final BookTheme colors;

  /// The two pages Auto goes between, for its swatch.
  final (Color, Color)? auto;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.shiori.color;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(ShioriShape.card),
          onTap: onTap,
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.bg,
                  gradient: switch (auto) {
                    (final light, final dark) => LinearGradient(
                      colors: [light, light, dark, dark],
                      stops: const [0, 0.5, 0.5, 1],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    null => null,
                  },
                  borderRadius: BorderRadius.circular(ShioriShape.card),
                  border: Border.all(
                    color: selected ? c.fg : c.hairline,
                    width: selected ? 3 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: selected
                    // On a disc of its own, to show on both halves of Auto.
                    ? CircleAvatar(
                        radius: 14,
                        backgroundColor: c.fg,
                        foregroundColor: c.ink0,
                        child: const Icon(Symbols.check_rounded, size: 20),
                      )
                    : auto != null
                    ? null
                    : Text(
                        'Aa',
                        style: context.shiori.text.section.copyWith(
                          color: colors.fg,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
              const SizedBox(height: 4),
              Text(label, style: context.shiori.text.meta),
            ],
          ),
        ),
      ),
    );
  }
}
