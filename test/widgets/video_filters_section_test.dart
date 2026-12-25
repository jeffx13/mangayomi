import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/player/utils/video_filters.dart';
import 'package:mangayomi/modules/player/widgets/video_filters_section.dart';

import '../support/test_app.dart';
import '../support/test_db.dart';

void main() {
  setUp(openTestDb);

  Widget host(Widget child) => ProviderScope(
    child: testApp(
      Scaffold(body: child),
      theme: testTheme(brightness: Brightness.dark),
    ),
  );

  testWidgets('an adjustment the output cannot show is not offered', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        VideoFiltersSection(
          available: availableVideoFilters(softwareOutput: true),
          onApply: (_, _) {},
        ),
      ),
    );
    expect(find.byType(Slider), findsNWidgets(4));
    expect(find.text('Gamma'), findsNothing);
  });

  testWidgets('every adjustment is offered otherwise', (tester) async {
    await tester.pumpWidget(
      host(
        VideoFiltersSection(
          available: availableVideoFilters(softwareOutput: false),
          onApply: (_, _) {},
        ),
      ),
    );
    expect(find.byType(Slider), findsNWidgets(VideoFilter.values.length));
  });

  testWidgets('the layer adjusts what is beneath it, not what is above', (
    tester,
  ) async {
    isar.writeTxnSync(() {
      isar.settings.putSync(
        isar.settings.getSync(227)!..playerVideoFilters = [50, 0, 0, 0, 0],
      );
    });
    const beneath = Color(0xFF404040);
    const above = Color(0xFF00FF00);
    final boundary = GlobalKey();
    await tester.pumpWidget(
      host(
        RepaintBoundary(
          key: boundary,
          child: const Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: beneath),
              SoftwareVideoFilterLayer(),
              Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 100,
                  height: 100,
                  child: ColoredBox(color: above),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final pixels = await tester.runAsync(() async {
      final render =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await render.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      int at(int x, int y) => data!.getUint32((y * image.width + x) * 4);
      return (at(50, 50), at(400, 400));
    });

    expect(pixels!.$1, 0x00FF00FF, reason: 'above the layer: unchanged');
    // 0x40 + 50% of 255 = 0xBF or so, in each channel.
    final red = pixels.$2 >> 24;
    expect(red, closeTo(0xBF, 2), reason: 'beneath the layer: brightened');
  });
}
