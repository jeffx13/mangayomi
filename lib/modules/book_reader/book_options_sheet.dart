import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/settings/setting_segments.dart';
import 'package:mangayomi/modules/book_reader/book_font_picker.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_theme_picker.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// Changes apply to the page at once.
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

/// Settings shows these too.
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
    // A letter is taller than it is wide, and would make an oval.
    final color = context.shiori.color;
    final round = IconButton.styleFrom(
      fixedSize: const Size.square(44),
      padding: EdgeInsets.zero,
      foregroundColor: color.fg,
      backgroundColor: color.ink2,
      disabledBackgroundColor: color.ink2,
    );

    Widget group(String title, List<Widget> children) =>
        ShioriSettingsGroup(title: title, children: children);

    Widget toggle(
      String title,
      bool value,
      void Function(bool) onChanged, {
      String? about,
    }) => ShioriSwitchRow(
      title: title,
      subtitle: about,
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
    ) => ShioriSliderRow(
      title: title,
      value: value.clamp(min, max),
      min: min,
      max: max,
      divisions: divisions,
      valueLabel: (_) => label,
      onChanged: onChanged,
    );

    return ListView(
      controller: scroll,
      padding: web == null
          ? pageInsets(context) + const EdgeInsets.symmetric(vertical: 8)
          : EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
      children: [
        if (web != null) const ReaderScreenBrightnessRow(),
        const BookThemePicker(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              IconButton(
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
              IconButton(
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
        BookFontPicker(chinese: chinese),
        group(l10n.book_view, [
          for (final kind in kinds)
            SettingSegments<String>(
              title: web != null
                  ? null
                  : kind
                  ? l10n.book_view_web
                  : l10n.book_view_books,
              below: true,
              value: o.view(kind),
              values: {
                'paged': l10n.book_view_pages,
                'scrolled': l10n.book_view_scroll,
              },
              onChanged: (v) =>
                  set((x) => kind ? x.webView = v : x.bookView = v),
            ),
          if (views.contains('scrolled'))
            toggle(
              l10n.book_stop_at_chapter_ends,
              o.stopAtChapterEnds,
              (v) => set((x) => x.stopAtChapterEnds = v),
            ),
          if (views.contains('paged')) ...[
            SettingSegments<String>(
              title: l10n.book_page_turn,
              below: true,
              value: o.pageTurn,
              values: {
                'slide': l10n.book_turn_slide,
                'curl': l10n.book_turn_curl,
                'fade': l10n.book_turn_fade,
                'none': l10n.book_turn_none,
              },
              onChanged: (v) => set((x) => x.pageTurn = v),
            ),
            toggle(
              l10n.book_two_pages,
              o.spread == 'auto',
              (v) => set((x) => x.spread = v ? 'auto' : 'off'),
            ),
            // Scrolled, a tap turns no page.
            SettingSegments<String>(
              title: l10n.book_taps,
              below: true,
              value: o.taps,
              values: {
                'margins': l10n.book_taps_margins,
                'forward': l10n.book_taps_forward,
                'none': l10n.book_taps_none,
              },
              onChanged: (v) => set((x) => x.taps = v),
            ),
          ],
          toggle(
            l10n.book_translate_paragraphs,
            o.translateParagraphs,
            (v) => set((x) => x.translateParagraphs = v),
            about: l10n.book_translate_paragraphs_about,
          ),
        ]),
        group(l10n.book_layout, [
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
            (v) => set((x) => x.margin = v.round()),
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
            (v) => set(
              (x) => x.letterSpacing = double.parse(v.toStringAsFixed(2)),
            ),
          ),
          slider(
            l10n.book_word_spacing,
            o.wordSpacing,
            -0.1,
            0.5,
            30,
            o.wordSpacing.toStringAsFixed(2),
            (v) =>
                set((x) => x.wordSpacing = double.parse(v.toStringAsFixed(2))),
          ),
          SettingSegments<String>(
            title: l10n.book_paragraphs,
            below: true,
            value: o.paragraphs,
            values: {
              'book': l10n.book_as_book,
              'indent': l10n.book_paragraphs_indent,
              'spaced': l10n.book_paragraphs_spaced,
            },
            onChanged: (v) => set((x) => x.paragraphs = v),
          ),
          toggle(
            l10n.book_justify,
            o.justify,
            (v) => set((x) => x.justify = v),
          ),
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
        ]),
        group(l10n.book_status_line, [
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
        ]),
        if (web != null)
          group(l10n.book_lookup, const [LookupSettings(inSheet: true)]),
        const SizedBox(height: 8),
        const Center(child: _ResetButton()),
      ],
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
