import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_auto_scroll.dart';
import 'package:mangayomi/modules/book_reader/book_bottom_bar.dart';
import 'package:mangayomi/modules/book_reader/book_contents_panel.dart';
import 'package:mangayomi/modules/book_reader/book_finds.dart';
import 'package:mangayomi/modules/book_reader/book_page_options.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/book_reader/book_reading.dart';
import 'package:mangayomi/modules/book_reader/book_speech.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

class BookOverBar extends ConsumerWidget {
  const BookOverBar({
    super.key,
    required this.reading,
    required this.colors,
    required this.scrubbed,
  });

  final BookReading reading;
  final BookTheme colors;

  final ValueListenable<String?> scrubbed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final BookReading(:chrome, :moves, :finds, :voice, :auto, :keeper) =
        reading;
    final pad = MediaQuery.viewPaddingOf(context);
    final up = chrome.bars && reading.load.ready;
    return AnimatedPositioned(
      duration: ShioriMotion.of(context, ShioriMotion.enter),
      curve: up ? ShioriMotion.enterCurve : ShioriMotion.exitCurve,
      left: pad.left,
      right: pad.right,
      bottom: up
          ? BookBottomBar.topOf(context, ref)
          : pad.bottom + bookPageEdge,
      // Locked, they go but keep their room, so the page stays as laid out.
      child: Visibility(
        visible: !chrome.locked,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (up) BookScrubLabel(said: scrubbed, colors: colors),
            if (moves.back case final back?)
              BookBackChip(
                label: back.label,
                colors: colors,
                onBack: moves.take,
                onDrop: moves.drop,
              ),
            Column(
              key: reading.feed.panelsKey,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (finds.hitShown != null)
                  BookSearchBar(
                    finds: finds,
                    colors: colors,
                    onResults: () => reading.openContents(BookPanelTab.search),
                  ),
                if (voice.spoken case final now?)
                  ReadAloudBar(
                    colors: colors,
                    away: keeper.voiceAway,
                    onFollow: () => unawaited(reading.page.call('ttsFollow')),
                    language: now.language,
                  ),
              ],
            ),
            if (auto.on && auto.control && !chrome.bars)
              BookAutoBar(auto: auto, colors: colors),
          ],
        ),
      ),
    );
  }
}

class BookScrubLabel extends StatelessWidget {
  const BookScrubLabel({super.key, required this.said, required this.colors});

  final ValueListenable<String?> said;
  final BookTheme colors;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String?>(
    valueListenable: said,
    builder: (context, said, _) => said == null
        ? const SizedBox.shrink()
        : Padding(
            padding: bookFloatingRoom,
            child: BookGlass(
              page: colors,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s16,
                  vertical: ShioriSpace.s8,
                ),
                child: Text(
                  said,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.shiori.text.meta.copyWith(color: colors.fg),
                ),
              ),
            ),
          ),
  );
}

class BookBackChip extends StatelessWidget {
  const BookBackChip({
    super.key,
    required this.label,
    required this.colors,
    required this.onBack,
    required this.onDrop,
  });

  final String label;
  final BookTheme colors;
  final VoidCallback onBack;
  final VoidCallback onDrop;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
    child: BookGlass(
      page: colors,
      child: IconTheme.merge(
        data: IconThemeData(color: colors.fg, size: 18),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Semantics(
                button: true,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: onBack,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: context.shiori.density.minTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: ShioriSpace.s16,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: ShioriSpace.s8,
                        children: [
                          const Icon(Symbols.undo_rounded),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: colors.fg),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              icon: const Icon(Symbols.close_rounded, size: 18),
              onPressed: onDrop,
            ),
          ],
        ),
      ),
    ),
  );
}

class BookSearchBar extends StatelessWidget {
  const BookSearchBar({
    super.key,
    required this.finds,
    required this.colors,
    required this.onResults,
  });

  final BookFinds finds;
  final BookTheme colors;
  final VoidCallback onResults;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<BookSearch>(
    valueListenable: finds.searchResults,
    builder: (context, search, _) {
      final at = finds.hitShown ?? 0;
      final total = search.count;
      final l10n = context.l10n;
      if (total == 0) return const SizedBox.shrink();
      return ConstrainedBox(
        // As wide as the bar under it.
        constraints: const BoxConstraints(maxWidth: 720 + ShioriSpace.s16),
        child: Padding(
          padding: bookFloatingRoom,
          child: BookGlass(
            page: colors,
            child: IconTheme.merge(
              data: IconThemeData(color: colors.fg),
              child: Row(
                children: [
                  IconButton(
                    tooltip: l10n.book_search_previous,
                    icon: const Icon(Symbols.keyboard_arrow_up_rounded),
                    onPressed: at > 0 ? () => finds.showHit(at - 1) : null,
                  ),
                  Text(
                    l10n.book_search_position(at + 1, total),
                    style: TextStyle(color: colors.fg),
                  ),
                  IconButton(
                    tooltip: l10n.book_search_next,
                    icon: const Icon(Symbols.keyboard_arrow_down_rounded),
                    onPressed: at + 1 < total
                        ? () => finds.showHit(at + 1)
                        : null,
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: onResults,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          '“${search.query}”',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: colors.fg),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    icon: const Icon(Symbols.close_rounded),
                    onPressed: finds.clearSearch,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
