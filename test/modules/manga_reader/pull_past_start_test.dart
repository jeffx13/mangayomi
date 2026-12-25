import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga_reader/utils/webtoon_scroll_physics.dart';
import 'package:mangayomi/modules/manga_reader/widgets/pull_past_start.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late int pulled;
  late ScrollController strip;

  Future<void> pumpStrip(WidgetTester tester, {double at = 0}) async {
    pulled = 0;
    strip = ScrollController(initialScrollOffset: at);
    addTearDown(strip.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: PullPastStart(
          distance: 200,
          onPulled: () => pulled++,
          child: ListView(
            controller: strip,
            physics: const WebtoonScrollPhysics(),
            children: [for (var i = 0; i < 9; i++) const SizedBox(height: 600)],
          ),
        ),
      ),
    );
  }

  testWidgets('a long pull from the start is told once', (tester) async {
    await pumpStrip(tester);
    final finger = await tester.startGesture(const Offset(400, 100));
    for (var i = 0; i < 40; i++) {
      await finger.moveBy(const Offset(0, 10));
    }
    await finger.up();
    expect(pulled, 1);
  });

  testWidgets('a short pull, and a drag on, are not', (tester) async {
    await pumpStrip(tester);
    await tester.dragFrom(const Offset(400, 100), const Offset(0, 180));
    expect(pulled, 0);
    await tester.dragFrom(const Offset(400, 500), const Offset(0, -400));
    expect(pulled, 0);
    expect(strip.offset, greaterThan(0));
  });

  testWidgets('scrolling back to the start stops there', (tester) async {
    await pumpStrip(tester, at: 50);
    await tester.dragFrom(const Offset(400, 100), const Offset(0, 450));
    expect(strip.offset, 0);
    expect(pulled, 0);
  });
}
