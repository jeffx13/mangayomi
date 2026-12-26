import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// [text] in a box 100 wide, where a letter of the test's font is 10.
  Future<Rect> draw(
    WidgetTester tester,
    String text, {
    int maxLines = 2,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 100,
            child: WholeText(
              text,
              maxLines: maxLines,
              style: const TextStyle(fontFamily: 'FlutterTest', fontSize: 10),
            ),
          ),
        ),
      ),
    );
    return tester.getRect(find.text(text));
  }

  testWidgets('words that fit wrap at their full size', (tester) async {
    final drawn = await draw(tester, 'Hide spam comments');
    expect(drawn.width, lessThanOrEqualTo(100));
    expect(drawn.height, 20);
  });

  testWidgets('a word longer than the line gets smaller, not broken', (
    tester,
  ) async {
    final drawn = await draw(tester, 'Heruntergeladen');
    expect(drawn.width, moreOrLessEquals(100, epsilon: 0.1));
    expect(drawn.height, moreOrLessEquals(100 / 15, epsilon: 0.1));
  });

  testWidgets('on one line all of it gets smaller', (tester) async {
    final drawn = await draw(tester, 'Hide spam comments', maxLines: 1);
    expect(drawn.width, moreOrLessEquals(100, epsilon: 0.1));
    expect(drawn.height, lessThan(10));
  });

  testWidgets('a name too long for its lines keeps its end', (tester) async {
    Future<String> cut(String name, {double width = 140, int lines = 2}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: WholeText.name(
              name,
              width: width,
              maxLines: lines,
              style: const TextStyle(fontFamily: 'FlutterTest', fontSize: 10),
            ),
          ),
        ),
      );
      final text = tester.widget<Text>(find.byType(Text));
      expect(text.semanticsLabel ?? text.data, name);
      return text.data!.replaceAll('\u00a0', ' ');
    }

    expect(await cut('Black Clover Season 2'), 'Black Clover Season 2');
    expect(
      await cut('Bleach: Thousand-Year Blood War - The Calamity'),
      'Bleach: … The Calamity',
    );
    expect(
      await cut("Frieren: Beyond Journey's End Season 2"),
      'Frieren: … End Season 2',
    );
    expect(
      await cut("Frieren: Beyond Journey's End Season 2", lines: 1, width: 200),
      'Frieren: … Season 2',
    );
    expect(await cut('关于我转生变成史莱姆这档事 第三季', width: 70), '关于我转生 … 这档事 第三季');
    // One word has no middle to lose.
    expect(await cut('Heruntergeladenes', width: 70), 'Heruntergeladenes');
  });

  testWidgets('a name gets smaller only as far as its normal size', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Center(
            child: WholeText.name(
              'Heruntergeladen',
              width: 100,
              style: TextStyle(fontFamily: 'FlutterTest', fontSize: 10),
            ),
          ),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('Heruntergeladen'));
    expect(text.textScaler!.scale(10), 10);
  });
}
