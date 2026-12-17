import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/widgets/novel_settings_controls.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// The Aa panel: theme, size, font, layout and the status line. Changes
/// apply to the page immediately.
void showBookOptions(
  BuildContext context, {
  required bool web,
  required bool chinese,
}) {
  unawaited(
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      barrierColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.92,
        builder: (context, scroll) =>
            BookOptions(scroll: scroll, web: web, chinese: chinese),
      ),
    ),
  );
}

String _hex(int argb) =>
    '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

int _argb(String hex) => 0xFF000000 | int.parse(hex.substring(1), radix: 16);

/// The panel's options; Settings shows them too.
class BookOptions extends ConsumerWidget {
  const BookOptions({super.key, this.scroll, this.web, this.chinese});
  final ScrollController? scroll;

  /// Whether the open book is a web novel; null in Settings, for both kinds.
  final bool? web;

  /// Whether the open book is Chinese; null in Settings, for both kinds.
  final bool? chinese;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final notifier = ref.read(bookReaderOptionsProvider.notifier);
    void set(void Function(BookReaderOptions o) change) => notifier.set(change);
    final l10n = context.l10n;
    final kinds = web == null ? const [false, true] : [web!];
    final views = {for (final kind in kinds) o.view(kind)};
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
    final scheme = Theme.of(context).colorScheme;
    // A letter is taller than it is wide, and would make an oval.
    final round = IconButton.styleFrom(
      fixedSize: const Size.square(44),
      padding: EdgeInsets.zero,
    );

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
      child: Text(
        text,
        style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
      ),
    );

    Widget chips(List<Widget> chips) => SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final chip in chips)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: chip,
            ),
        ],
      ),
    );

    Widget choice<T>(
      T value,
      Map<T, String> labels,
      void Function(T) onSelected,
    ) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        segments: [
          for (final e in labels.entries)
            ButtonSegment(
              value: e.key,
              // Smaller rather than cut short.
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(e.value, softWrap: false),
              ),
            ),
        ],
        selected: {value},
        onSelectionChanged: (s) => onSelected(s.first),
      ),
    );

    Widget toggle(String title, bool value, void Function(bool) onChanged) =>
        SwitchListTile(
          dense: true,
          title: Text(title),
          value: value,
          onChanged: onChanged,
        );

    Widget slider(
      String title,
      double value,
      double min,
      double max,
      int divisions,
      String label,
      void Function(double) onChanged,
    ) => ListTile(
      dense: true,
      // The value beside the title, so every track is as long.
      title: Row(
        children: [
          Expanded(child: Text(title)),
          Text(label),
        ],
      ),
      subtitle: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        semanticFormatterCallback: (_) => '$title: $label',
        onChanged: onChanged,
      ),
    );

    return ListView(
      controller: scroll,
      padding: web == null
          ? pageInsets(context) + const EdgeInsets.symmetric(vertical: 8)
          : EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
      children: [
        // Settings has it, and the lookup's options, in tabs of their own.
        if (web != null) const ReaderScreenBrightnessRow(),
        // Themes, each drawn in its own colors, as tall as their labels
        SizedBox(
          height: 68 + MediaQuery.textScalerOf(context).scale(16),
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
        // Size
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              IconButton.filledTonal(
                style: round,
                tooltip: l10n.decrease,
                icon: const Text(
                  'A',
                  // shiori: a small and a large A stand for the text size
                  style: TextStyle(fontSize: 14),
                  textScaler: TextScaler.noScaling,
                ),
                onPressed: o.fontSize <= 50
                    ? null
                    : () => set((x) => x.fontSize -= 10),
              ),
              Expanded(
                child: TextButton(
                  onPressed: () => set((x) => x.fontSize = 100),
                  child: Text('${o.fontSize}%'),
                ),
              ),
              IconButton.filledTonal(
                style: round,
                tooltip: l10n.increase,
                icon: const Text(
                  'A',
                  // shiori: a small and a large A stand for the text size
                  style: TextStyle(fontSize: 22),
                  textScaler: TextScaler.noScaling,
                ),
                onPressed: o.fontSize >= 300
                    ? null
                    : () => set((x) => x.fontSize += 10),
              ),
            ],
          ),
        ),
        // Fonts, each name in its own face
        if (chinese != true) ...[
          heading(l10n.book_font),
          chips([
            for (final f in bookFonts)
              ChoiceChip(
                label: Text(
                  f.css == 'original' ? l10n.book_font_original : f.label,
                  style: TextStyle(fontFamily: f.family),
                ),
                selected: o.font == f.css,
                onSelected: (_) => set((x) => x.font = f.css),
              ),
          ]),
        ],
        if (chinese != false) ...[
          heading(chinese == null ? l10n.book_font_zh : l10n.book_font),
          chips([
            for (final f in chineseFonts)
              _ChineseFontChip(f, deletable: chinese == null),
          ]),
        ],
        // Views and movement
        for (final kind in kinds) ...[
          heading(
            web != null
                ? l10n.book_view
                : kind
                ? l10n.book_view_web
                : l10n.book_view_books,
          ),
          choice(o.view(kind), {
            'paged': l10n.book_view_pages,
            'scrolled': l10n.book_view_scroll,
          }, (v) => set((x) => kind ? x.webView = v : x.bookView = v)),
        ],
        if (views.contains('scrolled'))
          toggle(
            l10n.book_stop_at_chapter_ends,
            o.stopAtChapterEnds,
            (v) => set((x) => x.stopAtChapterEnds = v),
          ),
        if (views.contains('paged')) ...[
          heading(l10n.book_page_turn),
          choice(o.pageTurn, {
            'slide': l10n.book_turn_slide,
            'curl': l10n.book_turn_curl,
            'fade': l10n.book_turn_fade,
            'none': l10n.book_turn_none,
          }, (v) => set((x) => x.pageTurn = v)),
          toggle(
            l10n.book_two_pages,
            o.spread == 'auto',
            (v) => set((x) => x.spread = v ? 'auto' : 'off'),
          ),
        ],
        heading(l10n.book_taps),
        choice(o.taps, {
          'margins': l10n.book_taps_margins,
          'forward': l10n.book_taps_forward,
          'none': l10n.book_taps_none,
        }, (v) => set((x) => x.taps = v)),
        // Text
        heading(l10n.book_layout),
        slider(
          l10n.book_line_spacing,
          o.lineHeight == 0 ? 1.0 : o.lineHeight,
          1.0,
          2.4,
          14,
          o.lineHeight == 0
              ? l10n.book_as_book
              : o.lineHeight.toStringAsFixed(1),
          (v) => set(
            (x) => x.lineHeight = v <= 1.0
                ? 0
                : double.parse(v.toStringAsFixed(1)),
          ),
        ),
        slider(
          l10n.book_margins,
          o.margin.toDouble(),
          0,
          20,
          20,
          '${o.margin}%',
          (v) {
            set((x) => x.margin = v.round());
          },
        ),
        slider(
          l10n.book_line_length,
          o.maxWidth == 0 ? 1300 : o.maxWidth.toDouble(),
          400,
          1300,
          18,
          o.maxWidth == 0 ? '∞' : '${o.maxWidth}',
          (v) => set((x) => x.maxWidth = v >= 1300 ? 0 : v.round()),
        ),
        slider(
          l10n.book_character_spacing,
          o.letterSpacing,
          -0.05,
          0.2,
          25,
          o.letterSpacing.toStringAsFixed(2),
          (v) =>
              set((x) => x.letterSpacing = double.parse(v.toStringAsFixed(2))),
        ),
        slider(
          l10n.book_word_spacing,
          o.wordSpacing,
          -0.1,
          0.5,
          30,
          o.wordSpacing.toStringAsFixed(2),
          (v) => set((x) => x.wordSpacing = double.parse(v.toStringAsFixed(2))),
        ),
        heading(l10n.book_paragraphs),
        choice(o.paragraphs, {
          'book': l10n.book_as_book,
          'indent': l10n.book_paragraphs_indent,
          'spaced': l10n.book_paragraphs_spaced,
        }, (v) => set((x) => x.paragraphs = v)),
        toggle(l10n.book_justify, o.justify, (v) => set((x) => x.justify = v)),
        toggle(
          l10n.book_hyphenate,
          o.hyphenate,
          (v) => set((x) => x.hyphenate = v),
        ),
        toggle(l10n.book_bold, o.bold, (v) => set((x) => x.bold = v)),
        if (web != true)
          toggle(
            l10n.book_publisher_styles,
            o.publisherStyles,
            (v) => set((x) => x.publisherStyles = v),
          ),
        toggle(
          l10n.book_horizontal_text,
          o.horizontal,
          (v) => set((x) => x.horizontal = v),
        ),
        toggle(
          l10n.book_line_guide,
          o.lineGuide,
          (v) => set((x) => x.lineGuide = v),
        ),
        // Status line
        heading(l10n.book_status_line),
        toggle(
          switch (web) {
            true => l10n.chapter_number,
            false => l10n.book_show_page,
            null => l10n.book_show_place,
          },
          o.showPage,
          (v) => set((x) => x.showPage = v),
        ),
        toggle(
          l10n.book_show_pages_left,
          o.showPagesLeft,
          (v) => set((x) => x.showPagesLeft = v),
        ),
        toggle(
          l10n.book_show_time_left,
          o.showTimeLeft,
          (v) => set((x) => x.showTimeLeft = v),
        ),
        toggle(
          l10n.book_show_percent,
          o.showPercent,
          (v) => set((x) => x.showPercent = v),
        ),
        if (web != null) ...[heading(l10n.book_lookup), const LookupSettings()],
        const SizedBox(height: 8),
        const Center(child: _ResetButton()),
      ],
    );
  }
}

/// A typeface for Chinese books, downloaded when it is picked if it isn't on
/// this device yet.
class _ChineseFontChip extends ConsumerStatefulWidget {
  const _ChineseFontChip(this.font, {required this.deletable});
  final ChineseFont font;

  /// Whether a downloaded one can be deleted here.
  final bool deletable;

  @override
  ConsumerState<_ChineseFontChip> createState() => _ChineseFontChipState();
}

class _ChineseFontChipState extends ConsumerState<_ChineseFontChip> {
  static final _noProgress = ValueNotifier<double?>(null);

  late final _options = ref.read(bookReaderOptionsProvider.notifier);
  late final _id = widget.font.id;
  late final _file = widget.font.file;
  late bool _here = _file == null;

  @override
  void initState() {
    super.initState();
    _file?.changed.addListener(_look);
    _look();
  }

  @override
  void dispose() {
    _file?.changed.removeListener(_look);
    super.dispose();
  }

  Future<void> _look() async {
    final size = await _file?.size().then<int?>(
      (s) => s,
      onError: (Object _) => null,
    );
    if (mounted) setState(() => _here = _file == null || size != null);
  }

  Future<void> _pick() async {
    final failed = context.l10n.book_font_failed;
    final options = _options;
    if (_file case final file? when !_here) {
      if (file.progress.value != null) return;
      try {
        await file.download();
      } catch (e) {
        debugPrint('font download: $e');
        botToast(failed);
        return;
      }
    }
    options.set((o) => o.fontZh = _id);
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final file = _file!;
    final confirmed = await showShioriConfirm(
      context,
      title: widget.font.label,
      message: l10n.book_font_delete_msg(
        file.downloadBytes.formattedFileSize(),
      ),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed) return;
    _options.set((o) {
      if (o.fontZh == _id) o.fontZh = 'original';
    });
    await file.delete();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = ref.watch(
      bookReaderOptionsProvider.select((o) => o.fontZh == _id),
    );
    final name = _id == 'original'
        ? l10n.book_font_original
        : widget.font.label;
    final size = _file?.downloadBytes.formattedFileSize();
    return ValueListenableBuilder<double?>(
      valueListenable: _file?.progress ?? _noProgress,
      builder: (context, progress, _) => InputChip(
        avatar: progress != null
            ? CircularProgressIndicator(
                value: progress == 0 ? null : progress,
                strokeWidth: 2,
              )
            : _here
            ? null
            : const Icon(Symbols.download_rounded),
        label: Text(_here ? name : '$name · $size'),
        selected: selected && _here,
        onSelected: (_) => _pick(),
        onDeleted: widget.deletable && _here && _file != null ? _delete : null,
        deleteIcon: const Icon(Symbols.delete_rounded),
        deleteButtonTooltipMessage: l10n.delete,
      ),
    );
  }
}

/// Reset, which turns into Undo until the panel closes.
class _ResetButton extends ConsumerStatefulWidget {
  const _ResetButton();

  @override
  ConsumerState<_ResetButton> createState() => _ResetButtonState();
}

class _ResetButtonState extends ConsumerState<_ResetButton> {
  BookReaderOptions? _before;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final notifier = ref.read(bookReaderOptionsProvider.notifier);
    final before = _before;
    return before == null
        ? TextButton(
            onPressed: () => setState(() => _before = notifier.reset()),
            child: Text(l10n.reset),
          )
        : TextButton.icon(
            icon: const Icon(Symbols.undo_rounded),
            label: Text('${l10n.book_settings_reset} · ${l10n.undo}'),
            onPressed: () {
              notifier.restore(before);
              setState(() => _before = null);
            },
          );
  }
}

/// The theme Auto uses while the system is light, or while it is dark.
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
    final scheme = Theme.of(context).colorScheme;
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
                    color: selected ? scheme.primary : scheme.outlineVariant,
                    width: selected ? 3 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: selected
                    // On a disc of its own, to show on both halves of Auto.
                    ? CircleAvatar(
                        radius: 14,
                        backgroundColor: scheme.primary,
                        foregroundColor: scheme.onPrimary,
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
