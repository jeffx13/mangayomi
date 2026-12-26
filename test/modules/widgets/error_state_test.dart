import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/shots.dart';
import '../../support/test_app.dart';

const _connectivity = MethodChannel('dev.fluttercommunity.plus/connectivity');
const _changes = MethodChannel('dev.fluttercommunity.plus/connectivity_status');

void main() {
  setUpAll(() async {
    if (shots != null) await loadShotFonts();
  });

  var links = ['wifi'];
  Future<void> pump(WidgetTester tester, Widget child) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_connectivity, (_) async => links);
    messenger.setMockMethodCallHandler(_changes, (_) async => null);
    addTearDown(() {
      messenger.setMockMethodCallHandler(_connectivity, null);
      messenger.setMockMethodCallHandler(_changes, null);
    });
    await tester.pumpWidget(
      ProviderScope(child: shotApp(Scaffold(body: child))),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('a service that is down is named, its cause under Details', (
    tester,
  ) async {
    links = ['wifi'];
    await pump(
      tester,
      ErrorState(
        who: 'Kitsu',
        detail: 'HTTP 503 from kitsu.app',
        onRetry: () {},
      ),
    );
    expect(find.text("Kitsu isn't answering"), findsOneWidget);
    expect(find.textContaining('503'), findsNothing);
    await tester.tap(find.text('Details'));
    await tester.pump();
    expect(find.textContaining('503'), findsOneWidget);
  });

  testWidgets('what the site answered counts, not what a source made of it', (
    tester,
  ) async {
    links = ['wifi'];
    await pump(
      tester,
      ErrorState(
        detail: SourceFailure(StateError('No element'), SourceProblem.refused),
      ),
    );
    expect(find.text('The site refused the request'), findsOneWidget);
  });

  testWidgets('offline it says so, and loads again once connected', (
    tester,
  ) async {
    links = ['none'];
    var tries = 0;
    await pump(
      tester,
      ErrorState(
        detail: 'SocketException: Failed host lookup',
        onRetry: () => tries++,
      ),
    );
    expect(find.text('No internet connection'), findsOneWidget);
    expect(tries, 0);
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      _changes.name,
      const StandardMethodCodec().encodeSuccessEnvelope(['wifi']),
      (_) {},
    );
    await tester.pump();
    expect(tries, 1);
    expect(find.text('No internet connection'), findsNothing);
  });

  if (shots case final folder?) {
    testWidgets('pictures', (tester) async {
      links = ['wifi'];
      useScreen(tester, const Size(1700, 1900));
      const key = ValueKey('sheet');
      Widget page(Widget child) =>
          SizedBox(width: 393, height: 700, child: Scaffold(body: child));
      await pump(
        tester,
        shotGrid(key, [
          (
            'a service',
            page(ErrorState(who: 'Kitsu', detail: 'HTTP 503', onRetry: () {})),
          ),
          (
            'a source',
            page(
              ErrorState(
                detail: 'HTTP 403',
                onRetry: () {},
                secondaryLabel: 'Open in web view',
                secondaryIcon: Symbols.public_rounded,
                onSecondary: () {},
              ),
            ),
          ),
          (
            'compact',
            page(ErrorState(compact: true, detail: 'what', onRetry: () {})),
          ),
          for (final mood in ShioriMood.values)
            (
              mood.name,
              SizedBox(
                width: 200,
                height: 200,
                child: Center(child: ShioriFace(mood)),
              ),
            ),
        ]),
      );
      await saveShot(tester, key, '$folder/error_state.png');
    });
  }
}
