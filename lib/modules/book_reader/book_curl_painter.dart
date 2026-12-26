import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class CurlPainter extends CustomPainter {
  CurlPainter({
    required this.under,
    required this.sheet,
    required this.rubber,
    required this.shader,
    required this.corner,
    required this.finger,
    required this.radius,
    required this.paper,
  }) : super(repaint: finger);

  final ui.Image? under, sheet;

  final bool rubber;
  final ui.FragmentShader? shader;
  final Offset corner;
  final ValueListenable<Offset> finger;
  final double radius;
  final Color paper;

  void _picture(Canvas canvas, Rect rect, ui.Image image) => paintImage(
    canvas: canvas,
    rect: rect,
    image: image,
    fit: BoxFit.fill,
    filterQuality: FilterQuality.medium,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    if (under case final image?) _picture(canvas, rect, image);
    final image = sheet, s = shader;
    if (image == null) return;
    final p = finger.value;
    if (rubber) return _picture(canvas, rect.shift(p - corner), image);
    if (s == null) return;
    var i = 0;
    for (final v in [
      size.width,
      size.height,
      corner.dx,
      corner.dy,
      p.dx,
      p.dy,
      radius,
      paper.r,
      paper.g,
      paper.b,
      paper.a,
    ]) {
      s.setFloat(i++, v);
    }
    // Filtered: the capture is drawn bent and at other scales.
    s.setImageSampler(0, image, filterQuality: FilterQuality.medium);
    canvas.drawRect(rect, Paint()..shader = s);
  }

  @override
  bool shouldRepaint(CurlPainter old) =>
      old.under != under ||
      old.sheet != sheet ||
      old.rubber != rubber ||
      old.corner != corner ||
      old.radius != radius ||
      old.paper != paper;
}
