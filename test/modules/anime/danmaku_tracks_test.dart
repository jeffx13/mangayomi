import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<DanmakuController<void>> pump(
    WidgetTester tester, {
    DanmakuOption option = const DanmakuOption(safeArea: false),
  }) async {
    late DanmakuController<void> controller;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          // 26 pt a track in the test font: three tracks
          child: SizedBox(
            width: 400,
            height: 80,
            child: DanmakuScreen<void>(
              createdController: (c) => controller = c,
              option: option,
            ),
          ),
        ),
      ),
    );
    return controller;
  }

  testWidgets('same-time scroll comments take a track each, top to bottom', (
    tester,
  ) async {
    final controller = await pump(tester);
    for (var i = 0; i < 3; i++) {
      controller.addDanmaku(DanmakuContentItem('comment $i'));
    }
    final tops = controller.scrollDanmaku.map((e) => e.yPosition).toList();
    expect(tops.toSet(), hasLength(3));
    expect(tops, [...tops]..sort());
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a comment no track can take is dropped', (tester) async {
    final controller = await pump(tester);
    for (var i = 0; i < 4; i++) {
      controller.addDanmaku(DanmakuContentItem('comment $i'));
    }
    expect(controller.scrollDanmaku, hasLength(3));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('massive mode stacks them instead of dropping', (tester) async {
    final controller = await pump(
      tester,
      option: const DanmakuOption(safeArea: false, massiveMode: true),
    );
    for (var i = 0; i < 5; i++) {
      controller.addDanmaku(DanmakuContentItem('comment $i'));
    }
    expect(controller.scrollDanmaku, hasLength(5));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('top comments each hold their own track', (tester) async {
    final controller = await pump(tester);
    for (var i = 0; i < 4; i++) {
      controller.addDanmaku(
        DanmakuContentItem('top $i', type: DanmakuItemType.top),
      );
    }
    final tops = controller.staticDanmaku.map((e) => e.yPosition);
    expect(tops.toSet(), hasLength(3));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('after a seek a comment is back where it would be by now', (
    tester,
  ) async {
    final controller = await pump(tester);
    controller
      ..pause()
      ..addDanmaku(DanmakuContentItem('half way'), elapsed: 0.5)
      ..addDanmaku(DanmakuContentItem('just in'), elapsed: 0.1)
      ..addDanmaku(
        DanmakuContentItem('top', type: DanmakuItemType.top),
        elapsed: 0.8,
      );
    final [half, justIn] = controller.scrollDanmaku;
    expect(half.xPosition, moreOrLessEquals((400 - half.width) / 2));
    expect(justIn.xPosition, lessThan(400));
    expect(
      justIn.yPosition == half.yPosition,
      justIn.xPosition >= half.xPosition + half.width,
      reason: 'the same track only where they do not overlap',
    );

    // the top one has a fifth of its 5 seconds left
    controller.resume();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(controller.staticDanmaku, hasLength(1));
    await tester.pump(const Duration(milliseconds: 600));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(controller.staticDanmaku, isEmpty);
    expect(controller.scrollDanmaku, hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a top comment wider than the picture scrolls', (tester) async {
    final controller = await pump(tester);
    controller.addDanmaku(
      DanmakuContentItem('wide ' * 20, type: DanmakuItemType.top),
    );
    expect(controller.staticDanmaku, isEmpty);
    expect(controller.scrollDanmaku, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the smallest area still has a track', (tester) async {
    final controller = await pump(
      tester,
      option: const DanmakuOption(safeArea: false, area: 0.1),
    );
    controller.addDanmaku(DanmakuContentItem('comment'));
    expect(controller.scrollDanmaku, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });
}
