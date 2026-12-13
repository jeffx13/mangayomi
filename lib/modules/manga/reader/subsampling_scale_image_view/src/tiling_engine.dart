import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';

import 'ffi_image_decoder.dart';

/// A piece of the page decoded at [sampleSize]. [sRect] is in the image
/// file's own pixels, whatever rotation the page is shown at.
class Tile {
  final ui.Rect sRect;
  final int sampleSize;
  bool visible = false;
  bool loading = false;
  bool failed = false;
  ui.Image? image;

  /// Counts the times the tile was released, so a decode that started before
  /// can tell its result is no longer wanted.
  int generation = 0;

  Tile({required this.sRect, required this.sampleSize});

  /// Drops a decode in flight; its result is freed when it arrives.
  void cancelLoad() {
    generation++;
    if (loading) {
      ffiImageDecoder.cancel(this);
      loading = false;
    }
  }

  /// Releases the graphical memory of the tile
  void dispose() {
    image?.dispose();
    image = null;
    failed = false;
    cancelLoad();
  }
}

/// The coarsest power-of-two sample size that still gives every screen pixel
/// at least one decoded pixel. [scale] is screen pixels per image pixel;
/// [smallestSide] keeps a decoded side from shrinking to nothing.
int sampleSizeForScale(double scale, int smallestSide) {
  var sample = 1;
  while (sample * 2 * scale <= 1 && sample * 2 <= smallestSide) {
    sample *= 2;
  }
  return sample;
}

/// The side of a tile along [length] image pixels, a multiple of [sample] so
/// neighbours meet on decoded pixels. Tiles decode to about [maxTile] pixels
/// a side, never a sliver: a side 1.4 tiles long stays one tile.
@visibleForTesting
int tileSide(int length, int sample, int maxTile) {
  final decoded = length / sample;
  final count = max(1, (decoded / maxTile).round());
  return (decoded / count).ceil() * sample;
}

/// Splits the page into tiles at each power-of-two sample size from
/// [baseSampleSize] down to 1, and keeps in memory only those the screen
/// needs.
class TilingEngine {
  Map<int, List<Tile>> tileMap = {};

  /// The coarsest layer: it lies under the sharper ones while they decode.
  int baseSampleSize = 1;
  List<int> sortedKeys = [];

  void initialiseTileMap({
    required int sWidth,
    required int sHeight,
    required int maxTile,
    required int baseSampleSize,
  }) {
    dispose();
    this.baseSampleSize = baseSampleSize;

    for (var sample = baseSampleSize; sample >= 1; sample ~/= 2) {
      final w = tileSide(sWidth, sample, maxTile);
      final h = tileSide(sHeight, sample, maxTile);
      tileMap[sample] = [
        for (var top = 0; top < sHeight; top += h)
          for (var left = 0; left < sWidth; left += w)
            Tile(
              sRect: ui.Rect.fromLTRB(
                left.toDouble(),
                top.toDouble(),
                min(left + w, sWidth).toDouble(),
                min(top + h, sHeight).toDouble(),
              ),
              sampleSize: sample,
            ),
      ];
    }
    sortedKeys = tileMap.keys.toList()..sort((a, b) => b.compareTo(a));
  }

  /// Loads the tiles of the base layer and of [targetSampleSize] that are on
  /// screen or about to be, and frees the rest. [visible] is the part of the
  /// page on screen, in file pixels. Tiles of other layers stay until the
  /// target layer covers the screen, so zooming never drops to a blurrier
  /// picture.
  void refreshRequiredTiles({
    required ui.Rect visible,
    required int targetSampleSize,
    required void Function(Tile tile) loadTile,
  }) {
    final window = visible.inflate(max(visible.width, visible.height) / 2);
    final covered = (tileMap[targetSampleSize] ?? const <Tile>[])
        .where((tile) => tile.sRect.overlaps(visible))
        .every((tile) => tile.image != null);

    for (final grid in tileMap.values) {
      for (final tile in grid) {
        final inLayer =
            tile.sampleSize == baseSampleSize ||
            tile.sampleSize == targetSampleSize;
        if (inLayer && tile.sRect.overlaps(window)) {
          tile.visible = true;
          if (!tile.loading && !tile.failed && tile.image == null) {
            loadTile(tile);
          }
        } else if (!inLayer && !covered && tile.image != null) {
          continue;
        } else {
          tile.visible = false;
          tile.dispose();
        }
      }
    }
  }

  /// Disposes of all tiles
  void dispose() {
    for (final grid in tileMap.values) {
      for (final tile in grid) {
        tile.dispose();
      }
    }
    tileMap = {};
    sortedKeys = [];
  }
}
