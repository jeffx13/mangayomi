import 'dart:math';
import 'dart:ui';

/// How much taller than wide an image must be before it is split.
const double tallImageMinAspect = 3;

/// The height of a slice, as a multiple of the image's width: about a phone
/// screen.
const double tallImageSliceAspect = 2;

/// Equal slices of a tall image, none when not worth it: decoded one at a
/// time, a long strip does not get the phone to kill the reader.
List<Rect> tallImageSlices(double width, double height) {
  if (width <= 0 || height <= width * tallImageMinAspect) return const [];
  final count = (height / (width * tallImageSliceAspect)).ceil();
  final sliceHeight = (height / count).floorToDouble();
  return [
    for (var i = 0; i < count; i++)
      Rect.fromLTRB(
        0,
        i * sliceHeight,
        width,
        // The last slice takes what rounding left over.
        i == count - 1 ? height : min(height, (i + 1) * sliceHeight),
      ),
  ];
}
