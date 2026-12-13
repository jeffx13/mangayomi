import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/reader/subsampling_scale_image_view/src/tiling_engine.dart';

/// A page is cut into tiles of a bounded size, and only the tiles the screen
/// needs stay decoded.
void main() {
  group('sampleSizeForScale', () {
    test('keeps a decoded pixel for every screen pixel', () {
      expect(sampleSizeForScale(1, 5000), 1);
      expect(sampleSizeForScale(0.5, 5000), 2);
      expect(sampleSizeForScale(0.26, 5000), 2);
      expect(sampleSizeForScale(0.01, 5000), 64);
    });

    test('never shrinks a side to nothing', () {
      expect(sampleSizeForScale(0.001, 4), 4);
    });
  });

  group('tileSide', () {
    test('a side up to 1.4 tiles long stays one tile', () {
      expect(tileSide(800, 1, 2048), 800);
      expect(tileSide(2900, 1, 2048), 2900);
    });

    test('a long side is cut evenly, on decoded pixels', () {
      expect(tileSide(20000, 1, 2048), 2000);
      expect(tileSide(20000, 2, 2048), 4000);
      expect(tileSide(20001, 2, 2048) % 2, 0);
    });
  });

  group('initialiseTileMap', () {
    test('each layer covers the page once, in tiles of bounded size', () {
      final engine = TilingEngine()
        ..initialiseTileMap(
          sWidth: 3000,
          sHeight: 20001,
          maxTile: 2048,
          baseSampleSize: 4,
        );
      expect(engine.tileMap.keys.toSet(), {1, 2, 4});
      for (final MapEntry(key: sample, value: tiles)
          in engine.tileMap.entries) {
        final area = tiles.fold<double>(
          0,
          (sum, t) => sum + t.sRect.width * t.sRect.height,
        );
        expect(area, 3000 * 20001);
        for (final t in tiles) {
          expect(t.sRect.width / sample, lessThanOrEqualTo(3072));
          expect(t.sRect.height / sample, lessThanOrEqualTo(3072));
        }
      }
      expect(engine.tileMap[1]!.length, 10);
    });
  });

  group('refreshRequiredTiles', () {
    TilingEngine strip() => TilingEngine()
      ..initialiseTileMap(
        sWidth: 800,
        sHeight: 20000,
        maxTile: 2048,
        baseSampleSize: 2,
      );

    test('asks only for the base and target tiles near the screen', () {
      final engine = strip();
      final asked = <(int, double)>[];
      engine.refreshRequiredTiles(
        visible: const ui.Rect.fromLTWH(0, 0, 800, 1000),
        targetSampleSize: 1,
        loadTile: (t) => asked.add((t.sampleSize, t.sRect.top)),
      );
      expect(asked, [(2, 0.0), (1, 0.0)]);
    });

    testWidgets('a sharper layer waits for the screen to be covered', (
      tester,
    ) async {
      final engine = strip();
      const screen = ui.Rect.fromLTWH(0, 0, 800, 1000);
      final image = (await tester.runAsync(() => createTestImage()))!;
      final base = engine.tileMap[2]!.first..image = image.clone();
      final mid = engine.tileMap[1]!.first;
      void refresh(int target) => engine.refreshRequiredTiles(
        visible: screen,
        targetSampleSize: target,
        loadTile: (_) {},
      );

      // Zoomed in from layer 2 to layer 1: the blurrier layer stays until the
      // sharper one is in.
      refresh(2);
      expect(base.image, isNotNull);
      refresh(1);
      expect(base.image, isNotNull);

      mid.image = image.clone();
      refresh(1);
      expect(mid.image, isNotNull);
      expect(base.image, isNotNull);

      // Back out to layer 2, which is loaded: layer 1 is freed.
      refresh(2);
      expect(mid.image, isNull);
    });

    testWidgets('tiles that scrolled out of reach are freed', (tester) async {
      final engine = strip();
      final image = (await tester.runAsync(() => createTestImage()))!;
      final first = engine.tileMap[1]!.first..image = image.clone();
      engine.refreshRequiredTiles(
        visible: const ui.Rect.fromLTWH(0, 15000, 800, 1000),
        targetSampleSize: 1,
        loadTile: (_) {},
      );
      expect(first.image, isNull);
    });
  });

  test('a decode cancelled and asked again drops the first result', () {
    final tile = Tile(
      sRect: const ui.Rect.fromLTWH(0, 0, 10, 10),
      sampleSize: 1,
    )..loading = true;
    final asked = tile.generation;
    tile.cancelLoad();
    expect(tile.loading, isFalse);
    expect(tile.generation, isNot(asked));
  });
}
