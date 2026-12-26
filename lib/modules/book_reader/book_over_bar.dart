import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/reader_common/other_places.dart';
import 'package:mangayomi/modules/reader_common/widgets/other_place_offer.dart';
import 'package:mangayomi/modules/book_reader/book_auto_scroll.dart';
import 'package:mangayomi/modules/book_reader/book_bottom_bar.dart';
import 'package:mangayomi/modules/book_reader/book_contents_panel.dart';
import 'package:mangayomi/modules/book_reader/book_finds.dart';
import 'package:mangayomi/modules/book_reader/book_glosses.dart';
import 'package:mangayomi/modules/book_reader/book_page_options.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart'
    show readerBarGap;
import 'package:mangayomi/modules/book_reader/book_reading.dart';
import 'package:mangayomi/modules/book_reader/book_speech.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/toast.dart';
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
    final running = finds.hitShown != null || voice.spoken != null;
    final alone = running && !chrome.others;
    Widget dots() => BookBarDots(
      colors: colors,
      on: chrome.others,
      onPressed: chrome.toggleOthers,
    );
    return AnimatedPositioned(
      duration: ShioriMotion.of(context, ShioriMotion.enter),
      curve: up ? ShioriMotion.enterCurve : ShioriMotion.exitCurve,
      left: pad.left,
      right: pad.right,
      bottom: !up
          ? pad.bottom + bookPageEdge
          : alone
          ? readerBarGap(context)
          : BookBottomBar.topOf(context, ref),
      // Locked, they go but keep their room, so the page stays as laid out.
      child: Visibility(
        visible: !chrome.locked,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: MessagesAbove(
          shown: !up || alone,
          gap: up ? readerBarGap(context) : pad.bottom + bookPageEdge,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (up) BookScrubLabel(said: scrubbed, colors: colors),
              if (reading.glosses.offered)
                BookGlossDownload(colors: colors, glosses: reading.glosses),
              if (reading.story.offered)
                BookPageLine(
                  colors: colors,
                  icon: Symbols.auto_stories_rounded,
                  label: context.l10n.story_so_far,
                  onTap: reading.story.showStory,
                ),
              OtherPlaceOffer(
                key: const ValueKey('otherPlace'),
                room: bookFloatingRoom,
                mangaId: reading.book.manga.id,
                chapterId: keeper.row?.id,
                here: moves.pageCfi,
                offer: (place) => bookPlaceOffer(
                  context,
                  place,
                  open: reading.book.rows.any((r) => r.id == place.chapterId),
                  chapterId: keeper.row?.id,
                  cfi: moves.pageCfi,
                  jumpTo: (cfi) => unawaited(moves.jump('goTo', [cfi])),
                ),
              ),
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
                      // The voice's bar, under it, has them otherwise.
                      leading: voice.spoken == null ? dots() : null,
                      onResults: () =>
                          reading.openContents(BookPanelTab.search),
                    ),
                  if (voice.spoken case final now?)
                    ReadAloudBar(
                      colors: colors,
                      away: keeper.voiceAway,
                      onFollow: () => unawaited(reading.page.call('ttsFollow')),
                      language: now.language,
                      compact: alone,
                      leading: dots(),
                    ),
                ],
              ),
              if (auto.on && auto.control && !chrome.bars)
                BookAutoBar(auto: auto, colors: colors),
            ],
          ),
        ),
      ),
    );
  }
}

/// Brings the other buttons to a search's or the voice's bar, and away.
class BookBarDots extends StatelessWidget {
  const BookBarDots({
    super.key,
    required this.colors,
    required this.on,
    required this.onPressed,
  });

  final BookTheme colors;
  final bool on;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        toggled: on,
        child: IconButton(
          tooltip: context.l10n.book_other_buttons,
          icon: Icon(Symbols.apps_rounded, color: colors.fg),
          onPressed: onPressed,
        ),
      ),
      SizedBox(
        height: ShioriSpace.s24,
        child: VerticalDivider(
          width: 1,
          color: colors.fg.withValues(alpha: 0.16),
        ),
      ),
    ],
  );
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

/// Offers the dictionary that the meanings above hard words come from.
class BookGlossDownload extends StatelessWidget {
  const BookGlossDownload({
    super.key,
    required this.colors,
    required this.glosses,
  });

  final BookTheme colors;
  final BookGlosses glosses;

  Future<void> _download(BuildContext context) async {
    final failed = context.l10n.book_offline_failed;
    try {
      await glosses.download();
    } catch (_) {
      botToast(failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final files = BookGlosses.files;
    return ValueListenableBuilder<double?>(
      valueListenable: files.progress,
      builder: (context, progress, _) => BookPageLine(
        colors: colors,
        icon: Symbols.download_rounded,
        label: progress == null
            ? l10n.book_gloss_download(files.downloadBytes.formattedFileSize())
            : l10n.book_offline_downloading((progress * 100).round()),
        onTap: progress == null ? () => unawaited(_download(context)) : null,
      ),
    );
  }
}

/// Offers the story so far after weeks away.
/// One quiet line under the page that does one thing.
class BookPageLine extends StatelessWidget {
  const BookPageLine({
    super.key,
    required this.colors,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final BookTheme colors;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: bookFloatingRoom,
    child: BookGlass(
      page: colors,
      child: Semantics(
        button: true,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ShioriSpace.s8,
                children: [
                  Icon(icon, size: 16, color: colors.fg),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.shiori.text.meta.copyWith(
                        color: colors.fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
  Widget build(BuildContext context) => Align(
    // In the corner and low, to cover little of the page.
    alignment: AlignmentDirectional.centerStart,
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        start: ShioriSpace.s8,
        bottom: ShioriSpace.s8,
      ),
      child: BookGlass(
        page: colors,
        child: IconTheme.merge(
          data: IconThemeData(color: colors.fg, size: 16),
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
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: ShioriSpace.s12,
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
                                style: context.shiori.text.meta.copyWith(
                                  color: colors.fg,
                                ),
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
                icon: const Icon(Symbols.close_rounded, size: 16),
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size.square(40),
                  padding: EdgeInsets.zero,
                ),
                onPressed: onDrop,
              ),
            ],
          ),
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
    this.leading,
  });

  final BookFinds finds;
  final BookTheme colors;
  final VoidCallback onResults;
  final Widget? leading;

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
                  ?leading,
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
