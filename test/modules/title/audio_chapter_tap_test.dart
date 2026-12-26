import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/modules/title/widgets/chapter_list_tile_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;
  setUp(() async => db = await openTestDb());

  testWidgets('a chapter inside a file is handed over to be played, not only '
      'looked at', (tester) async {
    final manga = Manga(
      source: 'archive',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: '',
      link: 'book',
      name: 'Book',
      status: Status.unknown,
      description: '',
      sourceId: null,
      itemType: ItemType.anime,
      isLocalArchive: true,
    );
    final file = Chapter(mangaId: null, name: 'book', archivePath: 'book.m4b');
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      file
        ..mangaId = manga.id
        ..manga.value = manga;
      db.chapters.putSync(file);
      file.manga.saveSync();
    });
    (int, Duration)? handed;
    String? looked;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Material(
            child: ChapterListTileWidget(
              chapter: file,
              manga: manga,
              allChapters: [file],
              sourceExist: false,
              part: (
                index: 1,
                title: 'Second',
                start: const Duration(minutes: 9),
                end: const Duration(minutes: 20),
                heard: false,
                at: null,
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/animePlayerView',
          builder: (_, _) {
            handed = tappedPlace;
            looked = pendingPlace?.place;
            return const SizedBox();
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(child: testRouterApp(router)));
    await tester.tap(find.text('Second'));
    await pumpUntil(tester, () => handed != null || looked != null);
    expect(handed, (file.id, const Duration(minutes: 9)));
    expect(looked, isNull);
    router.pop();
    await tester.pumpAndSettle();
    expect(tappedPlace, isNull);
    await unmountAndClose(tester, db);
  });
}
