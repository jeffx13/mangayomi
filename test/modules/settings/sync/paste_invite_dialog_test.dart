import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/join_host.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/pairing_scanner_screen.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/pump_until.dart';
import '../../../support/test_app.dart';

void main() {
  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Consumer(
            builder: (context, ref, _) => Scaffold(
              body: TextButton(
                onPressed: () => pasteInvite(context, ref),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('the field outlives the closing dialog', (tester) async {
    await openDialog(tester);
    await tester.enterText(find.byType(TextField), 'not a link');
    await tester.tap(find.text('Cancel'));
    // Every frame of the closing animation, the field still reads its text.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('a text that is not an invite is refused in place', (
    tester,
  ) async {
    await openDialog(tester);
    await tester.enterText(find.byType(TextField), 'https://example.com');
    await tester.tap(find.text('Pair'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a camera that fails leaves the link to paste', (tester) async {
    // The person said no to the camera.
    const camera = MethodChannel(
      'dev.steenbakker.mobile_scanner/scanner/method',
    );
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      camera,
      (call) async => switch (call.method) {
        'state' => 2,
        'request' => false,
        _ => null,
      },
    );
    addTearDown(() => messenger.setMockMethodCallHandler(camera, null));
    for (final name in ['event', 'deviceOrientation']) {
      final events = EventChannel(
        'dev.steenbakker.mobile_scanner/scanner/$name',
      );
      messenger.setMockStreamHandler(
        events,
        MockStreamHandler.inline(onListen: (_, _) {}),
      );
      addTearDown(() => messenger.setMockStreamHandler(events, null));
    }
    const invite = PairingInvite(
      addresses: ['https://192.168.1.2:1'],
      fingerprint: 'AB',
      code: '1',
    );
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(testApp(const Scaffold(), navigatorKey: navigator));
    PairingInvite? scanned;
    navigator.currentState!
        .push<PairingInvite>(
          MaterialPageRoute(
            builder: (_) => PairingScannerScreen(paste: (_) async => invite),
          ),
        )
        .then((value) => scanned = value);
    final paste = find.text('Paste a pairing link');
    await pumpUntil(tester, () => paste.evaluate().isNotEmpty);
    await tester.tap(paste);
    await pumpUntil(tester, () => scanned != null);
    expect(scanned, same(invite));
  });
}
