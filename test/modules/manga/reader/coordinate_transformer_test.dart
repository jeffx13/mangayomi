import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/reader/subsampling_scale_image_view/src/coordinate_transformer.dart';

/// A page turned a quarter is still decoded from the file's own pixels.
void main() {
  CoordinateTransformer at(int rotation) => CoordinateTransformer(
    scale: 2,
    vTranslate: const Offset(10, 20),
    rotation: rotation,
    sWidth: 1600,
    sHeight: 1000,
  );

  // A 100 x 50 view rectangle at the page's top-left corner as shown: 40 x 25
  // source pixels at scale 2, from the translated origin.
  const view = Rect.fromLTWH(10, 20, 100, 50);

  test(
    'upright, the file rectangle is the view rectangle in source pixels',
    () {
      expect(at(0).viewToFileRect(view), const Rect.fromLTWH(0, 0, 50, 25));
    },
  );

  test('turned 90, the top-left of the shown page is the file bottom-left', () {
    expect(at(90).viewToFileRect(view), const Rect.fromLTRB(0, 950, 25, 1000));
  });

  test('turned 270, the top-left of the shown page is the file top-right', () {
    expect(
      at(270).viewToFileRect(view),
      const Rect.fromLTRB(1575, 0, 1600, 50),
    );
  });

  test('turned 180, it is the file bottom-right', () {
    expect(
      at(180).viewToFileRect(view),
      const Rect.fromLTRB(1550, 975, 1600, 1000),
    );
  });

  test('a quarter turn swaps the shown size', () {
    expect(at(90).effectiveSWidth, 1000);
    expect(at(90).effectiveSHeight, 1600);
  });

  test('only a page wider than tall is turned', () {
    expect(rotationForPage(90, 1600, 1000), 90);
    expect(rotationForPage(270, 1600, 1000), 270);
    expect(rotationForPage(90, 1000, 1600), 0);
    expect(rotationForPage(90, 1000, 1000), 0);
    expect(rotationForPage(0, 1600, 1000), 0);
  });
}
