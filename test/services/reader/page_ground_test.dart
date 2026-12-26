import 'dart:typed_data';

import 'package:mangayomi/services/reader/page_ground.dart';
import 'package:flutter_test/flutter_test.dart';

const width = 200;
const height = 300;
const white = 0xFFFFFFFF;
const black = 0xFF000000;
const red = 0xFF8C3A2B;
const grey = 0xFF808080;

/// A page filled with [ground], then its [boxes] (left, top, right, bottom,
/// color), as the decoder hands it over.
PageGround ground(
  int ground, [
  List<(int, int, int, int, int)> boxes = const [],
]) {
  final pixels = Uint8List(width * height * 4);
  for (final (left, top, right, bottom, color) in [
    (0, 0, width, height, ground),
    ...boxes,
  ]) {
    for (var y = top; y < bottom; y++) {
      for (var x = left; x < right; x++) {
        pixels.setAll((y * width + x) * 4, [
          color >> 16 & 0xFF,
          color >> 8 & 0xFF,
          color & 0xFF,
          color >> 24 & 0xFF,
        ]);
      }
    }
  }
  return choosePageGround(pixels, width, height);
}

void main() {
  test('a page with white margins is on white', () {
    expect(ground(white, [(20, 20, 180, 280, black)]), (
      color: white,
      top: white,
      bottom: white,
    ));
  });

  test('a page bled to black is on black', () {
    expect(ground(black, [(40, 40, 160, 260, grey)]), (
      color: black,
      top: black,
      bottom: black,
    ));
  });

  test('half black and half white fades as the page does', () {
    // Upright the ground follows the page down; sideways it is the one that
    // wins.
    final darkAbove = ground(white, [(0, 0, width, height ~/ 2, black)]);
    expect((darkAbove.top, darkAbove.bottom), (black, white));
    final darkBelow = ground(white, [(0, height ~/ 2, width, height, black)]);
    expect((darkBelow.top, darkBelow.bottom), (white, black));
    expect(darkBelow.color, isIn([white, black]));
  });

  test('a colored edge all round is the ground', () {
    expect(ground(red, [(10, 10, 190, 290, white)]), (
      color: red,
      top: red,
      bottom: red,
    ));
  });

  test('a picture too small to tell by is on white', () {
    expect(choosePageGround(Uint8List(40 * 40 * 4), 40, 40).color, white);
  });
}
