import 'dart:async';
import 'dart:convert';

import 'package:extended_image/extended_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/title/add_to_library.dart';
import 'package:mangayomi/modules/widgets/global_search_result_card.dart';
import 'package:mangayomi/modules/widgets/in_library_badge.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
  });

  Manga title(String name, String source, {bool favorite = false}) => Manga(
    source: source,
    author: '',
    artist: '',
    genre: [],
    imageUrl: '',
    lang: 'en',
    link: '/$name',
    name: name,
    status: Status.unknown,
    description: '',
    sourceId: source == 'New' ? 2 : 1,
    favorite: favorite,
  );

  testWidgets('another spelling is warned about, and migrating is not the '
      'main way on', (tester) async {
    db.writeTxnSync(
      () => db.mangas.putSync(title('ONE PIECE', 'Old', favorite: true)),
    );
    late BuildContext context;
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Consumer(
            builder: (c, r, _) {
              context = c;
              ref = r;
              return const Scaffold();
            },
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    addToLibraryFlow(context, ref, title('One Piece (Dub)', 'New'));
    await pumpUntil(
      tester,
      () => find.byType(ShioriDialog).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('"ONE PIECE"'), findsOneWidget);
    expect(
      tester
          .widget<ShioriButton>(
            find.widgetWithText(ShioriButton, 'Change source'),
          )
          .variant,
      ShioriButtonVariant.secondary,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await unmountAndClose(tester, db);
  });

  testWidgets('changing the source says so until the source has answered', (
    tester,
  ) async {
    final held = title('Series', 'Old', favorite: true);
    db.writeTxnSync(() {
      db.mangas.putSync(held);
      db.sources.putSync(
        Source(id: 2, name: 'New', lang: 'en', itemType: ItemType.manga),
      );
    });
    final answer = Completer<MManga>();
    late BuildContext context;
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          getDetailProvider.overrideWith((ref, args) => answer.future),
        ],
        child: testApp(
          Consumer(
            builder: (c, r, _) {
              context = c;
              ref = r;
              return const Scaffold();
            },
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    unawaited(addToLibraryFlow(context, ref, title('Series', 'New')));
    await pumpUntil(
      tester,
      () => find.byType(ShioriDialog).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShioriButton, 'Change source'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Changing to New'), findsOneWidget);

    answer.completeError(Exception('down'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Changing to New'), findsNothing);
    await tester.pump(const Duration(seconds: 10));
    await unmountAndClose(tester, db);
  });

  testWidgets('a mark the new source has no chapter for is asked about', (
    tester,
  ) async {
    final held = title('Series', 'Old', favorite: true);
    db.writeTxnSync(() {
      db.mangas.putSync(held);
      db.sources.putSync(
        Source(id: 2, name: 'New', lang: 'en', itemType: ItemType.manga),
      );
      db.chapters.putAllSync([
        for (final n in [1, 2])
          Chapter(
            mangaId: held.id,
            name: 'Chapter $n',
            url: '/old/$n',
            isBookmarked: n == 2,
          )..manga.value = held,
      ]);
    });
    late BuildContext context;
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          getDetailProvider.overrideWith(
            (ref, args) async => MManga(
              name: 'Series',
              link: '/Series',
              chapters: [MChapter(name: 'Chapter 1', url: '/new/1')],
            ),
          ),
        ],
        child: testApp(
          Consumer(
            builder: (c, r, _) {
              context = c;
              ref = r;
              return const Scaffold();
            },
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    unawaited(addToLibraryFlow(context, ref, title('Series', 'New')));
    await pumpUntil(
      tester,
      () => find.byType(ShioriDialog).evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShioriButton, 'Change source'));
    await pumpUntil(
      tester,
      () => find.textContaining('of 1 chapter not').evaluate().isNotEmpty,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(db.mangas.getSync(held.id!)!.source, 'Old');
    expect(db.chapters.where().findAllSync().map((c) => c.isBookmarked), [
      false,
      true,
    ]);
    await unmountAndClose(tester, db);
  });

  testWidgets('a search result of another spelling is marked and keeps its '
      'own cover', (tester) async {
    db.writeTxnSync(
      () => db.mangas.putSync(
        title('Gintama', 'Old', favorite: true)
          ..customCoverImage = base64Decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGNgYGD4'
            'DwABBAEAX+XzQwAAAABJRU5ErkJggg==',
          ),
      ),
    );
    final other = Source(
      id: 2,
      name: 'New',
      lang: 'en',
      itemType: ItemType.manga,
    );
    Future<void> show(String name) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [headersProvider.overrideWith((ref, _) => const {})],
          child: testApp(
            Scaffold(
              body: GlobalSearchResultCard(
                key: ValueKey(name),
                manga: MManga(name: name, imageUrl: '', link: '/a'),
                source: other,
                anySource: true,
                width: 110,
                height: 150,
                padding: EdgeInsets.zero,
                onActivate: () {},
              ),
            ),
            theme: testTheme(brightness: Brightness.dark),
          ),
        ),
      );
      await pumpUntil(
        tester,
        () => find.byType(InLibraryBadge).evaluate().isNotEmpty,
      );
    }

    await show('Gintama°');
    expect(find.byType(ExtendedImage), findsOneWidget);
    await show('Gintama');
    expect(find.byType(ExtendedImage), findsNothing);
    await unmountAndClose(tester, db);
  });
}
