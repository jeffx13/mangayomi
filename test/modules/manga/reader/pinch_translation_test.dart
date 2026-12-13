import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/reader/subsampling_scale_image_view/src/pinch_translation.dart';

/// Two fingers on a zoomed page carry it along, and a pinch keeps the point
/// they started on under them.
void main() {
  test('two fingers moving without a pinch move the image with them', () {
    final t = pinchTranslation(
      translateStart: const Offset(-100, -300),
      focalStart: const Offset(200, 400),
      focal: const Offset(230, 350),
      scaleRatio: 1,
    );
    expect(t, const Offset(-70, -350));
  });

  test('a pinch keeps the point under the fingers where it was', () {
    const translateStart = Offset(-100, -300);
    const focalStart = Offset(200, 400);
    final t = pinchTranslation(
      translateStart: translateStart,
      focalStart: focalStart,
      focal: focalStart,
      scaleRatio: 2,
    );
    // The image point under the fingers, in image pixels at the old scale.
    final imagePoint = focalStart - translateStart;
    expect(t + imagePoint * 2, focalStart);
  });
}
