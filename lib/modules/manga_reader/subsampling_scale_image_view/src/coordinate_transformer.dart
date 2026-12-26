import 'dart:ui' as ui;

/// The rotation a page is shown at: [wideRotation] when it is wider than
/// tall, none otherwise.
int rotationForPage(int wideRotation, int width, int height) =>
    width > height ? wideRotation : 0;

/// Converts between view (screen), source (the page as turned) and file
/// (the pixels as stored) coordinates.
class CoordinateTransformer {
  final double scale;
  final ui.Offset vTranslate;
  final int rotation; // 0, 90, 180, 270
  final int sWidth; // Physical width of the original file
  final int sHeight; // Physical height of the original file

  CoordinateTransformer({
    required this.scale,
    required this.vTranslate,
    required this.rotation,
    required this.sWidth,
    required this.sHeight,
  });

  ui.Offset viewToSource(ui.Offset vCoord) {
    final double sx = (vCoord.dx - vTranslate.dx) / scale;
    final double sy = (vCoord.dy - vTranslate.dy) / scale;
    return ui.Offset(sx, sy);
  }

  ui.Offset sourceToView(ui.Offset sCoord) {
    final double vx = (sCoord.dx * scale) + vTranslate.dx;
    final double vy = (sCoord.dy * scale) + vTranslate.dy;
    return ui.Offset(vx, vy);
  }

  /// Converts a source coordinate rectangle (oriented) to raw physical coordinates in the original file
  ui.Rect fileSRect(ui.Rect sRect) {
    switch (rotation) {
      case 90:
        return ui.Rect.fromLTRB(
          sRect.top,
          sHeight - sRect.right,
          sRect.bottom,
          sHeight - sRect.left,
        );
      case 180:
        return ui.Rect.fromLTRB(
          sWidth - sRect.right,
          sHeight - sRect.bottom,
          sWidth - sRect.left,
          sHeight - sRect.top,
        );
      case 270:
        return ui.Rect.fromLTRB(
          sWidth - sRect.bottom,
          sRect.left,
          sWidth - sRect.top,
          sRect.right,
        );
      case 0:
      default:
        return sRect;
    }
  }

  /// The part of the file that a view rectangle shows, in file pixels
  ui.Rect viewToFileRect(ui.Rect vRect) => fileSRect(
    ui.Rect.fromPoints(
      viewToSource(vRect.topLeft),
      viewToSource(vRect.bottomRight),
    ),
  );

  int get effectiveSWidth {
    return (rotation == 90 || rotation == 270) ? sHeight : sWidth;
  }

  int get effectiveSHeight {
    return (rotation == 90 || rotation == 270) ? sWidth : sHeight;
  }
}
