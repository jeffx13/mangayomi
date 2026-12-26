import 'dart:ui';

/// Keeps the point of the image that was under the fingers under them:
/// [translateStart] is its top-left corner then, [focalStart] the fingers.
Offset pinchTranslation({
  required Offset translateStart,
  required Offset focalStart,
  required Offset focal,
  required double scaleRatio,
}) => focal - (focalStart - translateStart) * scaleRatio;
