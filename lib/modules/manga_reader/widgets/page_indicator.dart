import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:shiori/shiori.dart';

/// The page number at the bottom while the bars are hidden.
class PageIndicator extends ConsumerWidget {
  final bool isUiVisible;

  /// Whether the page between two chapters is on show, which has no number.
  final ValueListenable<bool> betweenChapters;

  /// Session-local current page index for the visible reader state.
  final ValueListenable<int> currentPageListenable;

  final int totalPages;

  final String Function(int index) formatCurrentIndex;

  const PageIndicator({
    super.key,
    required this.isUiVisible,
    required this.betweenChapters,
    required this.currentPageListenable,
    required this.totalPages,
    required this.formatCurrentIndex,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showPagesNumber = ref.watch(showPagesNumberStateProvider);

    if (isUiVisible || !showPagesNumber) {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.bottomCenter,
      child: ListenableBuilder(
        listenable: Listenable.merge([currentPageListenable, betweenChapters]),
        builder: (context, _) {
          if (betweenChapters.value) return const SizedBox.shrink();
          final mediaQuery = MediaQuery.of(context);
          return Padding(
            padding: EdgeInsets.only(
              bottom:
                  max(
                    mediaQuery.viewPadding.bottom,
                    mediaQuery.systemGestureInsets.bottom,
                  ) +
                  ShioriSpace.s8,
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: ShioriOverlayLabel(
                '${formatCurrentIndex(currentPageListenable.value)} '
                '/ $totalPages',
              ),
            ),
          );
        },
      ),
    );
  }
}
