import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_view.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_bottom_bar.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

/// The old reader on a Windows screen, in the first of two chapters.
Future<Isar> open(WidgetTester tester) async {
  late Isar isar;
  FlutterSecureStorage.setMockInitialValues({});
  debugPlatformOverride = TargetPlatform.windows;
  final keepAwake = KeepAwake.apply;
  KeepAwake.apply = (_) async {};
  addTearDown(() {
    debugPlatformOverride = null;
    KeepAwake.apply = keepAwake;
  });
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('window_manager'),
    (call) async => call.method == 'isFullScreen' ? false : null,
  );
  useScreen(tester, const Size(1000, 600));
  await tester.runAsync(() async {
    final db = isar = await openTestDb();
    final manga = Manga(
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: '/title',
      name: 'Title',
      status: Status.ongoing,
      description: '',
      sourceId: 1,
      itemType: ItemType.novel,
    )..id = 1;
    await db.writeTxn(() async {
      await db.mangas.put(manga);
      // Newest first, as a source lists them.
      for (final id in [2, 1]) {
        final chapter = Chapter(mangaId: 1, name: 'Chapter $id', url: '/$id')
          ..id = id;
        await db.chapters.put(chapter);
        chapter.manga.value = manga;
        await chapter.manga.save();
      }
    });
  });
  final html = '<p>The lantern swung above the door all night.</p>' * 40;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        getHtmlContentProvider.overrideWith((_, _) async => (html, null)),
      ],
      child: testApp(const NovelReaderView(chapterId: 1)),
    ),
  );
  await tester.pumpAndSettle();

  return isar;
}

void main() {
  testWidgets('a resized window moves the end page, not the bars', (
    tester,
  ) async {
    await open(tester);

    Finder endPage(double height) => find.byWidgetPredicate(
      (w) => w is SizedBox && ((w.height ?? 0) - height).abs() < 0.1,
      skipOffstage: false,
    );
    Future<void> showEnd() async {
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
    }

    await showEnd();
    expect(endPage(420), findsOneWidget);
    final bar = tester.widget(find.byType(NovelBottomBar));

    tester.view.physicalSize = const Size(1000, 700);
    await tester.pumpAndSettle();
    await showEnd();
    expect(endPage(490), findsOneWidget);
    expect(tester.widget(find.byType(NovelBottomBar)), same(bar));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('a place scrolled to is saved once the text lies still, as a '
      'window closed leaves no time for it', (tester) async {
    final isar = await open(tester);
    String? saved() => isar.chapters.getSync(1)!.lastPageRead;
    final before = saved();
    tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(200);
    await tester.pump(const Duration(seconds: 5));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    expect(saved(), isNot(before));

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
