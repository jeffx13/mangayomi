import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/novel_reader/novel_pages.dart';
import 'package:mangayomi/modules/novel_reader/novel_place.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_font_size_sheet.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_progress_slider.dart';
import 'package:mangayomi/modules/reader_common/widgets/btn_chapter_list_dialog.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// How far above the bottom edge the novel reader panel's top sits, plus a
/// margin: where the speech bar rests while the panel is shown.
double novelBottomBarHeightAbove(BuildContext context) {
  final mediaQuery = MediaQuery.of(context);
  final bottomInset = max(
    mediaQuery.viewPadding.bottom,
    mediaQuery.systemGestureInsets.bottom,
  );
  // The slider row (38 and its padding), the rule, the actions.
  return bottomInset +
      ShioriSpace.s8 +
      38 +
      ShioriSpace.s8 +
      1 +
      context.shiori.density.rowHeight +
      ShioriSpace.s8;
}

class NovelBottomBar extends ConsumerWidget {
  const NovelBottomBar({
    super.key,
    required this.chapter,
    required this.readerController,
    required this.isVisible,
    required this.backgroundColor,
    required this.place,
    required this.pages,
    required this.readerMode,
    required this.effectivePageMode,
    required this.onPrevious,
    required this.onNext,
    required this.showTts,
    required this.onLayoutModeCycled,
    required this.onToggleTts,
    required this.onOpenSettings,
  });

  final Chapter chapter;
  final NovelReaderController readerController;
  final bool isVisible;
  final Color Function(BuildContext) backgroundColor;
  final NovelPlace place;
  final NovelPages pages;
  final ReaderMode readerMode;
  final PageMode effectivePageMode;

  /// Null where there is no chapter that way.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final bool showTts;
  final void Function(ReaderMode mode, PageMode pageMode) onLayoutModeCycled;
  final VoidCallback onToggleTts;
  final VoidCallback onOpenSettings;

  Widget _chapterButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    final c = context.shiori.color;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      iconSize: context.shiori.scaled(22),
      style: IconButton.styleFrom(
        foregroundColor: c.fg,
        disabledForegroundColor: c.fg.withValues(alpha: Alphas.disabled),
        fixedSize: const Size.square(40),
        minimumSize: const Size.square(40),
      ),
      icon: Icon(icon, fill: 1),
    );
  }

  Widget _action(
    BuildContext context, {
    required Widget icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    final target = context.shiori.density.minTarget;
    return IconButton(
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints(minWidth: target, minHeight: target),
      onPressed: onPressed,
      icon: icon,
      tooltip: tooltip,
    );
  }

  void _cycleLayout(WidgetRef ref) {
    void fixDoublePage() =>
        ref.read(novelDoublePageAutoStateProvider.notifier).set(false);
    if (readerMode.isContinuous) {
      readerController.setReaderMode(ReaderMode.ltr);
      readerController.setPageMode(PageMode.onePage);
      fixDoublePage();
      onLayoutModeCycled(ReaderMode.ltr, PageMode.onePage);
    } else if (effectivePageMode == PageMode.onePage) {
      readerController.setPageMode(PageMode.doublePage);
      fixDoublePage();
      onLayoutModeCycled(readerMode, PageMode.doublePage);
    } else {
      readerController.setReaderMode(ReaderMode.verticalContinuous);
      onLayoutModeCycled(ReaderMode.verticalContinuous, effectivePageMode);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = max(
      mediaQuery.viewPadding.bottom,
      mediaQuery.systemGestureInsets.bottom,
    );
    final duration = ShioriMotion.of(context, ShioriMotion.enter);
    final curve = isVisible ? ShioriMotion.enterCurve : ShioriMotion.exitCurve;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: MessagesAbove(
        shown: isVisible,
        child: ReaderChromeGate(
          shown: isVisible,
          child: AnimatedSlide(
            offset: isVisible ? Offset.zero : const Offset(0, 1),
            duration: duration,
            curve: curve,
            child: AnimatedOpacity(
              opacity: isVisible ? 1 : 0,
              duration: duration,
              curve: curve,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  ShioriSpace.s8,
                  0,
                  ShioriSpace.s8,
                  bottomInset + ShioriSpace.s8,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Material(
                      color: backgroundColor(context),
                      borderRadius: BorderRadius.circular(ShioriShape.sheet),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: ShioriSpace.s4,
                              vertical: ShioriSpace.s4,
                            ),
                            child: Row(
                              children: [
                                _chapterButton(
                                  context,
                                  icon: Symbols.skip_previous_rounded,
                                  tooltip: context.l10n.previous_chapter,
                                  onPressed: onPrevious,
                                ),
                                const SizedBox(width: ShioriSpace.s8),
                                Expanded(
                                  child: SizedBox(
                                    height: 38,
                                    child: NovelProgressSlider(
                                      place: place,
                                      pages: pages,
                                      paged: !readerMode.isContinuous,
                                      isDouble:
                                          effectivePageMode ==
                                          PageMode.doublePage,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: ShioriSpace.s8),
                                _chapterButton(
                                  context,
                                  icon: Symbols.skip_next_rounded,
                                  tooltip: context.l10n.next_chapter,
                                  onPressed: onNext,
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Container(
                            height: context.shiori.density.rowHeight,
                            padding: const EdgeInsets.symmetric(
                              horizontal: ShioriSpace.s12,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _action(
                                  context,
                                  icon: const Icon(
                                    Symbols.format_list_numbered_rounded,
                                    size: 22,
                                  ),
                                  tooltip: context.l10n.chapters,
                                  onPressed: () => showChapterListPanel(
                                    context,
                                    title: context.l10n.chapters,
                                    chapter: chapter,
                                  ),
                                ),
                                _action(
                                  context,
                                  icon: const Icon(
                                    Symbols.format_size_rounded,
                                    size: 22,
                                  ),
                                  tooltip: context.l10n.font_size,
                                  onPressed: () =>
                                      showNovelFontSizeSheet(context),
                                ),
                                _action(
                                  context,
                                  icon: Icon(
                                    readerMode.isContinuous
                                        ? Symbols.swap_vert_rounded
                                        : (effectivePageMode ==
                                                  PageMode.doublePage
                                              ? Symbols.auto_stories_rounded
                                              : Symbols.article_rounded),
                                    size: 22,
                                    color: !readerMode.isContinuous
                                        ? context.shiori.color.accentInk
                                        : null,
                                  ),
                                  tooltip: readerMode.isContinuous
                                      ? context
                                            .l10n
                                            .reading_mode_vertical_continuous
                                      : (effectivePageMode ==
                                                PageMode.doublePage
                                            ? context.l10n.double_page
                                            : context.l10n.single_page),
                                  onPressed: () => _cycleLayout(ref),
                                ),
                                if (readAloudAvailable)
                                  _action(
                                    context,
                                    icon: Icon(
                                      Symbols.record_voice_over_rounded,
                                      fill: showTts ? 1 : 0,
                                      size: 22,
                                      color: showTts
                                          ? context.shiori.color.accentInk
                                          : null,
                                    ),
                                    tooltip: context.l10n.tts,
                                    onPressed: onToggleTts,
                                  ),
                                _action(
                                  context,
                                  icon: const Icon(Symbols.settings_rounded),
                                  tooltip: context.l10n.settings,
                                  onPressed: onOpenSettings,
                                ),
                              ],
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
    );
  }
}
