import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/migration/mass_migration_runner_screen.dart';
import 'package:mangayomi/modules/migration/models/mass_migration_models.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/services/search.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUpAll(() async {
    db = await openTestDb();
  });

  Manga title(String name) => Manga(
    source: 'Old',
    author: '',
    artist: '',
    genre: [],
    imageUrl: '',
    lang: 'en',
    link: '/$name',
    name: name,
    status: Status.unknown,
    description: '',
    sourceId: 1,
    favorite: true,
  );

  testWidgets('two titles are matched at once, the screen stays on, and '
      'leaving goes back where the migration began', (tester) async {
    final titles = [title('One'), title('Two'), title('Three')];
    db.writeTxnSync(() => db.mangas.putAllSync(titles));
    final held = <bool>[];
    final apply = KeepAwake.apply;
    KeepAwake.apply = (on) async => held.add(on);
    addTearDown(() => KeepAwake.apply = apply);
    final asked = <Completer<MPages?>>[];
    final navigator = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          searchProvider.overrideWith((ref, args) {
            final answer = Completer<MPages?>();
            asked.add(answer);
            return answer.future;
          }),
        ],
        child: MaterialApp(
          navigatorKey: navigator,
          theme: testTheme(brightness: Brightness.dark),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: Text('Where it began')),
        ),
      ),
    );
    // A page of the flow under the runner, as after picking a source.
    for (final page in [
      const Scaffold(body: Text('Pick a source')),
      MassMigrationRunnerScreen(
        sourceGroup: MassMigrationSourceGroup(
          sourceName: 'Old',
          itemType: ItemType.manga,
          items: titles,
        ),
        destinationSource: Source(id: 2, name: 'New', lang: 'en'),
      ),
    ]) {
      unawaited(
        navigator.currentState!.push(
          createRoute(page: page, name: massMigrationRoute),
        ),
      );
    }
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(asked, hasLength(2));
    expect(held, [true]);

    // Each answer starts the next title at once: none waits for a clock.
    for (var i = 0; i < asked.length; i++) {
      i == 0
          ? asked[i].completeError(Exception('SocketException'))
          : asked[i].complete(null);
      await tester.pump();
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(held.last, isFalse);

    // Back asks before the matches are thrown away.
    unawaited(navigator.currentState!.maybePop());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    // What failed says why in words, and is asked for again.
    expect(find.textContaining('SocketException'), findsNothing);
    final before = asked.length;
    await tester.tap(find.text('Retry failed'));
    await tester.pump();
    expect(asked, hasLength(before + 1));
    for (var i = before; i < asked.length; i++) {
      asked[i].complete(null);
      await tester.pump();
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('Retry failed'), findsNothing);

    await tester.tap(find.text('Finish review'));
    await tester.pumpAndSettle();
    // From the summary, Back leaves the whole flow.
    unawaited(navigator.currentState!.maybePop());
    await tester.pumpAndSettle();
    expect(find.text('Where it began'), findsOneWidget);
    expect(navigator.currentState!.canPop(), isFalse);
  });
}
