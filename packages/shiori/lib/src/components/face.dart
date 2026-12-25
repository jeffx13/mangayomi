import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// How the app's mark looks at one from an empty page or a failed one.
enum ShioriMood {
  /// Nothing here yet.
  smiling,

  /// Nothing new.
  asleep,

  /// Nothing found.
  searching,

  /// Something is wrong.
  worried,
}

/// The app's mark, the gate with its face, drawn in the color of words.
class ShioriFace extends StatelessWidget {
  const ShioriFace(this.mood, {super.key, this.width = 104});

  final ShioriMood mood;
  final double width;

  /// The mark's own size, in the units of its drawing in tool/app_icon.py.
  static const _size = Size(529.2, 474.8);

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(width, width * _size.height / _size.width),
      painter: _FacePainter(mood, context.shiori.color.fg),
    ),
  );
}

class _FacePainter extends CustomPainter {
  const _FacePainter(this.mood, this.color);

  final ShioriMood mood;
  final Color color;

  static final Path _gate = Path()
    ..moveTo(8.6, 0.6)
    ..lineTo(519, 0.6)
    ..lineTo(519, 85.3)
    ..lineTo(460.1, 85.3)
    ..cubicTo(460.7, 207.4, 485.9, 313, 528.8, 398.2)
    ..lineTo(468.9, 474.1)
    ..cubicTo(412.3, 374.6, 377.6, 234.9, 375.9, 85.3)
    ..lineTo(153.8, 85.3)
    ..cubicTo(152.1, 234.9, 116.4, 374.6, 60.2, 474.1)
    ..lineTo(0.3, 398.2)
    ..cubicTo(42.7, 313, 67.9, 207.4, 68.5, 85.3)
    ..lineTo(8.6, 85.3)
    ..close();

  static final Path _smile = Path()
    ..moveTo(199.8, 254.1)
    ..cubicTo(224.8, 254.1, 227.3, 298.5, 222.3, 311.5)
    ..cubicTo(214.8, 331.8, 184.8, 331.8, 177.3, 309.6)
    ..cubicTo(172.3, 287.4, 174.8, 254.1, 199.8, 254.1)
    ..close()
    ..moveTo(327.8, 254.1)
    ..cubicTo(352.8, 254.1, 355.3, 298.5, 350.3, 311.5)
    ..cubicTo(342.8, 331.8, 312.8, 331.8, 305.3, 309.6)
    ..cubicTo(300.3, 287.4, 302.8, 254.1, 327.8, 254.1)
    ..close()
    ..moveTo(220.8, 375.1)
    ..cubicTo(225.8, 370.1, 229.8, 373.1, 237.8, 380.1)
    ..quadraticBezierTo(263.8, 397.6, 289.8, 380.1)
    ..cubicTo(297.8, 373.1, 301.8, 370.1, 306.8, 375.1)
    ..cubicTo(310.8, 380.1, 307.8, 382.1, 303.8, 386.1)
    ..quadraticBezierTo(263.8, 426.8, 223.8, 386.1)
    ..cubicTo(219.8, 382.1, 216.8, 380.1, 220.8, 375.1)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / ShioriFace._size.width);
    final fill = Paint()..color = color;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;
    void eyes(double left, double right, double y, double w, double h) {
      for (final x in [left, right]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          fill,
        );
      }
    }

    canvas.drawPath(_gate, fill);
    switch (mood) {
      case ShioriMood.smiling:
        canvas.drawPath(_smile, fill);
      case ShioriMood.asleep:
        canvas.drawPath(
          Path()
            ..moveTo(177.8, 291.1)
            ..relativeQuadraticBezierTo(22, 22, 44, 0)
            ..moveTo(305.8, 291.1)
            ..relativeQuadraticBezierTo(22, 22, 44, 0)
            ..moveTo(241.8, 377.1)
            ..relativeQuadraticBezierTo(22, 14, 44, 0),
          line,
        );
      case ShioriMood.searching:
        eyes(213.8, 343.8, 285.1, 40, 56);
        canvas.drawLine(
          const Offset(245.8, 379.1),
          const Offset(281.8, 379.1),
          line,
        );
      case ShioriMood.worried:
        eyes(199.8, 327.8, 295.1, 38, 52);
        canvas.drawPath(
          Path()
            ..moveTo(233.8, 387.1)
            ..relativeQuadraticBezierTo(30, -26, 60, 0)
            ..moveTo(171.8, 247.1)
            ..relativeLineTo(36, -14)
            ..moveTo(355.8, 247.1)
            ..relativeLineTo(-36, -14),
          line,
        );
    }
  }

  @override
  bool shouldRepaint(_FacePainter old) =>
      old.mood != mood || old.color != color;
}
