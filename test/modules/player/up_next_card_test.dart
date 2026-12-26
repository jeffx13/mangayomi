import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/up_next_card.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('counts down, plays now, or stays', (tester) async {
    var played = false, stayed = false;
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: Center(
            child: UpNextCard(
              secondsLeft: 12,
              name: 'Episode 2',
              onPlayNow: () => played = true,
              onCancel: () => stayed = true,
            ),
          ),
        ),
      ),
    );
    expect(find.text('Next in 12 s'), findsOneWidget);
    // White on the scrim, even in the light theme.
    expect(
      tester.widget<Text>(find.text('Episode 2')).style!.color,
      Colors.white,
    );
    await tester.tap(find.text('Next in 12 s'));
    expect(played, isTrue);
    await tester.tap(find.byTooltip('Stay on this episode'));
    expect(stayed, isTrue);
  });
}
