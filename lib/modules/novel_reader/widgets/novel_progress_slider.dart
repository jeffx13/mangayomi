import 'dart:math';

import 'package:mangayomi/modules/novel_reader/novel_pages.dart';
import 'package:mangayomi/modules/novel_reader/novel_place.dart';
import 'package:mangayomi/modules/novel_reader/utils/reading_time.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Where reading is in the chapter, to drag: between its pages, or along its
/// scroll with the time left.
class NovelProgressSlider extends StatelessWidget {
  const NovelProgressSlider({
    super.key,
    required this.place,
    required this.pages,
    required this.paged,
    required this.isDouble,
  });

  final NovelPlace place;
  final NovelPages pages;
  final bool paged;
  final bool isDouble;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<double>(
      stream: place.rebuild.stream,
      builder: (context, _) => paged ? _ofPages(context) : _ofScroll(context),
    );
  }

  TextStyle _labelStyle(BuildContext context, {bool muted = false}) =>
      context.shiori.text.meta.copyWith(
        color: muted ? context.shiori.color.fgMuted : context.shiori.color.fg,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  Widget _row(
    BuildContext context,
    String start,
    String end,
    Slider slider,
  ) => Row(
    children: [
      const SizedBox(width: ShioriSpace.s12),
      Text(start, style: _labelStyle(context)),
      Expanded(
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 2.5,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.0),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 12.0),
          ),
          child: slider,
        ),
      ),
      Text(end, style: _labelStyle(context, muted: true)),
      const SizedBox(width: ShioriSpace.s12),
    ],
  );

  Widget _ofPages(BuildContext context) {
    final pagination = pages.pagination;
    final total = isDouble
        ? (pagination?.spreadCount ?? 1)
        : (pagination?.pageCount ?? 1);
    final current = pages.current.clamp(0, max(0, total - 1)).toInt();
    return _row(
      context,
      isDouble
          ? (pagination?.spreadLabelForSpread(current) ?? '${current + 1}')
          : '${current + 1}',
      '${pagination?.pageCount ?? total}',
      Slider(
        onChangeStart: (_) => pages.scrub(true),
        onChangeEnd: (_) => pages.scrub(false),
        onChanged: (value) {
          if (total > 1 && pages.controller.hasClients) {
            pages.controller.jumpToPage((value * (total - 1)).round());
          }
        },
        value: total > 1 ? (current / (total - 1)).clamp(0.0, 1.0) : 0.0,
        min: 0,
        max: 1,
      ),
    );
  }

  Widget _ofScroll(BuildContext context) {
    final percentage = (place.fraction * 100).toInt();
    final minutes = place.minutes;
    return _row(
      context,
      '$percentage%',
      minutes == null
          ? '100%'
          : context.l10n.minutes_left(minutesLeft(minutes, percentage / 100)),
      Slider(
        onChanged: (value) {
          final scroll = place.scrollController;
          if (scroll.hasClients) {
            scroll.jumpTo(place.textScrollExtent * value);
          }
        },
        value: (percentage / 100).clamp(0.0, 1.0),
        min: 0,
        max: 1,
      ),
    );
  }
}
