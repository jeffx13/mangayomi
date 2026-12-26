import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_bottom_bar.dart';
import 'package:mangayomi/modules/book_reader/book_page_options.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/book_reader/book_reading.dart';
import 'package:mangayomi/modules/book_reader/book_status_line.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

List<Widget> bookOverPage(
  BuildContext context,
  WidgetRef ref,
  BookReading reading, {
  required BookReaderOptions options,
}) {
  final BookReading(:book, :chrome, :keeper, :load) = reading;
  final colors = options.colors;
  final pad = MediaQuery.viewPaddingOf(context);
  final at = keeper.at;
  final ready = load.ready;
  final away = ready && !chrome.bars && !chrome.pinching;
  final text = context.shiori.text.meta.copyWith(
    color: colors.faint,
    height: 1.2,
  );
  final barRoom = chrome.bars
      ? context.shiori.density.minTarget + ShioriSpace.s8
      : 0.0;
  return [
    if (away)
      Positioned(
        top: pad.top,
        left: pad.left + 44,
        right: pad.right + 44,
        height: bookPageEdge,
        child: IgnorePointer(
          child: BookRunningHead(
            label:
                (at?['toc'] as Map?)?['label'] as String? ??
                book.info?.title ??
                '',
            style: text,
          ),
        ),
      ),
    if (away && at?['bookmark'] != null)
      Positioned(
        top: pad.top + 4,
        right: pad.right + 14,
        child: BookRibbon(colors: colors),
      ),
    // A screen reader's double tap lands mid-page, so turning and the bars need places.
    if (ready &&
        !chrome.pinching &&
        !chrome.footnote &&
        reading.lookups.current == null &&
        MediaQuery.accessibleNavigationOf(context))
      ...bookSpokenControls(
        context,
        pad: pad,
        rtl: book.info?.rtl ?? false,
        // Under the top bar while it shows, which would cover it.
        top: pad.top + barRoom,
        height: bookPageEdge,
        sideTop: pad.top + bookPageEdge + barRoom,
        sideBottom: chrome.bars
            ? BookBottomBar.topOf(context, ref)
            : pad.bottom + BookStatusLine.height,
        side: BookStatusLine.height,
        onBars: () =>
            chrome.locked ? readerLock.showPadlock() : chrome.toggle(),
        onTurn: ({required forward}) {
          chrome.hide();
          reading.turnPage(forward: forward);
        },
      ),
    // Under the bar it would only smudge the glass.
    if (away)
      Positioned(
        bottom: pad.bottom,
        left: pad.left + 20,
        right: pad.right + 20,
        height: BookStatusLine.height,
        child: at == null
            ? const SizedBox.shrink()
            : BookStatusLine(
                at: at,
                options: options,
                book: book.lookKey,
                chapters: book.webChapters,
                lastPage: book.info?.lastPage,
                locked: chrome.locked,
                style: text,
              ),
      ),
  ];
}

class BookRunningHead extends StatelessWidget {
  const BookRunningHead({super.key, required this.label, required this.style});

  final String label;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    ),
  );
}

class BookRibbon extends StatelessWidget {
  const BookRibbon({super.key, required this.colors});

  final BookTheme colors;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Icon(
      Symbols.bookmark_rounded,
      fill: 1,
      size: 22,
      color: colors.link,
      semanticLabel: context.l10n.bookmark,
    ),
  );
}

/// Touches go through them.
List<Widget> bookSpokenControls(
  BuildContext context, {
  required EdgeInsets pad,
  required bool rtl,
  required double top,
  required double height,
  required double sideTop,
  required double sideBottom,
  required double side,
  required VoidCallback onBars,
  required void Function({required bool forward}) onTurn,
}) {
  final l10n = context.l10n;
  Widget named(String label, VoidCallback onTap) => Semantics(
    container: true,
    button: true,
    label: label,
    onTap: onTap,
    child: const SizedBox.expand(),
  );
  Widget turn({required bool forward}) => Positioned(
    top: sideTop,
    bottom: sideBottom,
    left: forward == rtl ? pad.left : null,
    right: forward == rtl ? null : pad.right,
    width: side,
    child: named(
      forward ? l10n.shortcut_next_page : l10n.shortcut_previous_page,
      () => onTurn(forward: forward),
    ),
  );
  return [
    Positioned(
      top: top,
      left: pad.left + 44,
      right: pad.right + 44,
      height: height,
      child: named(l10n.shortcut_toggle_bars, onBars),
    ),
    turn(forward: false),
    turn(forward: true),
  ];
}
