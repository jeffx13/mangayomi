import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/after_undo.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

void main() {
  final done = <String>[];

  Future<void Function()> show(WidgetTester tester) async {
    done.clear();
    await tester.pumpWidget(
      testApp(const Scaffold(), navigatorKey: navigatorKey),
    );
    final stop = toastWithUndo(
      'Removed',
      act: () => done.add('act'),
      undo: () => done.add('undo'),
    );
    await tester.pumpAndSettle();
    return stop;
  }

  testWidgets('what waits for Undo is done once the message is gone', (
    tester,
  ) async {
    await show(tester);
    await tester.pump(const Duration(seconds: 9));
    expect(find.text('Removed'), findsOneWidget);
    expect(done, isEmpty);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Removed'), findsNothing);
    expect(done, ['act']);
  });

  testWidgets('Undo keeps it from being done', (tester) async {
    await show(tester);
    await tester.tap(find.text('Undo'));
    await tester.pump(const Duration(minutes: 1));
    expect(done, ['undo']);
  });

  testWidgets('leaving the app does it, and takes the message along', (
    tester,
  ) async {
    await show(tester);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(done, ['act']);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
    await tester.pump(const Duration(minutes: 1));
    expect(done, ['act']);
  });

  testWidgets('it waits for a message that a screen reader keeps open', (
    tester,
  ) async {
    await show(tester);
    keptMessages.value++;
    await tester.pump(const Duration(minutes: 1));
    expect(done, isEmpty);
    keptMessages.value--;
    expect(done, ['act']);
  });

  testWidgets('stopped, neither happens and the message goes', (tester) async {
    final stop = await show(tester);
    stop();
    await tester.pumpAndSettle();
    expect(find.text('Removed'), findsNothing);
    await tester.pump(const Duration(minutes: 1));
    expect(done, isEmpty);
  });
}
