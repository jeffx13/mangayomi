import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga/reader/widgets/page_preview.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:shiori/shiori.dart';

/// Displays the thumbnail preview of the page under the reader bottom bar slider
/// while it is being dragged.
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
        // Over the slider's thumb, as a video's frame follows
        // the finger: the slider's share of the way, mirrored
        // when reading right to left.
        var fraction = totalPages > 1 ? index / (totalPages - 1) : 0.5;
        if (isReverseHorizontal) fraction = 1 - fraction;
        return Positioned(
          left: 0,
          right: 0,
          bottom: ReaderBottomBar.heightAbove(context),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                // The track's ends: the panel's margin, a
                // chapter button and a page figure each side.
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s8 + 48 + 44,
                ),
                child: Align(
                  alignment: Alignment(fraction * 2 - 1, 0),
                  child: _PagePreview(
                    key: ValueKey(actual),
                    page: page,
                    label: '${currentIndexLabel(index)} / $totalPages',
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
