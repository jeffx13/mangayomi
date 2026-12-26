import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/panels/panel_finder.dart';

const _width = 600, _height = 900;

/// A page of [paper] with [drawn] on it: frames with white inside, or solid
/// pictures where [framed] is off.
List<Rect> _panels(
  List<Rect> drawn, {
  int paper = 255,
  bool framed = true,
  bool rightToLeft = true,
  int width = _width,
}) {
  final rgba = Uint8List(width * _height * 4);
  void fill(Rect area, int shade) {
    for (var y = area.top.toInt(); y < area.bottom; y++) {
      for (var x = area.left.toInt(); x < area.right; x++) {
        rgba.fillRange((y * width + x) * 4, (y * width + x) * 4 + 3, shade);
      }
    }
  }

  fill(Rect.fromLTWH(0, 0, width * 1.0, 900), paper);
  for (final panel in drawn) {
    fill(panel, framed ? (paper == 255 ? 0 : 200) : 110);
    if (framed) fill(panel.deflate(3), 255);
  }
  return [
    for (final found in findPanels(
      rgba,
      width,
      _height,
      rightToLeft: rightToLeft,
    ))
      Rect.fromLTRB(
        found.left * width,
        found.top * _height,
        found.right * width,
        found.bottom * _height,
      ),
  ];
}

void _expect(List<Rect> found, List<Rect> panels) {
  expect(found.length, panels.length, reason: '$found');
  for (final (i, panel) in panels.indexed) {
    expect(
      (found[i].center - panel.center).distance,
      lessThan(8),
      reason: '$i: $found',
    );
  }
}

void main() {
  const topLeft = Rect.fromLTRB(20, 20, 290, 440);
  const topRight = Rect.fromLTRB(310, 20, 580, 440);
  const bottomLeft = Rect.fromLTRB(20, 460, 290, 880);
  const bottomRight = Rect.fromLTRB(310, 460, 580, 880);

  test('a grid is read row by row, from the side the mode says', () {
    const grid = [topLeft, topRight, bottomLeft, bottomRight];
    _expect(_panels(grid), [topRight, topLeft, bottomRight, bottomLeft]);
    _expect(_panels(grid, rightToLeft: false), grid);
  });

  test('a tall panel beside two stacked ones comes first or last', () {
    const tall = Rect.fromLTRB(310, 20, 580, 880);
    _expect(_panels([tall, topLeft, bottomLeft]), [tall, topLeft, bottomLeft]);
  });

  test('dark gutters, frameless and bleeding pictures are told apart', () {
    const grid = [topRight, topLeft, bottomRight, bottomLeft];
    _expect(_panels(grid, paper: 0), grid);
    _expect(_panels(grid, framed: false), grid);
    const upper = Rect.fromLTRB(0, 0, 600, 430);
    const lower = Rect.fromLTRB(0, 450, 600, 900);
    _expect(_panels([upper, lower], framed: false), [upper, lower]);
  });

  test('two pages in one picture are read one after the other', () {
    const upperLeft = Rect.fromLTRB(20, 20, 580, 440);
    const lowerLeft = Rect.fromLTRB(20, 460, 580, 880);
    const upperRight = Rect.fromLTRB(660, 20, 1220, 440);
    const lowerRight = Rect.fromLTRB(660, 460, 1220, 880);
    const spread = [upperRight, lowerRight, upperLeft, lowerLeft];
    _expect(_panels(spread, width: 1240), spread);
  });

  test('a page of one picture, or of none, has no panels', () {
    expect(_panels([const Rect.fromLTRB(20, 20, 580, 880)]), isEmpty);
    expect(_panels(const []), isEmpty);
    // A page number under the one picture is not a second panel.
    expect(
      _panels([
        const Rect.fromLTRB(20, 20, 580, 840),
        const Rect.fromLTRB(290, 860, 310, 875),
      ], framed: false),
      isEmpty,
    );
  });
}
