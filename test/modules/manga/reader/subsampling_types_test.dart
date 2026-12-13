import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/reader/subsampling_scale_image_view/src/subsampling_types.dart';

void main() {
  const view = Size(400, 800);

  double minScale(ScaleType type, {double? custom}) => calculateMinScaleForType(
    effWidth: 1000,
    effHeight: 4000,
    viewSize: view,
    effectiveScaleType: type,
    customMinScale: custom,
  );

  test('each scale type fits the page its own way', () {
    expect(minScale(ScaleType.centerInside), 0.2);
    expect(minScale(ScaleType.centerCrop), 0.4);
    expect(minScale(ScaleType.fitWidth), 0.4);
    expect(minScale(ScaleType.fitHeight), 0.2);
    expect(minScale(ScaleType.originalSize), 1.0);
    expect(minScale(ScaleType.smartFit), 0.4);
    expect(minScale(ScaleType.custom, custom: 0.7), 0.7);
    expect(minScale(ScaleType.custom), 0.2);
  });

  Offset clamp(Offset t, double scale, PanLimit limit, {int rotation = 0}) =>
      clampPanTranslation(
        translate: t,
        scale: scale,
        rotation: rotation,
        sWidth: 1000,
        sHeight: 2000,
        viewSize: view,
        panLimit: limit,
      );

  test('inside keeps a page larger than the view covering it', () {
    // 1000 x 2000 at 0.8 is 800 x 1600 in a 400 x 800 view.
    expect(clamp(const Offset(50, 50), 0.8, PanLimit.inside), Offset.zero);
    expect(
      clamp(const Offset(-900, -900), 0.8, PanLimit.inside),
      const Offset(-400, -800),
    );
    expect(
      clamp(const Offset(-100, -100), 0.8, PanLimit.inside),
      const Offset(-100, -100),
    );
  });

  test('inside centres a page smaller than the view', () {
    expect(
      clamp(const Offset(90, -90), 0.2, PanLimit.inside),
      const Offset(100, 200),
    );
  });

  test('a quarter turn clamps against the turned size', () {
    // Shown 2000 x 1000 at 0.5 is 1000 x 500: wider than the view, shorter.
    expect(
      clamp(const Offset(30, 30), 0.5, PanLimit.inside, rotation: 90),
      const Offset(0, 150),
    );
  });

  test('outside leaves the translation alone, center bounds it', () {
    expect(
      clamp(const Offset(-5000, 5000), 1, PanLimit.outside),
      const Offset(-5000, 5000),
    );
    expect(
      clamp(const Offset(-5000, 5000), 1, PanLimit.center),
      const Offset(-800, 400),
    );
  });
}
