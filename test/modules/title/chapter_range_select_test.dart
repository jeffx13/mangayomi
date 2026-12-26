import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/chapter_list_tile_widget.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
  });

  testWidgets('a second hold selects everything up to the last one', (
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
    final chapters = [
      for (var i = 1; i <= 6; i++)
        Chapter(id: i, mangaId: 1, name: 'Chapter $i'),
    ];
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final selection = container.listen(chaptersListStateProvider, (_, _) {});
    container.listen(isLongPressedStateProvider, (_, _) {});
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: testApp(
          Scaffold(
            body: ListView(
              children: [
                for (final chapter in chapters)
                  ChapterListTileWidget(
                    chapter: chapter,
                    manga: manga,
                    allChapters: chapters,
                    sourceExist: false,
                  ),
              ],
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    List<int?> selected() => [for (final c in selection.read()) c.id]..sort();

    await tester.longPress(find.text('Chapter 2'));
    await tester.pump();
    await tester.longPress(find.text('Chapter 5'));
    await tester.pump();
    expect(selected(), [2, 3, 4, 5]);
    await tester.tap(find.text('Chapter 3'));
    await tester.pump();
    expect(selected(), [2, 4, 5]);
    await unmountAndClose(tester, db);
  });
}
