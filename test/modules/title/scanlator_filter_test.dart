import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

import '../../support/test_db.dart';

void main() {
  setUpAll(openTestDb);

  test('hidden groups apply at once, the first time too', () async {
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
    app.isar.writeTxnSync(() {
      app.isar.mangas.putSync(manga);
      for (final group in ['A', 'B']) {
        app.isar.chapters.putSync(
          Chapter(mangaId: 1, name: 'Chapter 1', scanlator: group)
            ..manga.value = manga,
        );
      }
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final filter = scanlatorsFilterStateProvider(manga);
    container.listen(filter, (_, _) {});

    for (final hidden in [
      ['A'],
      ['B'],
      <String>[],
    ]) {
      container.read(filter.notifier).set(hidden);
      expect(container.read(filter).$2, hidden);
      await dbWriteQueue.run(() {});
    }
  });
}
