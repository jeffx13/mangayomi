import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/library_updater.dart';

Manga _manga(int id, String source) => Manga(
  id: id,
  name: 'Title $id',
  sourceId: source.codeUnitAt(0),
  source: source,
  lang: 'en',
  link: '/$id',
  author: '',
  artist: '',
  genre: [],
  imageUrl: '',
  status: Status.ongoing,
  description: '',
);

void main() {
  late Directory directory;
  late Isar db;

  setUpAll(() => Isar.initializeIsarCore(download: true));
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('library-update-');
    db = await Isar.open(
      [
        MangaSchema,
        ChapterSchema,
        CategorySchema,
        SettingsSchema,
        SourceSchema,
        UpdateSchema,
        HistorySchema,
        DownloadSchema,
        SyncPreferenceSchema,
      ],
      directory: directory.path,
      name: 'library_update',
    );
    app.isar = db;
    db.writeTxnSync(() {
      db.settings.putSync(Settings());
      for (final name in ['A', 'B', 'C']) {
        db.sources.putSync(
          Source(
            id: name.codeUnitAt(0),
            name: name,
            lang: 'en',
            isAdded: name != 'C',
          ),
        );
      }
    });
  });
  tearDown(() async {
    await dbWriteQueue.run(() {});
    await db.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  test('asks every source at once, each for one title at a time', () async {
    final titles = [
      for (final (i, source) in ['A', 'B', 'A', 'C', 'A', 'B'].indexed)
        _manga(i + 1, source),
    ];
    db.writeTxnSync(() => db.mangas.putAllSync(titles));
    final answers = <String, Completer<MManga>>{};
    final container = ProviderContainer(
      overrides: [
        getDetailProvider.overrideWith(
          (ref, args) => (answers[args.url] = Completer<MManga>()).future,
        ),
      ],
    );
    addTearDown(container.dispose);
    Future<void> answer(String link) async {
      answers.remove(link)!.complete(MManga(name: 'Title', link: link));
      await pumpEventQueue(times: 200);
      await dbWriteQueue.run(() {});
      await pumpEventQueue(times: 200);
    }

    final next = <int?>[];
    final progress = <(int, int, int)>[];
    final updater = container.read(libraryUpdateProvider.notifier)..begin();
    final run = updater.runUpdate(
      mangaList: titles,
      itemtype: 'Manga',
      onEntryDone: (manga) => next.add(manga?.id),
      onProgress: (done, failed, total) => progress.add((done, failed, total)),
    );
    await pumpEventQueue(times: 200);
    // The fourth title's source is not installed, which fails it at once.
    expect(answers.keys, unorderedEquals(['/1', '/2']));
    expect(next, [1]);
    expect(progress, [(1, 1, 6)]);

    // A slow source holds up only its own titles.
    await answer('/2');
    expect(answers.keys, unorderedEquals(['/1', '/6']));
    await answer('/6');
    expect(answers.keys, ['/1']);
    // A run cut short here would have to go on from the first title.
    expect(next.last, 1);
    await answer('/1');
    expect(answers.keys, ['/3']);
    expect(next.last, 3);

    // Cancel waits for the title under way and starts no other.
    updater.requestCancel();
    await answer('/3');
    final result = await run;
    updater.end();
    expect(answers, isEmpty);
    expect(result.attempted, [4, 2, 6, 1, 3]);
    expect(
      [for (final f in result.failures) f.mangaId],
      [4],
      reason: result.failures.map((f) => f.error).join('\n'),
    );
    expect((result.cancelled, next.last, progress.last), (true, 5, (5, 1, 6)));
  });
}
