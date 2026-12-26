import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/cover_hero.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const picture = Key('page cover');

  /// A title shown twice, whose page takes the cover that was tapped.
  Widget list({required bool still}) => MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: child!,
    ),
    home: Builder(
      builder: (context) => Column(
        children: [
          for (var i = 0; i < 2; i++)
            CoverFlight(
              mangaId: 1,
              image: null,
              builder: (context, fly, leaving) => GestureDetector(
                key: Key('cover $i'),
                onTap: () {
                  leaving();
                  final flight = takeCoverFlight(1)!;
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => Align(
                        alignment: Alignment.bottomRight,
                        child: Hero(
                          tag: flight.tag,
                          flightShuttleBuilder: coverShuttle,
                          child: const SizedBox(
                            key: picture,
                            width: 100,
                            height: 150,
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: fly(
                  const ColoredBox(
                    color: Colors.red,
                    child: SizedBox(width: 40, height: 60),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  testWidgets('the tapped cover flies into the page', (tester) async {
    await tester.pumpWidget(list(still: false));
    final from = tester.getTopLeft(find.byKey(const Key('cover 1')));
    final to = tester.view.physicalSize / tester.view.devicePixelRatio;
    await tester.tap(find.byKey(const Key('cover 1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final at = tester.getTopLeft(find.byKey(picture));
    expect(at.dy, greaterThan(from.dy));
    expect(at.dy, lessThan(to.height - 150));
    await tester.pumpAndSettle();
  });

  testWidgets('nothing flies with motion off', (tester) async {
    await tester.pumpWidget(list(still: true));
    await tester.tap(find.byKey(const Key('cover 0')));
    await tester.pump();
    expect(find.byType(Hero, skipOffstage: false), findsOne);
  });
}
