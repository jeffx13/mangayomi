import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/modules/manga_reader/widgets/custom_value_indicator_shape.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart';
import 'package:mangayomi/modules/widgets/bar_buttons_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The manga reader's foot: one surface of glass with the page slider between
/// the previous and next chapters, and under it the buttons a person chose.
class ReaderBottomBar extends StatelessWidget {
  const ReaderBottomBar({
    super.key,
    required this.opacity,
    required this.hasPreviousChapter,
    required this.hasNextChapter,
    required this.onPreviousChapter,
    required this.onNextChapter,
    required this.onSliderChanged,
    required this.onSliderChangeEnd,
    required this.currentPageListenable,
    required this.totalPages,
    required this.currentIndexLabel,
    required this.onPageNumber,
    required this.isReverseHorizontal,
    required this.actions,
  });

  /// How much of the glass is there while it comes and goes.
  final double opacity;
  final bool hasPreviousChapter;
  final bool hasNextChapter;
  final VoidCallback onPreviousChapter;
  final VoidCallback onNextChapter;
  final ValueChanged<int> onSliderChanged;
  final ValueChanged<int> onSliderChangeEnd;
  final ValueListenable<int> currentPageListenable;
  final int totalPages;
  final String Function(int currentIndex) currentIndexLabel;

  /// A tap on the number at the slider, to type one.
  final VoidCallback onPageNumber;
  final bool isReverseHorizontal;
  final List<ShioriBarAction> actions;

  /// How far the panel keeps from the screen's sides.
  static const margin = ShioriSpace.s8;

  /// The room a chapter button and a page figure take at each end of the
  /// slider, with the panel's padding.
  static const sliderEnd = ShioriSpace.s4 + 48 + _figure;
  static const _figure = 32.0;

  /// Where something shown over the panel starts, above the screen's lower
  /// edge: the page preview, the way back.
  static double heightAbove(BuildContext context, {bool names = true}) =>
      readerBarGap(context) +
      ShioriSpace.s4 * 2 +
      context.shiori.density.minTarget +
      ShioriActionBar.heightOf(context, names: names) +
      ShioriSpace.s8;

  @override
  Widget build(BuildContext context) {
    return ShioriGlass(
      radius: ShioriShape.sheet,
      opacity: opacity,
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          // The buttons reach the panel's sides: eight fit a narrow phone.
          padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // The reading mode mirrors it, not the language.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s4),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: _slider(context),
                ),
              ),
              ChosenActionBar(bar: BarOf.manga, actions: actions),
            ],
          ),
        ),
      ),
    );
  }

  // Mirrored when reading right to left, the figures put back the right way.
  Widget _slider(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    Widget mirrored(Widget child) =>
        Transform.scale(scaleX: isReverseHorizontal ? -1 : 1, child: child);
    final style = tokens.text.meta.copyWith(color: c.fg);
    // At least as wide as two figures, and a long one shrinks.
    Widget figure(Widget child) => mirrored(
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: _figure),
        child: Center(
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    );
    Widget chapter(IconData icon, String tooltip, VoidCallback? onPressed) =>
        IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          iconSize: tokens.scaled(20),
          icon: Icon(icon),
        );
    return mirrored(
      SizedBox(
        height: tokens.density.minTarget,
        child: Row(
          children: [
            chapter(
              Symbols.skip_previous_rounded,
              context.l10n.previous_chapter,
              hasPreviousChapter ? onPreviousChapter : null,
            ),
            Semantics(
              button: true,
              onTapHint: context.l10n.reader_go_to_page,
              child: InkWell(
                borderRadius: BorderRadius.circular(ShioriShape.badge),
                onTap: totalPages > 1 ? onPageNumber : null,
                child: SizedBox(
                  height: tokens.density.minTarget,
                  child: figure(
                    ValueListenableBuilder<int>(
                      valueListenable: currentPageListenable,
                      builder: (context, page, _) => Text(
                        currentIndexLabel(page),
                        maxLines: 1,
                        style: style,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: totalPages > 0 ? _track(context) : const SizedBox.shrink(),
            ),
            figure(
              Text(
                '$totalPages',
                maxLines: 1,
                style: style.copyWith(color: c.fgMuted),
              ),
            ),
            chapter(
              Symbols.skip_next_rounded,
              context.l10n.next_chapter,
              hasNextChapter ? onNextChapter : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _track(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: currentPageListenable,
    builder: (context, page, _) {
      final last = (totalPages - 1).toDouble();
      return SliderTheme(
        data: SliderTheme.of(context).copyWith(
          trackHeight: ShioriSpace.s4,
          thumbShape: const RoundSliderThumbShape(
            enabledThumbRadius: ShioriSpace.s8,
          ),
          overlayShape: const RoundSliderOverlayShape(
            overlayRadius: ShioriSpace.s16,
          ),
          tickMarkShape: SliderTickMarkShape.noTickMark,
          inactiveTrackColor: context.shiori.color.fg.withValues(
            alpha: Alphas.hairline,
          ),
          valueIndicatorShape: CustomValueIndicatorShape(
            tranform: isReverseHorizontal,
          ),
        ),
        child: Slider(
          padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s12),
          onChanged: (value) => onSliderChanged(value.round()),
          onChangeEnd: (value) => onSliderChangeEnd(value.round()),
          divisions: totalPages <= 1 ? null : totalPages - 1,
          value: min(page.toDouble(), last),
          label: currentIndexLabel(page),
          // VoiceOver reads the page number, not a percentage.
          semanticFormatterCallback: (v) =>
              '${currentIndexLabel(v.round())} / $totalPages',
          min: 0,
          max: last,
        ),
      );
    },
  );
}
