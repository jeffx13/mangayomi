import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

void main() {
  late BuildContext page;
  late VoidCallback hide;

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<NavigatorState> busy(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) {
            page = context;
            return const Text('page');
          },
        ),
      ),
    );
    hide = showBusyDialog(page, 'Working');
    await settle(tester);
    expect(find.text('Working'), findsOneWidget);
    return Navigator.of(page, rootNavigator: true);
  }

  testWidgets('the busy box goes and leaves what opened over it', (
    tester,
  ) async {
    final navigator = await busy(tester);
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Text('from a link')),
    );
    await settle(tester);
    hide();
    await settle(tester);
    expect(find.text('from a link'), findsOneWidget);

    navigator.pop();
    await settle(tester);
    expect(find.text('Working'), findsNothing);
    expect(find.text('page'), findsOneWidget);
  });

  testWidgets('a busy box that is gone closes nothing else', (tester) async {
    final navigator = await busy(tester);
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Text('over it')),
    );
    await settle(tester);
    navigator.popUntil((route) => route.isFirst);
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Text('from a link')),
    );
    await settle(tester);
    hide();
    await settle(tester);
    expect(find.text('from a link'), findsOneWidget);
  });
}
