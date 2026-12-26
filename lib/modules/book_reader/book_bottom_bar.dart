import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/book_reader/book_place.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/book_reader/book_scrubber.dart';
import 'package:mangayomi/modules/book_reader/book_top_bar.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart'
    show readerBarGap;
import 'package:mangayomi/modules/widgets/bar_buttons_sheet.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

class BookBottomBar extends StatelessWidget {
  const BookBottomBar({
    super.key,
    required this.colors,
    required this.pad,
    required this.shown,
    required this.actions,
    required this.at,
    required this.info,
    required this.web,
    required this.onJump,
    required this.onHeld,
    required this.onPlace,
  });

  final BookTheme colors;
  final EdgeInsets pad;
  final bool shown;
  final List<ShioriBarAction> actions;

  /// The page's last relocate message.
  final Map<String, dynamic>? at;
  final BookInfo? info;
  final bool web;

  final Future<void> Function(String name, List<Object?> args) onJump;

  /// What the held slider says; null let go.
  final ValueChanged<String?> onHeld;

  /// A tap on the page number, to type another.
  final VoidCallback onPlace;

  static double topOf(BuildContext context, WidgetRef ref) =>
      readerBarGap(context) +
      ShioriSpace.s4 * 2 +
      context.shiori.density.minTarget +
      ShioriActionBar.heightOf(context, names: ref.read(barNamesProvider));

  @override
  Widget build(BuildContext context) => Positioned(
    left: pad.left + ShioriSpace.s8,
    right: pad.right + ShioriSpace.s8,
    bottom: readerBarGap(context),
    child: MessagesAbove(
      shown: shown,
      gap: readerBarGap(context),
      child: BookAppear(
        shown: shown,
        from: ShioriSpace.s16,
        builder: (there) => Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: BookGlass(
              page: colors,
              opacity: there,
              radius: ShioriShape.sheet,
              child: Padding(
                padding: const EdgeInsets.all(ShioriSpace.s4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _sliderRow(context),
                    ChosenActionBar(
                      bar: BarOf.book,
                      actions: actions,
                      over: context,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  (String, String) _figures(BuildContext context) {
    final at = this.at;
    if (at == null) return ('', '');
    final l10n = context.l10n;
    final current = ((at['location'] as Map?)?['current'] as num?)?.toInt();
    final page =
        at['printPage'] as String? ??
        (current == null ? null : '${current + 1}');
    final index = (at['index'] as num?)?.toInt();
    final left = (at['pagesLeft'] as num?)?.toInt();
    return (
      web
          ? index == null
                ? ''
                : l10n.book_chapter_short('${index + 1}')
          : page == null
          ? ''
          : l10n.book_page(page),
      left == null
          ? '${(fractionOf(at) * 100).floor()}%'
          : l10n.pages_left_short(left),
    );
  }

  /// A right-to-left book goes back on the right.
  Widget _sliderRow(BuildContext context) {
    final l10n = context.l10n;
    final target = context.shiori.density.minTarget;
    final rtl = info?.rtl ?? false;
    final ticks = info?.ticks ?? const <BookTick>[];
    final back = chapterBeside(ticks, at, -1);
    final on = chapterBeside(ticks, at, 1);
    final app = Directionality.of(context);
    final style = context.shiori.text.meta.copyWith(color: colors.fg);
    final (page, left) = _figures(context);
    Widget skip(String tooltip, {required bool forward, Object? to}) =>
        IconButton(
          tooltip: tooltip,
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            minimumSize: Size.square(target),
            padding: EdgeInsets.zero,
          ),
          icon: Icon(
            forward != rtl
                ? Symbols.skip_next_rounded
                : Symbols.skip_previous_rounded,
            size: 20,
          ),
          onPressed: to == null ? null : () => unawaited(onJump('goTo', [to])),
        );
    Widget figure(String text) => ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 40, maxWidth: 88),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: bookBarTextScale,
          child: Text(text, maxLines: 1, textDirection: app, style: style),
        ),
      ),
    );
    return SizedBox(
      height: target,
      child: Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: Row(
          children: [
            skip(l10n.previous_chapter, forward: false, to: back),
            if (page.isEmpty)
              figure(page)
            else
              Semantics(
                button: true,
                hint: l10n.book_jump_title,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onPlace,
                  child: SizedBox(
                    height: target,
                    child: Center(widthFactor: 1, child: figure(page)),
                  ),
                ),
              ),
            Expanded(
              child: BookScrubber(
                at: at,
                starts: info?.starts ?? const [],
                ticks: ticks,
                rtl: rtl,
                colors: colors,
                onHeld: onHeld,
                onJump: (v) => unawaited(onJump('goToFraction', [v])),
              ),
            ),
            figure(left),
            skip(l10n.next_chapter, forward: true, to: on),
          ],
        ),
      ),
    );
  }
}
