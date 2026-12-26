import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The one shader every page is drawn with; null where shaders cannot run.
final sharpenShaderProvider = FutureProvider<ui.FragmentShader?>((ref) async {
  try {
    final program = await ui.FragmentProgram.fromAsset(
      'shaders/page_sharpen.frag',
    );
    return program.fragmentShader();
  } catch (error, stack) {
    recordError(error, stack: stack, source: 'reader_sharpen');
    return null;
  }
});

/// How pages are drawn sharper: [always], or only where one is enlarged, on a
/// screen of [pixelRatio].
typedef Sharpening = ({
  ui.FragmentShader shader,
  bool always,
  double pixelRatio,
});

/// Null where pages are drawn as they are.
Sharpening? sharpeningOf(BuildContext context, WidgetRef ref) {
  final when = ref.watch(sharpenPagesStateProvider);
  if (when == SharpenPages.off) return null;
  final shader = ref.watch(sharpenShaderProvider).value;
  if (shader == null) return null;
  return (
    shader: shader,
    always: when == SharpenPages.on,
    pixelRatio: MediaQuery.devicePixelRatioOf(context),
  );
}

/// Draws [source] of [image] into [into], sharpened as [how] says. [shown] is
/// how large one pixel of the page is drawn, in logical pixels.
void drawPageImage(
  Canvas canvas,
  ui.Image image,
  Rect source,
  Rect into,
  Paint paint, {
  required Sharpening? how,
  required double shown,
}) {
  if (how == null || !(how.always || shown * how.pixelRatio > 1.05)) {
    canvas.drawImageRect(image, source, into, paint);
    return;
  }
  final scale = Size(into.width / source.width, into.height / source.height);
  how.shader
    ..setFloat(0, into.left - source.left * scale.width)
    ..setFloat(1, into.top - source.top * scale.height)
    ..setFloat(2, image.width * scale.width)
    ..setFloat(3, image.height * scale.height)
    ..setFloat(4, 1 / image.width)
    ..setFloat(5, 1 / image.height)
    ..setImageSampler(0, image, filterQuality: FilterQuality.low);
  canvas.drawRect(
    into,
    Paint()
      ..isAntiAlias = paint.isAntiAlias
      ..colorFilter = paint.colorFilter
      ..shader = how.shader,
  );
}

/// [child], a still picture, painted sharpened in its place as [fit] puts it.
class SharpImage extends StatelessWidget {
  const SharpImage({
    super.key,
    required this.image,
    required this.fit,
    required this.how,
    this.color,
    this.colorBlendMode,
    required this.child,
  });

  final ui.Image image;
  final BoxFit fit;
  final Sharpening how;
  final Color? color;
  final BlendMode? colorBlendMode;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _SharpPainter(
      image,
      fit,
      how,
      color == null
          ? null
          : ColorFilter.mode(color!, colorBlendMode ?? BlendMode.srcIn),
    ),
    // Laid out as ever; only its paint is left out.
    child: Visibility(
      visible: false,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: child,
    ),
  );
}

class _SharpPainter extends CustomPainter {
  _SharpPainter(this.image, this.fit, this.how, this.filter);

  final ui.Image image;
  final BoxFit fit;
  final Sharpening how;
  final ColorFilter? filter;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Size(image.width.toDouble(), image.height.toDouble());
    final sizes = applyBoxFit(fit, whole, size);
    final source = Alignment.center.inscribe(sizes.source, Offset.zero & whole);
    final into = Alignment.center.inscribe(
      sizes.destination,
      Offset.zero & size,
    );
    drawPageImage(
      canvas,
      image,
      source,
      into,
      Paint()
        ..isAntiAlias = false
        ..filterQuality = FilterQuality.medium
        ..colorFilter = filter,
      how: how,
      shown: into.width / source.width,
    );
  }

  @override
  bool shouldRepaint(_SharpPainter old) =>
      old.image != image ||
      old.fit != fit ||
      old.how != how ||
      old.filter != filter;
}
