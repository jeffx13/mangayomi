import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/reader_common/widgets/noted_reader.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/services/reader/reading_note.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';

void main() {
  late List<Chapter> chapters;

  setUp(() async {
    await openTestDb();
    useTestFolders();
    final manga = Manga(
      source: 'src',
      author: null,
      artist: null,
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: null,
      name: 'Series',
      status: Status.unknown,
      description: null,
      sourceId: 1,
    );
    isar.writeTxnSync(() {
      isar.mangas.putSync(manga);
      chapters = [
        for (final i in [1, 2])
          Chapter(mangaId: manga.id, name: 'Chapter $i')..manga.value = manga,
      ];
      for (final chapter in chapters) {
        isar.chapters.putSync(chapter);
        chapter.manga.saveSync();
      }
    });
  });

  test('a start soon after opens the chapter read last, once', () async {
    final file = await ReadingNote.file();
    final noted = DateTime(2026, 5, 1, 12);
    ReadingNote.write(file, chapters.first, at: noted);
    // Read on into the second chapter before the app was left.
    isar.writeTxnSync(
      () => isar.historys.putSync(
        History(
          itemType: ItemType.manga,
          chapterId: chapters.last.id,
          mangaId: chapters.last.mangaId,
          date: '0',
        ),
      ),
    );

    final soon = noted.add(const Duration(hours: 3));
    expect((await ReadingNote.take(soon))?.id, chapters.last.id);
    expect(await ReadingNote.take(soon), isNull);

    ReadingNote.write(file, chapters.first, at: noted);
    expect(await ReadingNote.take(noted.add(const Duration(hours: 5))), isNull);
    expect(file.existsSync(), isFalse);
  });

  testWidgets('the reader notes it as the app is left, and takes it back on '
      'return', (tester) async {
    debugPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugPlatformOverride = null);
    final file = (await tester.runAsync(ReadingNote.file))!;
    await tester.pumpWidget(
      ProviderScope(
        child: NotedReader(
          chapterId: chapters.first.id!,
          child: const SizedBox(),
        ),
      ),
    );
    // The folder is looked up off the fake clock.
    await tester.runAsync(ReadingNote.file);
    void be(AppLifecycleState state) =>
        tester.binding.handleAppLifecycleStateChanged(state);

    await pumpUntil(tester, () {
      be(AppLifecycleState.inactive);
      final noted = file.existsSync();
      if (!noted) be(AppLifecycleState.resumed);
      return noted;
    });
    be(AppLifecycleState.resumed);
    expect(file.existsSync(), isFalse);
    await unmountAndClose(tester, isar);
  });
}
