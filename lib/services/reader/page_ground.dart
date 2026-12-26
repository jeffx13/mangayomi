// The choosing is ported from chooseBackground in Mihon's ImageUtil.kt, Apache
// License 2.0, Copyright 2015 Javier Tomás, 2024 Mihon Open Source Project.
library;

import 'dart:math';
import 'dart:typed_data';

/// ARGB colors: [color] alone in a view wider than tall, else a fade from
/// [top] to [bottom], the same three where the ground is flat.
typedef PageGround = ({int color, int top, int bottom});

const _white = 0xFFFFFFFF;

PageGround _flat(int color) => (color: color, top: color, bottom: color);

bool _isDark(int c) =>
    (c >> 16 & 0xFF) < 40 &&
    (c >> 8 & 0xFF) < 40 &&
    (c & 0xFF) < 40 &&
    (c >> 24 & 0xFF) > 200;

bool _isWhite(int c) => (c >> 16 & 0xFF) + (c >> 8 & 0xFF) + (c & 0xFF) > 740;

bool _isClose(int a, int b) =>
    ((a >> 16 & 0xFF) - (b >> 16 & 0xFF)).abs() < 30 &&
    ((a >> 8 & 0xFF) - (b >> 8 & 0xFF)).abs() < 30 &&
    ((a & 0xFF) - (b & 0xFF)).abs() < 30;

/// The ground of a page from a small copy of it: [rgba] holds [width] by
/// [height] pixels of four bytes each.
PageGround choosePageGround(Uint8List rgba, int width, int height) {
  if (width < 50 || height < 50) return _flat(_white);
  int pixel(int x, int y) {
    final i = (y.clamp(0, height - 1) * width + x.clamp(0, width - 1)) * 4;
    return rgba[i + 3] << 24 | rgba[i] << 16 | rgba[i + 1] << 8 | rgba[i + 2];
  }

  // Past the outermost line, where a scan often has a shadow.
  final top = max(1, (height * 0.004).round());
  final bot = height - top;
  final left = (width * 0.0275).toInt();
  final right = width - left;
  final midX = width ~/ 2;
  final midY = height ~/ 2;
  final offsetX = (width * 0.01).toInt();
  final leftOffsetX = left - offsetX;
  final rightOffsetX = right + offsetX;

  final topLeft = pixel(left, top);
  final topRight = pixel(right, top);
  final midLeft = pixel(left, midY);
  final midRight = pixel(right, midY);
  final topCenter = pixel(midX, top);
  final botLeft = pixel(left, bot);
  final botCenter = pixel(midX, bot);
  final botRight = pixel(right, bot);

  final topLeftIsDark = _isDark(topLeft);
  final topRightIsDark = _isDark(topRight);
  final midLeftIsDark = _isDark(midLeft);
  final midRightIsDark = _isDark(midRight);
  final topMidIsDark = _isDark(topCenter);
  final botLeftIsDark = _isDark(botLeft);
  final botRightIsDark = _isDark(botRight);

  var darkGround =
      (topLeftIsDark &&
          (botLeftIsDark ||
              botRightIsDark ||
              topRightIsDark ||
              midLeftIsDark ||
              topMidIsDark)) ||
      (topRightIsDark &&
          (botRightIsDark || botLeftIsDark || midRightIsDark || topMidIsDark));

  // One color all round, which is not white.
  final around = [topLeft, topCenter, topRight, botRight, botCenter, botLeft];
  var oneColor = true;
  for (var i = 0; i < around.length; i++) {
    oneColor =
        oneColor &&
        !_isWhite(around[i]) &&
        _isClose(around[i], around[(i + 1) % around.length]);
  }
  if (oneColor) return _flat(topLeft);

  final whiteCorners = [
    topLeft,
    topRight,
    botLeft,
    botRight,
  ].where(_isWhite).length;
  if (whiteCorners > 2) darkGround = false;

  var black = topLeftIsDark
      ? topLeft
      : topRightIsDark
      ? topRight
      : botLeftIsDark
      ? botLeft
      : botRightIsDark
      ? botRight
      : _white;

  var overallWhite = 0;
  var overallBlack = 0;
  var topBlackStreak = 0;
  var topWhiteStreak = 0;
  var botBlackStreak = 0;
  var botWhiteStreak = 0;
  for (final x in [left, right, leftOffsetX, rightOffsetX]) {
    var whiteRun = 0;
    var whites = 0;
    var blackRun = 0;
    var blacks = 0;
    var blackStreak = false;
    var whiteStreak = false;
    final onMargin = x == left || x == right;
    final onRight = x == right || x == rightOffsetX;
    for (var y = 0, index = 0; y < height; y += height ~/ 25, index++) {
      final here = pixel(x, y);
      final beyond = pixel(x + (x < width ~/ 2 ? -offsetX : offsetX), y);
      if (_isWhite(here)) {
        whiteRun++;
        whites++;
        if (onMargin) overallWhite++;
        if (whiteRun > 14) whiteStreak = true;
        if (whiteRun > 6 && whiteRun >= index - 1) topWhiteStreak = whiteRun;
      } else {
        whiteRun = 0;
        if (_isDark(here) && _isDark(beyond)) {
          blacks++;
          if (onMargin) overallBlack++;
          blackRun++;
          if (blackRun >= 14) blackStreak = true;
          continue;
        }
      }
      if (blackRun > 6 && blackRun >= index - 1) topBlackStreak = blackRun;
      blackRun = 0;
    }
    if (blackRun > 6) {
      botBlackStreak = blackRun;
    } else if (whiteRun > 6) {
      botWhiteStreak = whiteRun;
    }

    int blackOnRight() => topRightIsDark
        ? topRight
        : botRightIsDark
        ? botRight
        : black;
    if (blacks > 22) {
      if (onRight) black = blackOnRight();
      darkGround = true;
      overallWhite = 0;
      break;
    } else if (blackStreak) {
      darkGround = true;
      if (onRight) black = blackOnRight();
      if (blacks > 18) {
        overallWhite = 0;
        break;
      }
    } else if (whiteStreak || whites > 22) {
      darkGround = false;
    }
  }

  final topIsBlackStreak = topBlackStreak > topWhiteStreak;
  final bottomIsBlackStreak = botBlackStreak > botWhiteStreak;
  if (overallWhite > 9 && overallWhite > overallBlack) darkGround = false;
  if (topIsBlackStreak && bottomIsBlackStreak) darkGround = true;

  final color = darkGround ? black : _white;
  final blackToWhite = (color: color, top: black, bottom: _white);
  final whiteToBlack = (color: color, top: _white, bottom: black);

  if (darkGround && _isWhite(botLeft) && _isWhite(botRight)) {
    return blackToWhite;
  }
  if (darkGround && _isWhite(topLeft) && _isWhite(topRight)) {
    return whiteToBlack;
  }
  if (darkGround) return _flat(black);
  if (topIsBlackStreak ||
      topLeftIsDark &&
          topRightIsDark &&
          _isDark(pixel(leftOffsetX, top)) &&
          _isDark(pixel(rightOffsetX, top)) &&
          (topMidIsDark || overallBlack > 9)) {
    return blackToWhite;
  }
  if (bottomIsBlackStreak ||
      botLeftIsDark &&
          botRightIsDark &&
          _isDark(pixel(leftOffsetX, bot)) &&
          _isDark(pixel(rightOffsetX, bot)) &&
          (_isDark(botCenter) || overallBlack > 9)) {
    return whiteToBlack;
  }
  return _flat(_white);
}
