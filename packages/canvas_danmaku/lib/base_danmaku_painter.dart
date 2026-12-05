import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:flutter/material.dart';

abstract base class BaseDanmakuPainter extends CustomPainter {
  final int length;
  final List<DanmakuItem> danmakuItems;
  final double fontSize;
  final int fontWeight;
  final double strokeWidth;
  final double devicePixelRatio;
  final double opacity;
  final bool running;
  final int tick;

  static final Paint _paint = Paint()..filterQuality = FilterQuality.low;

  const BaseDanmakuPainter({
    required this.length,
    required this.danmakuItems,
    required this.fontSize,
    required this.fontWeight,
    required this.strokeWidth,
    required this.devicePixelRatio,
    required this.opacity,
    required this.running,
    required this.tick,
  });

  /// Draws [item]'s image at [opacity]: the paint's alpha fades the image, as
  /// Flutter's own paintImage does, so no layer has to be drawn offscreen.
  static void paintImg(
    Canvas canvas,
    DanmakuItem item,
    double dx,
    double dy,
    double devicePixelRatio,
    double opacity,
  ) {
    final img = item.image!;
    _paint.color = Color.fromRGBO(0, 0, 0, opacity);
    if (devicePixelRatio == 1.0) {
      canvas.drawImage(img, Offset(dx, dy), _paint);
    } else {
      final src =
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
      final dst = Rect.fromLTWH(dx, dy, item.width, item.height);
      canvas.drawImageRect(img, src, dst, _paint);
    }
  }

  /// Straight onto [canvas], which records already: a second recorder here
  /// would record every comment twice a frame.
  @override
  void paint(Canvas canvas, Size size) {
    DanmakuItem? suspend;
    for (var i in danmakuItems) {
      if (i.expired) continue;

      if (i.suspend) {
        suspend = i;
        continue;
      }

      paintDanmaku(canvas, size, i);
    }

    if (suspend case final suspend?) {
      paintDanmaku(canvas, size, suspend);
    }
  }

  void paintDanmaku(Canvas canvas, Size size, DanmakuItem item);

  @override
  bool shouldRepaint(covariant BaseDanmakuPainter oldDelegate) {
    return (running && length != 0) ||
        oldDelegate.length != length ||
        oldDelegate.fontSize != fontSize ||
        oldDelegate.fontWeight != fontWeight ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.devicePixelRatio != devicePixelRatio ||
        oldDelegate.opacity != opacity;
  }
}
