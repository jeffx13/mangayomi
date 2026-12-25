import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_preview.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bars.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:shiori/shiori.dart';

/// The page under the slider while it is dragged.
class ReaderSliderPreviewOverlay extends ConsumerWidget {
  final ValueListenable<int?> sliderPreviewIndex;
  final bool isUiVisible;
  final List<UChapDataPreload> pages;
  final int totalPages;
  final bool isReverseHorizontal;
  final int Function(int pageInChapter) actualIndexOfChapterPage;
  final String Function(int index) currentIndexLabel;

  const ReaderSliderPreviewOverlay({
    super.key,
    required this.sliderPreviewIndex,
    required this.isUiVisible,
    required this.pages,
    required this.totalPages,
    required this.isReverseHorizontal,
    required this.actualIndexOfChapterPage,
    required this.currentIndexLabel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<int?>(
      valueListenable: sliderPreviewIndex,
      builder: (context, index, _) {
        if (index == null || !isUiVisible) {
          return const SizedBox.shrink();
        }
        final actual = actualIndexOfChapterPage(index);
        final page = actual >= 0 && actual < pages.length
            ? pages[actual]
            : null;
        // Over the slider's thumb, mirrored when reading right to left.
        var fraction = totalPages > 1 ? index / (totalPages - 1) : 0.5;
        if (isReverseHorizontal) fraction = 1 - fraction;
        return Positioned(
          left: 0,
          right: 0,
          // As much room as there is: a phone on its side has too little.
          top: MediaQuery.paddingOf(context).top,
          // Over the number the slider holds above its thumb.
          bottom:
              ReaderBottomBar.heightAbove(
                context,
                names: ref.watch(barNamesProvider),
              ) +
              MediaQuery.textScalerOf(context).scale(ShioriSpace.s24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ReaderBars.maxWidth),
              child: Padding(
                // The track's ends: the panel's margin, a
                // chapter button and a page figure each side.
                padding: const EdgeInsets.symmetric(
                  horizontal:
                      ReaderBottomBar.margin +
                      ReaderBottomBar.sliderEnd +
                      ShioriSpace.s12,
                ),
                child: Align(
                  alignment: Alignment(fraction * 2 - 1, 1),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _PagePreview(
                      key: ValueKey(actual),
                      page: page,
                      label: '${currentIndexLabel(index)} / $totalPages',
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Fetches a remote page only once the slider rests on it, so a fast scrub
/// does not download every page it passes.
class _PagePreview extends ConsumerStatefulWidget {
  const _PagePreview({super.key, required this.page, required this.label});

  final UChapDataPreload? page;
  final String label;

  @override
  ConsumerState<_PagePreview> createState() => _PagePreviewState();
}

class _PagePreviewState extends ConsumerState<_PagePreview> {
  static const _settle = Duration(milliseconds: 200);

  Timer? _timer;
  late bool _settled = widget.page?.isLocale ?? false;

  @override
  void initState() {
    super.initState();
    if (!_settled) {
      _timer = Timer(_settle, () => setState(() => _settled = true));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    final page = widget.page;
    if (_settled && page != null) {
      try {
        image = page.getImageProvider(ref, false);
      } catch (_) {
        image = null;
      }
    }
    return ReaderPagePreview(image: image, label: widget.label);
  }
}
