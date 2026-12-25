import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';

// The same as GridViewWidget's on a TV, so both libraries match.
const double _defaultCardWidth = 150;

/// The library's "items per row" sizes these cards too; 0 is the default.
double tvCardWidth(BuildContext context, int gridSize) {
  final size = MediaQuery.sizeOf(context);
  final raw = gridSize <= 0
      ? _defaultCardWidth
      : (size.width - 44) / gridSize - 8;
  // A rail is not a grid: cap the card so "1 per row" can't eat the screen.
  final cap = ((size.height * 0.5) / 1.66).clamp(120.0, 400.0);
  return raw.clamp(90.0, cap);
}

double tvRowHeight(BuildContext context, int gridSize) =>
    tvCardWidth(context, gridSize) * 1.66;

int tvGridSize(WidgetRef ref) =>
    ref.watch(libraryGridSizeStateProvider(itemType: ItemType.anime)) ?? 0;

SliverGridDelegate tvGridDelegate(int gridSize) => gridSize <= 0
    ? const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: _defaultCardWidth + 10,
        childAspectRatio: 0.60,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      )
    : SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridSize,
        childAspectRatio: 0.60,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      );

String tvFormatMs(int ms) {
  final d = Duration(milliseconds: ms);
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '${d.inMinutes}:$s';
}

bool isTvSelectKey(LogicalKeyboardKey k) =>
    k == LogicalKeyboardKey.select ||
    k == LogicalKeyboardKey.enter ||
    k == LogicalKeyboardKey.numpadEnter ||
    k == LogicalKeyboardKey.gameButtonA ||
    k == LogicalKeyboardKey.space;
