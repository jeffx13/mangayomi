import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/tracker_library_cache.dart';
import 'package:mangayomi/modules/tracker_library/tracker_library_screen.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;
  final theme = testTheme(brightness: Brightness.dark);

  setUpAll(() async {
    db = await openTestDb();
  });

  /// Lets the database answer, which it does in real time.
  Future<void> answers(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('signed out, tracking says so and leads to the sign-in', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const TrackerLibraryScreen()),
        GoRoute(
          path: '/track',
          builder: (_, _) => const Scaffold(body: Text('sign in here')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          theme: theme,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await answers(tester);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(TrackerLibraryScreen)),
    )!;
    expect(find.text(l10n.no_tracker_connected), findsOneWidget);

    await tester.tap(find.widgetWithText(ShioriButton, l10n.login));
    await tester.pumpAndSettle();
    expect(find.text('sign in here'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await answers(tester);
  });

  testWidgets("an account's shelf kept a while ago is asked for again", (
    tester,
  ) async {
    var offline = false;
    MClient.rhttpPool[(
      'dart',
      false,
      MClient.defaultRequestTimeout,
      MClient.defaultConnectTimeout,
      true,
      null,
    )] = MockClient((request) async {
      if (offline) throw http.ClientException('offline');
      final own = request.url.path.contains('@me');
      return http.Response(
        jsonEncode({
          'data': [
            if (own)
              {
                'node': {'id': 1, 'title': 'Read elsewhere'},
                'list_status': {'status': 'watching'},
              },
          ],
        }),
        200,
      );
    });
    addTearDown(MClient.rhttpPool.clear);
    db.writeTxnSync(() {
      db.trackPreferences.putSync(
        TrackPreference(
          syncId: 1,
          username: 'me',
          oAuth: jsonEncode(
            OAuth(
              accessToken: 't',
              expiresIn: DateTime(2100).millisecondsSinceEpoch,
            ).toJson(),
          ),
        ),
      );
      db.trackerLibraryCaches.putSync(
        TrackerLibraryCache()
          ..key = '1-anime-Continue watching'
          ..tracks = [TrackSearch(title: 'Kept', coverUrl: '')]
          ..savedAt = DateTime.now().subtract(const Duration(hours: 1)),
      );
    });
    useScreen(tester, const Size(400, 1300));

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: theme,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TrackerLibraryScreen(),
        ),
      ),
    );
    await answers(tester);

    expect(find.text('Read elsewhere'), findsOneWidget);
    expect(find.text('Kept'), findsNothing);

    // Refreshed without a connection, what was on screen stays.
    offline = true;
    await tester.tap(find.byIcon(Symbols.refresh_rounded));
    await answers(tester);
    expect(find.text('Read elsewhere'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }, timeout: const Timeout(Duration(minutes: 1)));
}
