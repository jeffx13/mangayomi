import 'dart:ui';

/// Where the image goes during a pinch: the point of the image that was under
/// the fingers when the pinch started stays under them, as they move and as
/// the image is scaled by [scaleRatio] (the scale now over the scale then).
///
/// [translateStart] is the image's top-left corner on screen when the pinch
/// started, [focalStart] and [focal] the fingers' centre then and now.
Offset pinchTranslation({
  required Offset translateStart,
  required Offset focalStart,
  required Offset focal,
  required double scaleRatio,
}) => focal - (focalStart - translateStart) * scaleRatio;
