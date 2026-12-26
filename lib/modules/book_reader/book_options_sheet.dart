import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/settings/setting_segments.dart';
import 'package:mangayomi/modules/book_reader/book_font_picker.dart';
import 'package:mangayomi/modules/book_reader/book_look.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_theme_picker.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/modules/widgets/tabbed_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// Changes apply to the page at once, which stays in sight over the sheet.
void showBookOptions(
  BuildContext context, {
  required String book,
  required bool web,
  required BookInfo? info,
}) {
  final l10n = context.l10n;
  final thisBook = ValueNotifier(
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(bookReaderOptionsProvider).books.containsKey(book),
  );
  unawaited(
    showTabbedSheet(
      context,
      of: SheetOf.novelReader,
      above: _WhoseLook(thisBook),
      tabs: [
        Tab(text: l10n.book_tab_look),
        Tab(text: l10n.book_layout),
        Tab(text: l10n.book_tab_words),
      ],
      children: [
        for (final part in BookOptionsPart.values)
          ValueListenableBuilder<bool>(
            valueListenable: thisBook,
            builder: (context, own, _) => BookLookScope(
              book: own ? book : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _OwnLookNote(book: book, thisBook: thisBook),
                  BookOptions(part: part, web: web, info: info),
                ],
              ),
            ),
          ),
      ],
      besideWhenWide: true,
      dimBehind: false,
      openShare: 0.5,
    ),
  );
}

/// All books or this one: whose look the sheet changes.
class _WhoseLook extends StatelessWidget {
  const _WhoseLook(this.thisBook);
  final ValueNotifier<bool> thisBook;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      ShioriSpace.s16,
      ShioriSpace.s12,
      ShioriSpace.s16,
      0,
    ),
    child: ValueListenableBuilder<bool>(
      valueListenable: thisBook,
      builder: (context, own, _) => ShioriSegmentedControl<bool>(
        segments: [
          ShioriSegment(value: false, label: context.l10n.book_all_books),
          ShioriSegment(value: true, label: context.l10n.book_this_book),
        ],
        selected: own,
        onSelected: (v) => thisBook.value = v,
      ),
    ),
  );
}

/// Says that this book looks its own way, with the way back.
class _OwnLookNote extends ConsumerWidget {
  const _OwnLookNote({required this.book, required this.thisBook});
  final String book;
  final ValueNotifier<bool> thisBook;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final own = ref.watch(
      bookReaderOptionsProvider.select((o) => o.books.containsKey(book)),
    );
    if (!own) return const SizedBox.shrink();
    return ShioriSettingRow(
      title: context.l10n.book_own_look,
      subtitle: context.l10n.book_use_all_books,
      icon: Symbols.undo_rounded,
      onTap: () {
        ref.read(bookReaderOptionsProvider.notifier).useAllBooks(book);
        thisBook.value = false;
      },
    );
  }
}

/// The sheet's tabs.
enum BookOptionsPart { look, layout, words }

/// Settings shows these too, all parts in one list.
class BookOptions extends ConsumerWidget {
  const BookOptions({super.key, this.part, this.web, this.info});

  /// The one tab to show; null in Settings.
  final BookOptionsPart? part;

  /// Whether the open book is a web novel; null in Settings, for both kinds.
  final bool? web;

  /// The open book's; null in Settings.
  final BookInfo? info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watchLook(context);
    void set(void Function(BookReaderOptions o) change) =>
        ref.setLook(context, change);
    final l10n = context.l10n;
    final kinds = web == null ? const [false, true] : [web!];
    final views = {for (final kind in kinds) o.view(kind)};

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

    final info = this.info;
    final look = [
      const BookThemePicker(),
      const _FontSizeRow(),
      BookFontPicker(chinese: info?.chinese),
      const BookThemeRows(),
      if (web != null) const ReaderScreenBrightnessRow(),
    ];
    final translation = toggle(
      l10n.book_translate_paragraphs,
      o.translateParagraphs,
      (v) => set((x) => x.translateParagraphs = v),
      about: l10n.book_translate_paragraphs_about,
    );
    final lineGuide = toggle(
      l10n.book_line_guide,
      o.lineGuide,
      (v) => set((x) => x.lineGuide = v),
    );
    final view = [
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
          onChanged: (v) => set((x) => kind ? x.webView = v : x.bookView = v),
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
    ];
    final down =
        !o.horizontal &&
        (o.vertical && (info?.takesVertical ?? true) ||
            (info?.vertical ?? false));
    final layout = [
      slider(
        l10n.book_line_spacing,
        o.lineHeight == 0 ? 1.0 : o.lineHeight,
        1.0,
        2.4,
        14,
        o.lineHeight == 0 ? l10n.book_as_book : o.lineHeight.toStringAsFixed(1),
        (v) => set(
          (x) =>
              x.lineHeight = v <= 1.0 ? 0 : double.parse(v.toStringAsFixed(1)),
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
      // Down the page a line is as long as the page is high.
      if (info == null || !down)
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
        (v) => set((x) => x.letterSpacing = double.parse(v.toStringAsFixed(2))),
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
      // In a book, what the page shows: one written down the page by itself
      // is on until it is laid across.
      if (info?.takesVertical ?? true)
        toggle(
          l10n.book_vertical_text,
          down,
          (v) => set(
            (x) => x
              ..vertical = v
              ..horizontal = !v && (info?.vertical ?? false),
          ),
        ),
      // In an open book the one above says it already.
      if (info == null || info.vertical && !info.takesVertical)
        toggle(
          l10n.book_horizontal_text,
          o.horizontal,
          (v) => set(
            (x) => x
              ..horizontal = v
              ..vertical = v ? false : x.vertical,
          ),
        ),
    ];
    final status = group(l10n.book_status_line, [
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
    ]);
    const reset = Padding(
      padding: EdgeInsets.only(top: ShioriSpace.s8),
      child: Center(child: _ResetButton()),
    );

    if (part case final part?) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: switch (part) {
            BookOptionsPart.look => look,
            BookOptionsPart.layout => [...view, ...layout, status, reset],
            BookOptionsPart.words => [
              translation,
              lineGuide,
              const LookupSettings(inSheet: true),
            ],
          },
        ),
      );
    }
    return ListView(
      padding: pageInsets(context) + const EdgeInsets.symmetric(vertical: 8),
      children: [
        ...look,
        group(l10n.book_view, [...view, translation]),
        group(l10n.book_layout, [...layout, lineGuide]),
        status,
        reset,
      ],
    );
  }
}

/// A small and a large A around the size, which a tap on its figure resets.
class _FontSizeRow extends ConsumerWidget {
  const _FontSizeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watchLook(context).fontSize;
    void set(int to) =>
        ref.setLook(context, (o) => o.fontSize = to.clamp(50, 300));
    final l10n = context.l10n;
    Widget letter(String tooltip, double points, int step) => IconButton(
      tooltip: tooltip,
      icon: Text(
        'A',
        // shiori: a small and a large A stand for the text size
        style: TextStyle(fontSize: points),
        textScaler: TextScaler.noScaling,
      ),
      onPressed: size + step < 50 || size + step > 300
          ? null
          : () => set(size + step),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
      child: Row(
        children: [
          letter(l10n.decrease, 14, -10),
          Expanded(
            child: Slider(
              value: size.clamp(50, 300).toDouble(),
              min: 50,
              max: 300,
              semanticFormatterCallback: (v) => '${v.round()}%',
              onChanged: (v) => set((v / 10).round() * 10),
            ),
          ),
          letter(l10n.increase, 22, 10),
          TextButton(onPressed: () => set(100), child: Text('$size%')),
        ],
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
    final book = BookLookScope.of(context);
    final before = _before;
    return before == null
        ? TextButton(
            onPressed: () =>
                setState(() => _before = notifier.reset(book: book)),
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
