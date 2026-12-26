import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/painting.dart';

const _hues = 24;

/// Among the colorful pixels of [rgba]; null for a gray picture.
Color? dominantColor(Uint8List rgba) {
  final weight = List<double>.filled(_hues, 0);
  final red = List<double>.filled(_hues, 0);
  final green = List<double>.filled(_hues, 0);
  final blue = List<double>.filled(_hues, 0);
  // Some 4000 pixels stand for the picture.
  final step = 4 * math.max<int>(1, rgba.length ~/ 4 ~/ 4096);
  var sampled = 0, colorful = 0;
  for (var i = 0; i + 3 < rgba.length; i += step) {
    if (rgba[i + 3] < 128) continue;
    sampled++;
    final r = rgba[i], g = rgba[i + 1], b = rgba[i + 2];
    final hsv = HSVColor.fromColor(Color.fromARGB(255, r, g, b));
    // Paper, ink and the grays between have a hue only by accident.
    if (hsv.saturation < 0.3 || hsv.value < 0.25) continue;
    colorful++;
    final bin = (hsv.hue * _hues / 360).floor() % _hues;
    final w = hsv.saturation * hsv.saturation * hsv.value;
    weight[bin] += w;
    red[bin] += r * w;
    green[bin] += g * w;
    blue[bin] += b * w;
  }
  if (colorful == 0 || colorful < sampled * 0.05) return null;
  // A color and its neighbors, so one on a border between two counts whole.
  List<int> around(int bin) => [(bin - 1) % _hues, bin, (bin + 1) % _hues];
  double sum(List<double> of, int bin) =>
      around(bin).fold(0, (total, i) => total + of[i]);
  var best = 0;
  for (var bin = 1; bin < _hues; bin++) {
    if (sum(weight, bin) > sum(weight, best)) best = bin;
  }
  final total = sum(weight, best);
  return Color.fromARGB(
    255,
    (sum(red, best) / total).round(),
    (sum(green, best) / total).round(),
    (sum(blue, best) / total).round(),
  );
}
