import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/widgets/creator_names.dart';

import '../../support/test_app.dart';

void main() {
  Manga titled(String author) => Manga(
    source: 'Demo',
    author: author,
    artist: '',
    genre: const [],
    imageUrl: null,
    lang: 'en',
    link: '/series',
    name: 'Series',
    status: Status.ongoing,
    description: '',
    sourceId: null,
  );

  final forty = List.generate(40, (i) => 'Person Number $i').join(', ');

  Future<void> show(
    WidgetTester tester,
    String author, {
    double width = 220,
    double scale = 1,
    TextDirection direction = TextDirection.ltr,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: Directionality(
              textDirection: direction,
              child: MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: SingleChildScrollView(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: width,
                      child: CreatorNames(manga: titled(author)),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The "+N" shown, after checking that it counts the names left out and
  /// that all stands on two lines.
  void expectTwoLines(WidgetTester tester) {
    final names = find.textContaining('Person Number').evaluate().length;
    final more = find.textContaining('+');
    expect(more, findsOneWidget);
    expect(tester.widget<Text>(more).data, '+${40 - names}');
    final tops = {
      for (final text in find.byType(Text).evaluate())
        tester.getTopLeft(find.byWidget(text.widget)).dy.round(),
    };
    expect(tops.length, lessThanOrEqualTo(2));
  }

  testWidgets('forty people take two lines, a tap shows all and folds', (
    tester,
  ) async {
    await show(tester, forty);
    expectTwoLines(tester);

    await tester.tap(find.textContaining('+'));
    await tester.pump();
    expect(find.textContaining('Person Number'), findsNWidgets(40));

    await tester.ensureVisible(find.text('Show less'));
    await tester.tap(find.text('Show less'));
    await tester.pump();
    expectTwoLines(tester);
  });

  testWidgets('large text, a narrow page and right to left keep two lines', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      for (final (width, scale) in [(160.0, 2.0), (120.0, 1.0), (900.0, 3.0)]) {
        await show(
          tester,
          forty,
          width: width,
          scale: scale,
          direction: direction,
        );
        expect(tester.takeException(), isNull);
        final shown = find.textContaining('Person Number').evaluate().length;
        final more = tester.widget<Text>(find.textContaining('+')).data;
        expect(more, '+${40 - shown}', reason: '$width at $scale');
        expect(
          tester.getSize(find.byType(CreatorNames)).height,
          // Two names, each of which may be cut after its own two lines.
          lessThanOrEqualTo(2 * 24 * scale + 24),
          reason: '$width at $scale',
        );
      }
    }
  });

  testWidgets('one name longer than two lines is cut', (tester) async {
    final long = List.filled(30, 'Name').join(' ');
    await show(tester, '$long, Second');
    final name = tester.widget<Text>(find.text(long));
    expect((name.maxLines, name.overflow), (2, TextOverflow.ellipsis));
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('Second'), findsNothing);
    expect(tester.getSize(find.byType(CreatorNames)).height, lessThan(64));
  });

  testWidgets('a few names all stand, with nothing to fold', (tester) async {
    await show(tester, 'Natsu Hyuuga, Itsuki Nanao');
    expect(find.text('Natsu Hyuuga'), findsOneWidget);
    expect(find.text('Itsuki Nanao'), findsOneWidget);
    expect(find.textContaining('+'), findsNothing);
  });
}
