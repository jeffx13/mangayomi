import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/category_selection_dialog.dart';
import 'package:mangayomi/modules/title/add_to_library.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
  });

  testWidgets('a category made through Edit leaves the add waiting', (
    tester,
  ) async {
    final manga = Manga(
      id: 1,
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: '/series',
      name: 'Series',
      status: Status.ongoing,
      description: '',
      sourceId: null,
    );
    Category category(int id, String name) =>
        Category(id: id, name: name, forItemType: ItemType.manga);
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      db.categorys.putSync(category(1, 'Old'));
    });
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => showCategorySelectionDialog(
                context: context,
                ref: ref,
                itemType: ItemType.manga,
                singleManga: manga,
              ),
              child: const Text('Add'),
            ),
          ),
        ),
        GoRoute(
          path: '/categories',
          builder: (_, _) => const Scaffold(body: Text('Categories page')),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          router,
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    Future<void> see(String text) =>
        pumpUntil(tester, () => find.text(text).evaluate().isNotEmpty);

    await tester.tap(find.text('Add'));
    await see('Old');
    await tester.tap(find.text('Old'));
    await tester.tap(find.text('Edit'));
    await see('Categories page');
    // Made and deleted there.
    db.writeTxnSync(() {
      db.categorys.putSync(category(2, 'New'));
      db.categorys.deleteSync(1);
    });
    router.pop();
    await see('New');
    await tester.tap(find.text('New'));
    // Loaded while the dialog was open.
    db.writeTxnSync(
      () => db.mangas.putSync(db.mangas.getSync(1)!..description = 'Loaded'),
    );
    await tester.tap(find.text('OK'));
    await pumpUntil(tester, () => db.mangas.getSync(1)!.favorite ?? false);
    final added = db.mangas.getSync(1)!;
    expect(added.categories, [2]);
    expect(added.description, 'Loaded');
    await unmountAndClose(tester, db);
  });

  testWidgets('a title added by picking its categories is loaded', (
    tester,
  ) async {
    final manga = Manga(
      id: 1,
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: '/series',
      name: 'Series',
      status: Status.ongoing,
      description: '',
      sourceId: null,
    );
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      db.categorys.putSync(
        Category(id: 1, name: 'Old', forItemType: ItemType.manga),
      );
    });
    final loaded = <int?>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          updateMangaDetailProvider.overrideWith((ref, argument) async {
            loaded.add(argument.mangaId);
          }),
        ],
        child: testApp(
          Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => addToLibraryFlow(context, ref, manga),
                child: const Text('Add'),
              ),
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );

    await tester.tap(find.text('Add'));
    await pumpUntil(tester, () => find.text('Old').evaluate().isNotEmpty);
    await tester.tap(find.text('OK'));
    await pumpUntil(tester, () => loaded.isNotEmpty);
    expect(loaded, [1]);
    await unmountAndClose(tester, db);
  });
}
