import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/widgets/nav_item.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:shiori/shiori.dart';

/// The plain novel reader's top bar: back, where you are (the series, then
/// the chapter), the bookmark, and a menu that opens the chapter on the web.
class ReaderAppBar extends ConsumerWidget {
  final Chapter chapter;

  final String mangaName;

  final String chapterTitle;

  final bool isVisible;

  final bool isBookmarked;

  final VoidCallback onBackPressed;

  final VoidCallback onBookmarkPressed;

  final VoidCallback? onWebViewPressed;

  final Color Function(BuildContext) backgroundColor;

  const ReaderAppBar({
    super.key,
    required this.chapter,
    required this.mangaName,
    required this.chapterTitle,
    required this.isVisible,
    required this.isBookmarked,
    required this.onBackPressed,
    required this.onBookmarkPressed,
    this.onWebViewPressed,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fullScreenReader = ref.watch(fullScreenReaderStateProvider);
    final isLocalArchive = chapter.manga.value?.isLocalArchive ?? false;
    final tokens = context.shiori;
    final duration = ShioriMotion.of(context, ShioriMotion.enter);
    final curve = isVisible ? ShioriMotion.enterCurve : ShioriMotion.exitCurve;
    // The bar reaches the screen's edges, under the status bar too when full
    // screen, and keeps its content clear of them.
    final insets = MediaQuery.paddingOf(context);
    final webView = !isLocalArchive ? onWebViewPressed : null;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: ReaderChromeGate(
        shown: isVisible,
        child: AnimatedSlide(
          offset: isVisible ? Offset.zero : const Offset(0, -1),
          duration: duration,
          curve: curve,
          child: AnimatedOpacity(
            opacity: isVisible ? 1 : 0,
            duration: duration,
            curve: curve,
            child: Material(
              color: backgroundColor(context),
              child: Padding(
                padding: EdgeInsets.only(
                  left: insets.left,
                  top: fullScreenReader ? insets.top : 0,
                  right: insets.right,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: kToolbarHeight),
                  child: Row(
                    children: [
                      BackButton(onPressed: onBackPressed),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mangaName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.text.row.copyWith(
                                color: tokens.color.fg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              chapterTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.caption,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: onBookmarkPressed,
                        tooltip: isBookmarked
                            ? context.l10n.remove_bookmark
                            : context.l10n.bookmark,
                        icon: Icon(
                          Symbols.bookmark_rounded,
                          fill: isBookmarked ? 1 : 0,
                          color: isBookmarked ? tokens.color.accentInk : null,
                        ),
                      ),
                      if (webView != null)
                        ShioriMenuButton(
                          tooltip: MaterialLocalizations.of(context)
                              .moreButtonTooltip,
                          items: [
                            ShioriMenuItem(
                              label: context.l10n.webview,
                              icon: Symbols.public_rounded,
                              onSelected: webView,
                            ),
                          ],
                        )
                      else
                        const SizedBox(width: ShioriSpace.s8),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Hidden bars are out of reach of focus too, for a remote or a keyboard.
class ReaderChromeGate extends StatelessWidget {
  const ReaderChromeGate({super.key, required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: !shown,
    child: IgnorePointer(ignoring: !shown, child: child),
  );
}

/// How far from the screen's lower edge the readers' lower bar stands: as the
/// tab bar's capsule does on an iPhone, above the system's bar elsewhere.
double readerBarGap(BuildContext context) {
  if (isIOS) return tabCapsuleGap(context);
  final media = MediaQuery.of(context);
  return math.max(media.viewPadding.bottom, media.systemGestureInsets.bottom) +
      ShioriSpace.s8;
}

Map<String, dynamic>? buildWebViewData(Chapter chapter) {
  final manga = chapter.manga.value;
  if (manga == null) return null;

  final source = getSource(
    manga.lang!,
    manga.source!,
    manga.sourceId,
    installedOnly: true,
  );
  if (source == null) return null;

  final url = "${source.baseUrl}${chapter.url!.getUrlWithoutDomain}";

  return {'url': url, 'sourceId': source.id.toString(), 'title': chapter.name!};
}
