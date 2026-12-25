import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/gesture_hint_overlay.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('names every gesture, fits a landscape phone, taps away', (
    tester,
  ) async {
    useScreen(tester, const Size(780, 360));
    var dismissed = false;
    await tester.pumpWidget(
      testApp(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(780, 360),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: GestureHintOverlay(onDismiss: () => dismissed = true),
          ),
        ),
        theme: testTheme(brightness: Brightness.dark),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.textContaining('brightness'), findsOneWidget);
    expect(find.textContaining('volume'), findsOneWidget);
    await tester.tap(find.text('Tap anywhere to continue'));
    expect(dismissed, isTrue);
  });
}
