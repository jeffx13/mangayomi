import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/platform.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

const _url = 'https://www.iyf.tv/api?page=1';
final _asks = find.text("iyf.tv wants to know you're human");

void main() {
  setUpAll(openTestDb);

  /// Whether the web view's site lets the app in.
  var passes = true;

  Future<GoRouter> open(
    WidgetTester tester,
    Widget page, {
    Size size = const Size(400, 860),
  }) async {
    useScreen(tester, size);
    final router = GoRouter(
      navigatorKey: navigatorKey,
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: page),
        ),
        GoRoute(
          path: '/animePlayerView',
          builder: (_, _) => const Scaffold(body: Text('Episode')),
        ),
        GoRoute(
          path: '/mangawebview',
          builder: (context, state) {
            final asked = state.extra! as Map;
            return Scaffold(
              body: TextButton(
                onPressed: () => Navigator.pop(context, passes),
                child: Text('check of ${asked['url']}'),
              ),
            );
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(child: testRouterApp(router)));
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  /// Takes the message down while there is a screen to take it from.
  Future<void> finish(WidgetTester tester) async {
    siteChecks.forget();
    await tester.pumpAndSettle();
  }

  testWidgets('a site that wants a person says so until it is let in', (
    tester,
  ) async {
    final router = await open(tester, const SizedBox());
    siteChecks.met(_url);
    await settle(tester);
    expect(_asks, findsOneWidget);
    expect(find.textContaining('for it'), findsNothing);

    final again = <int>[];
    for (final id in [1, 2]) {
      siteChecks.waitFor(_url, () => again.add(id), who: id);
    }
    await settle(tester);
    expect(find.text('2 titles wait for it'), findsOneWidget);

    // Another message stands above it, and goes without it.
    botToast('Removed from library', second: 3);
    await settle(tester);
    expect(
      tester.getBottomLeft(find.text('Removed from library')).dy,
      lessThan(tester.getTopLeft(_asks).dy),
    );
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.text('Removed from library'), findsNothing);
    expect(_asks, findsOneWidget);

    // Never over an episode.
    unawaited(router.push('/animePlayerView'));
    await tester.pumpAndSettle();
    expect(_asks, findsNothing);
    router.pop();
    await tester.pumpAndSettle();

    passes = true;
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(_asks, findsNothing);
    await tester.tap(find.text('check of $_url'));
    await tester.pumpAndSettle();
    expect(again, [1, 2]);
    expect(_asks, findsNothing);
    expect(siteChecks.waitsForPerson(_url), isFalse);
  }, variant: onIPhone);

  testWidgets('turned down, no picture brings the message back', (
    tester,
  ) async {
    await open(tester, const SizedBox());
    siteChecks.met(_url);
    await settle(tester);
    await tester.tap(find.byIcon(Symbols.close_rounded));
    await settle(tester);
    expect(_asks, findsNothing);

    siteChecks.metByPicture('https://iyf.tv/cover.jpg', () {});
    await settle(tester);
    expect(_asks, findsNothing);
    siteChecks.met(_url);
    await settle(tester);
    expect(_asks, findsOneWidget);
    await finish(tester);
  }, variant: onIPhone);

  testWidgets('a page says it itself, and loads once the site lets it in', (
    tester,
  ) async {
    var loads = 0;
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await open(
      tester,
      ValueListenableBuilder(
        valueListenable: shown,
        builder: (_, on, page) => TickerMode(enabled: on, child: page!),
        child: ErrorState(
          detail: SourceFailure(
            'HTTP 403',
            SourceProblem.browserCheck,
            check: _url,
          ),
          onRetry: () => loads++,
          secondaryLabel: 'Web view',
          onSecondary: () {},
        ),
      ),
    );
    siteChecks.met(_url);
    await settle(tester);
    // The page's own words, and no message beside them.
    expect(_asks, findsOneWidget);
    expect(find.text('Open'), findsNothing);
    expect(find.text('Web view'), findsNothing);

    // Out of sight it says nothing: what else waits has the message.
    var updates = 0;
    siteChecks.waitFor(_url, () => updates++, who: 1);
    await settle(tester);
    expect(find.text('Open'), findsNothing);
    shown.value = false;
    await settle(tester);
    expect(find.text('Open'), findsOneWidget);
    shown.value = true;
    await settle(tester);
    expect(find.text('Open'), findsNothing);

    // Closed by hand, the page tries, and the title goes on waiting.
    passes = false;
    await tester.tap(find.text('Open the check'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('check of $_url'));
    await tester.pumpAndSettle();
    expect((loads, updates), (1, 0));

    passes = true;
    await tester.tap(find.text('Open the check'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('check of $_url'));
    await tester.pumpAndSettle();
    expect((loads, updates), (2, 1));
  }, variant: onIPhone);

  testWidgets('a page left before its check leaves no message', (tester) async {
    final failed = ValueNotifier(true);
    addTearDown(failed.dispose);
    await open(
      tester,
      ValueListenableBuilder(
        valueListenable: failed,
        builder: (_, on, _) => on
            ? ErrorState(
                detail: SourceFailure(
                  'HTTP 403',
                  SourceProblem.browserCheck,
                  check: _url,
                ),
                onRetry: () {},
              )
            : const SizedBox(),
      ),
    );
    siteChecks.met(_url);
    await settle(tester);
    failed.value = false;
    await settle(tester);
    expect(_asks, findsNothing);
    expect(siteChecks.waitsForPerson(_url), isFalse);
  }, variant: onIPhone);

  testWidgets('a site lets in the hosts below and above it', (tester) async {
    await open(tester, const SizedBox());
    final again = <String>[];
    for (final host in ['iyf.tv', 'api.iyf.tv', 'other.tv']) {
      siteChecks.waitFor('https://$host/x', () => again.add(host));
    }
    siteChecks.pass('https://www.iyf.tv/');
    expect(again, ['iyf.tv', 'api.iyf.tv']);
    await settle(tester);
    expect(find.text("other.tv wants to know you're human"), findsOneWidget);
    await finish(tester);
  }, variant: onIPhone);

  testWidgets('the message fits a small screen with large text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, const SizedBox(), size: const Size(320, 568));
    siteChecks.waitFor(_url, () {}, who: 1);
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_asks).width, greaterThan(100));
    expect(
      tester.getSize(find.widgetWithText(TextButton, 'Open')).height,
      greaterThanOrEqualTo(44),
    );
    expect(
      tester.getRect(find.byIcon(Symbols.close_rounded)).right,
      lessThan(320),
    );
    await finish(tester);
  }, variant: onIPhone);
}
