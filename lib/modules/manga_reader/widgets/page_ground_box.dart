import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/ffi_image_decoder.dart';
import 'package:mangayomi/modules/manga_reader/widgets/color_filter_widget.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/reader/page_ground.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Works out [page]'s ground from its file, once for each file.
Future<void> askForGround(
  UChapDataPreload page, {
  String? path,
  required bool cropBorders,
}) async {
  if (page.isTransitionPage) return;
  final file = path ?? await page.getLocalFilePath;
  if (file == null || file == page.groundFile) return;
  page.groundFile = file;
  final ground = await ffiImageDecoder.getPageGroundAsync(
    file,
    region: page.srcRect,
    // With the borders cropped the page is shown from another copy of it.
    keep: !cropBorders,
  );
  if (ground != null) page.ground.value = ground;
}

/// [ground] as it is painted: flat where there is none to fade. Always a
/// gradient, so that one eases into the next.
LinearGradient? pageGroundFade(PageGround? ground, Orientation view) {
  if (ground == null) return null;
  final wide = view == Orientation.landscape;
  final top = Color(wide ? ground.color : ground.top);
  final bottom = Color(wide ? ground.color : ground.bottom);
  return LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [top, top, bottom, bottom],
  );
}

/// With hard edges: between two pages that turn, soft ones would let what lies
/// under them through.
class _GroundPainter extends CustomPainter {
  const _GroundPainter(this.fade);

  final LinearGradient fade;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.drawRect(
      box,
      Paint()
        ..isAntiAlias = false
        ..shader = fade.createShader(box),
    );
  }

  @override
  bool shouldRepaint(_GroundPainter old) => old.fade != fade;
}

/// [ground] painted, under the page's own color filters; nothing where there
/// is none. With [ease], one ground turns into the next.
class PageGroundPaint extends ConsumerWidget {
  const PageGroundPaint(this.ground, {super.key, this.ease = false});

  final PageGround? ground;
  final bool ease;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fade = pageGroundFade(ground, MediaQuery.orientationOf(context));
    if (fade == null) return const SizedBox.shrink();
    return withPageFilters(
      ease
          ? AnimatedContainer(
              duration: ShioriMotion.of(context, ShioriMotion.standard),
              decoration: BoxDecoration(gradient: fade),
            )
          : CustomPaint(painter: _GroundPainter(fade)),
      context,
      ref,
    );
  }
}

/// [child] over the ground of [page], where the reader takes it from the page:
/// plain until it is known.
class PageGroundBox extends ConsumerWidget {
  const PageGroundBox({super.key, required this.page, required this.child});

  final UChapDataPreload page;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final follows =
        ref.watch(backgroundColorStateProvider) == BackgroundColor.automatic;
    if (follows) {
      unawaited(
        askForGround(page, cropBorders: ref.watch(cropBordersStateProvider)),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        ValueListenableBuilder(
          valueListenable: page.ground,
          builder: (context, ground, _) =>
              PageGroundPaint(follows ? ground : null),
        ),
        child,
      ],
    );
  }
}

/// [builder] with the ground of the page on show, anew as it is [turned] to
/// or becomes known; [ground] gives null where it is not the page's.
class PageGroundListener extends StatelessWidget {
  const PageGroundListener({
    super.key,
    required this.turned,
    required this.ground,
    required this.builder,
    this.child,
  });

  final Listenable turned;
  final ValueListenable<PageGround?>? Function() ground;
  final Widget Function(BuildContext, PageGround?, Widget?) builder;
  final Widget? child;

  static final _none = ValueNotifier<PageGround?>(null);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: turned,
    child: child,
    builder: (context, child) => ValueListenableBuilder(
      valueListenable: ground() ?? _none,
      builder: builder,
      child: child,
    ),
  );
}
