import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/sourceless/missing_sources.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
    db.writeTxnSync(() {
      db.sources.putSync(
        Source(id: 2, name: 'Offered', lang: 'en', itemType: ItemType.manga),
      );
      db.mangas.putAllSync([
        for (final name in ['One', 'Two'])
          Manga(
            source: 'Offered',
            author: '',
            artist: '',
            genre: [],
            imageUrl: '',
            lang: 'en',
            link: '/$name',
            name: name,
            status: Status.unknown,
            description: '',
            sourceId: 2,
            favorite: true,
          ),
      ]);
    });
  });

  Widget screen(Widget body) => ProviderScope(
    child: testApp(
      Scaffold(body: body),
      theme: testTheme(brightness: Brightness.dark),
    ),
  );

  testWidgets('put off, a line says what is missing until it is closed', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      screen(
        Builder(
          builder: (c) {
            context = c;
            return const MissingSourcesLine();
          },
        ),
      ),
    );
    offerMissingSources(context);
    await tester.pumpAndSettle();
    expect(find.text('Install 1 source'), findsOneWidget);
    expect(find.text('Manga · English · 2 titles'), findsOneWidget);
    const line = "1 source is missing. 2 titles don't open yet.";
    expect(find.text(line), findsNothing);

    await tester.tap(find.text('Later'));
    await pumpUntil(tester, () => find.text(line).evaluate().isNotEmpty);

    await tester.tap(find.byTooltip('Close'));
    await pumpUntil(tester, () => find.text(line).evaluate().isEmpty);

    // What no repository offers waits for one that does.
    bool putOff() =>
        db.settings.where().findFirstSync()!.missingSourcesPutOff == true;
    final offer = db.sources.getSync(2)!;
    db.writeTxnSync(() {
      db.sources.deleteSync(2);
      db.settings.putSync(
        db.settings.where().findFirstSync()!..missingSourcesPutOff = true,
      );
    });
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(libraryListDelay);
    expect(find.text(line), findsNothing);
    expect(putOff(), isTrue);
    db.writeTxnSync(() => db.sources.putSync(offer));
    await pumpUntil(tester, () => find.text(line).evaluate().isNotEmpty);

    // Once installed, nothing is put off: a source removed later must not
    // bring the line back.
    db.writeTxnSync(
      () => db.sources.putSync(db.sources.getSync(2)!..isAdded = true),
    );
    await pumpUntil(tester, () => !putOff());
    await unmountAndClose(tester, db);
  });

  testWidgets('is worked out again only when a title or a source comes or '
      'goes', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var worked = 0;
    final listening = container.listen(
      missingSourcesProvider,
      (_, _) => worked++,
    );
    final title = db.mangas.where().findFirstSync()!;
    db.writeTxnSync(() => db.mangas.putSync(title..lastRead = 1));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(libraryListDelay);
    container.read(missingSourcesProvider);
    expect(worked, 0);
    db.writeTxnSync(() => db.mangas.putSync(title..favorite = false));
    await pumpUntil(tester, () {
      container.read(missingSourcesProvider);
      return worked > 0;
    });
    expect(worked, 1);
    expect(listening.read().single.titles, hasLength(1));
    db.writeTxnSync(
      () => db.sources.putSync(db.sources.getSync(2)!..isAdded = true),
    );
    await pumpUntil(tester, () => listening.read().isEmpty);
    await unmountAndClose(tester, db);
  });

  testWidgets('Change source searches for this title, a library one', (
    tester,
  ) async {
    final elsewhere = db.mangas.where().findFirstSync()!
      ..source = 'Nowhere'
      ..sourceId = 99
      ..favorite = false;
    await tester.pumpWidget(screen(ReadActionButton(manga: elsewhere)));
    await tester.pump();
    expect(find.text('Change source'), findsNothing);

    Object? searched;
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => Scaffold(
                  body: ReadActionButton(manga: elsewhere..favorite = true),
                ),
              ),
              GoRoute(
                path: '/migrate',
                builder: (_, state) {
                  searched = state.extra;
                  return const Scaffold();
                },
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Change source'));
    await tester.pumpAndSettle();
    expect(searched, same(elsewhere));
    await unmountAndClose(tester, db);
  });
}
