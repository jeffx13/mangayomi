import 'package:bot_toast/bot_toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/main_view/widgets/mode_bars.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/router/router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The binding answers every request with a 400: step out of it for the
    // one download of the Isar core.
  });

  setUp(() async {
    await openTestDb();
    isar.writeTxnSync(
      () => isar.settings.putSync(
        Settings()
          ..id = 227
          ..incognitoMode = true,
      ),
    );
  });

  testWidgets('a tap on the words of a band ends its mode, with Undo', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    tester.view.padding = const FakeViewPadding(top: 59);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: navigatorKey,
          builder: BotToastInit(),
          theme: testTheme(brightness: Brightness.dark),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: Consumer(
                builder: (context, ref, _) => IncognitoModeBar(
                  incognitoMode: ref.watch(incognitoModeStateProvider),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(IncognitoModeBar));
    final l10n = AppLocalizations.of(context)!;
    bool on() =>
        ProviderScope.containerOf(context).read(incognitoModeStateProvider);

    // The clock's strip belongs to the iPhone's tap to the top.
    await tester.tapAt(const Offset(196, 20));
    await tester.pumpAndSettle();
    expect(on(), isTrue);

    await tester.tap(find.text(l10n.incognito_mode));
    await tester.pumpAndSettle();
    expect(on(), isFalse);
    expect(
      find.text(l10n.mode_turned_off(l10n.incognito_mode)),
      findsOneWidget,
    );

    await tester.tap(find.text(l10n.undo));
    await tester.pumpAndSettle();
    expect(on(), isTrue);
    BotToast.cleanAll();
    await tester.pumpAndSettle();
  });
}
