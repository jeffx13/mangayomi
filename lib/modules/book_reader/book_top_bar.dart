import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/widgets/bar_buttons_sheet.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// Beyond this the buttons and the slider would be left no room.
const bookBarTextScale = 1.3;

class BookTopBar extends ConsumerWidget {
  const BookTopBar({
    super.key,
    required this.colors,
    required this.pad,
    required this.shown,
    required this.ready,
    required this.title,
    required this.chapter,
    required this.bookmarked,
    required this.actions,
    required this.onTitle,
    required this.onBookmark,
  });

  final BookTheme colors;
  final EdgeInsets pad;
  final bool shown;

  final bool ready;
  final String title;
  final String? chapter;
  final bool bookmarked;
  final List<ShioriBarAction> actions;
  final VoidCallback onTitle;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final chosen = ref.watch(barButtonsProvider(BarOf.book));
    // With no bar at the foot yet, everything stands in the menu.
    final menu = ready
        ? chosen.menuOf([
            for (final a in actions)
              if (a.id != 'bookmark') a,
          ])
        : shioriBarMenuItems(actions);
    final target = tokens.density.minTarget;
    final side = BoxConstraints(minWidth: target, minHeight: target);
    return Positioned(
      top: pad.top + ShioriSpace.s4,
      left: pad.left + ShioriSpace.s12,
      right: pad.right + ShioriSpace.s12,
      child: BookAppear(
        shown: shown,
        from: -ShioriSpace.s12,
        builder: (there) => Row(
          children: [
            BookGlass(
              page: colors,
              opacity: there,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                constraints: side,
                icon: const BackButtonIcon(),
                onPressed: () => context.pop(),
              ),
            ),
            const SizedBox(width: ShioriSpace.s8),
            Expanded(
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: BookGlass(
                    page: colors,
                    opacity: there,
                    child: Semantics(
                      button: true,
                      onTapHint: l10n.details,
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: onTitle,
                        child: ConstrainedBox(
                          constraints: side.copyWith(minWidth: double.infinity),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: ShioriSpace.s16,
                              vertical: ShioriSpace.s4,
                            ),
                            // The title's words only: ⋮ keeps the full size.
                            child: MediaQuery.withClampedTextScaling(
                              maxScaleFactor: bookBarTextScale,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: tokens.text.row.copyWith(
                                      color: colors.fg,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (chapter != null && chapter != title)
                                    Text(
                                      chapter!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: tokens.text.meta.copyWith(
                                        color: colors.faint,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: ShioriSpace.s8),
            BookGlass(
              page: colors,
              opacity: there,
              // A context in the page's colors, for the sheet the menu opens.
              child: Builder(
                builder: (over) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (ready)
                      IconButton(
                        tooltip: l10n.bookmark,
                        constraints: side,
                        icon: Icon(
                          Symbols.bookmark_rounded,
                          fill: bookmarked ? 1 : 0,
                        ),
                        onPressed: onBookmark,
                      ),
                    ShioriMenuButton(
                      tooltip: MaterialLocalizations.of(context)
                          .moreButtonTooltip,
                      items: [
                        ...menu,
                        null,
                        if (ready)
                          ShioriMenuItem(
                            label: l10n.bar_buttons_title,
                            icon: Symbols.tune_rounded,
                            onSelected: () => unawaited(
                              showBarButtonsSheet(over, BarOf.book, actions),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
