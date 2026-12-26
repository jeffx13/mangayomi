import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/downloads/providers/download_provider.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/modules/downloads/providers/queue_next_downloads.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

void main() {
  late Isar database;

  setUp(() async {
    database = await openTestDb();
  });

  test('enqueue waits for persistence and preserves queue entries', () async {
    final first = Chapter(id: 316, mangaId: 1, name: 'Episode 316');
    final second = Chapter(id: 1211, mangaId: 2, name: 'Episode 1211');
    database.writeTxnSync(() => database.chapters.putAllSync([first, second]));
    await downloadRepository.enqueue(first);
    final active = downloadRepository.getById(316)!..succeeded = 42;
    await downloadRepository.save(active);

    final release = Completer<void>();
    final blocked = dbWriteQueue.run(() => release.future);
    var saved = false;
    final pending = downloadRepository
        .enqueue(second)
        .then((_) => saved = true);
    await Future<void>.delayed(Duration.zero);
    expect(saved, isFalse);
    release.complete();
    await blocked;
    await pending;

    await Future.wait([
      downloadRepository.enqueue(first),
      downloadRepository.enqueue(second),
    ]);
    expect(downloadRepository.getAll(), hasLength(2));
    expect(downloadRepository.getById(316)?.succeeded, 42);
  });

  test('starting the queue never deletes existing entries', () async {
    final chapters = [
      Chapter(id: 316, mangaId: 1, name: 'Episode 316'),
      Chapter(id: 1, mangaId: 2, name: 'Episode 1'),
    ];
    database.writeTxnSync(() => database.chapters.putAllSync(chapters));
    for (final chapter in chapters) {
      await downloadRepository.enqueue(chapter);
    }
    final started = <int>[];
    final container = ProviderContainer(
      overrides: [
        downloadChapterProvider.overrideWith((ref, argument) async {
          started.add(argument.chapter.id!);
          DownloadGate.instance.giveUp(argument.chapter.id!);
        }),
      ],
    );
    addTearDown(container.dispose);

    await container.read(processDownloadsProvider.future);
    await dbWriteQueue.run(() {});
    expect(started.toSet(), {1, 316});
    expect(downloadRepository.getAll(), hasLength(2));
    expect(await downloadRepository.getPendingStarted(), hasLength(2));
  });

  test('a long queue makes only the downloads that get a turn', () async {
    final chapters = [
      for (var i = 1; i <= 100; i++)
        Chapter(id: i, mangaId: i, name: 'Episode $i'),
    ];
    database.writeTxnSync(() => database.chapters.putAllSync(chapters));
    await downloadRepository.enqueueAll(chapters);
    final made = <int>[];
    final turns = <int, Completer<void>>{};
    final container = ProviderContainer(
      overrides: [
        downloadChapterProvider.overrideWith((ref, argument) async {
          final id = argument.chapter.id!;
          made.add(id);
          final turn = turns[id] = Completer<void>();
          await DownloadGate.instance.acquire(
            id: id,
            sourceKey: 'source $id',
            maxConcurrent: 2,
            delaySeconds: 0,
          );
          await turn.future;
          DownloadGate.instance.release('source $id');
          unscheduleDownload(id);
        }),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(DownloadGate.instance.dropOffered);
    database.writeTxnSync(
      () => database.settings.putSync(Settings()..concurrentDownloads = 2),
    );

    await container.read(processDownloadsProvider.future);
    await pumpEventQueue();
    expect(made, [1, 2]);
    expect(scheduledDownloads.value, hasLength(100));

    turns[1]!.complete();
    await pumpEventQueue();
    expect(made, [1, 2, 3]);

    DownloadGate.instance.dropOffered();
    turns[2]!.complete();
    turns[3]!.complete();
    await pumpEventQueue();
    expect(made, hasLength(3));
    expect(scheduledDownloads.value, isEmpty);
  });

  test(
    'enqueue retries failures without resetting completed entries',
    () async {
      final chapter = Chapter(id: 1, mangaId: 1, name: 'Episode 1');
      database.writeTxnSync(() => database.chapters.putSync(chapter));
      await downloadRepository.enqueue(chapter);
      await downloadRepository.save(
        downloadRepository.getById(1)!
          ..failed = 1
          ..isStartDownload = false,
      );
      await downloadRepository.enqueue(chapter);
      expect(downloadRepository.getById(1)?.failed, 0);
      expect(downloadRepository.getById(1)?.isStartDownload, true);

      await downloadRepository.save(
        downloadRepository.getById(1)!
          ..succeeded = 100
          ..isDownload = true,
      );
      await downloadRepository.enqueue(chapter);
      expect(downloadRepository.getById(1)?.isDownload, true);
      expect(downloadRepository.getById(1)?.succeeded, 100);
    },
  );

  test(
    'the next of several titles queue, and unloaded titles are named',
    () async {
      final read = testManga(id: 1, name: 'Begun partway', sourceId: 1)
        ..lastUpdate = 1;
      final empty = testManga(id: 2, name: 'Never loaded', sourceId: 1)
        ..lastUpdate = 1;
      final chapters = [
        for (var i = 1; i <= 5; i++)
          Chapter(id: i, mangaId: 1, name: 'Chapter $i')..manga.value = read,
      ];
      database.writeTxnSync(() {
        database.mangas.putAllSync([read, empty]);
        database.chapters.putAllSync(chapters);
        database.historys.putSync(
          History(mangaId: 1, chapterId: 3, itemType: ItemType.manga, date: '1')
            ..chapter.value = chapters[2],
        );
      });
      final container = ProviderContainer(
        overrides: [
          downloadChapterProvider.overrideWith((ref, argument) async {}),
        ],
      );
      addTearDown(container.dispose);

      final result = await queueNextDownloads(container, [
        database.mangas.getSync(1)!,
        database.mangas.getSync(2)!,
      ], count: 2);

      expect(result.queued.map((c) => c.id), [3, 4]);
      expect(result.unloaded.map((m) => m.name), ['Never loaded']);
      expect(downloadRepository.getAll().map((d) => d.id), [3, 4]);

      database.writeTxnSync(
        () => database.chapters.putSync(chapters[0]..isRead = true),
      );
      final title = [database.mangas.getSync(1)!];
      final unread = await queueNextDownloads(
        container,
        title,
        count: null,
        unreadOnly: true,
      );
      expect(unread.queued.map((c) => c.id), unorderedEquals([2, 5]));
      final all = await queueNextDownloads(container, title, count: null);
      expect(all.queued.map((c) => c.id), [1]);
      await dbWriteQueue.run(() {});
    },
  );

  testWidgets('where all is read the next and the unread say so', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const SizedBox()));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    for (final (id, kind, said) in [
      (1, ItemType.manga, 'Nothing unread to download'),
      (2, ItemType.anime, 'Nothing unwatched to download'),
    ]) {
      final title = testManga(id: id, name: 'Read', sourceId: 1)
        ..itemType = kind;
      database.writeTxnSync(() {
        database.mangas.putSync(title);
        database.chapters.putSync(
          Chapter(id: id, mangaId: id, name: 'One', isRead: true)
            ..manga.value = title,
        );
      });
      for (final (count, unreadOnly) in [(null, true), (5, false)]) {
        final result = await queueNextDownloads(
          container,
          [title],
          count: count,
          unreadOnly: unreadOnly,
        );
        await tester.pumpAndSettle();
        expect(result.queued, isEmpty);
        expect(find.text(said), findsOneWidget);
        BotToast.cleanAll();
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('what is queued is said in the words of its kind', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(const SizedBox()));
    final container = ProviderContainer(
      overrides: [
        downloadChapterProvider.overrideWith((ref, argument) async {}),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(() => downloadsPaused.value = false);
    for (final (id, kind, paused, said) in [
      (1, ItemType.manga, false, '1 chapter queued'),
      (2, ItemType.anime, false, '1 episode queued'),
      (3, ItemType.anime, true, '1 episode queued. Downloads are paused.'),
    ]) {
      final title = testManga(id: id, name: 'Title $id', itemType: kind);
      database.writeTxnSync(() {
        database.mangas.putSync(title);
        database.chapters.putSync(
          Chapter(id: id, mangaId: id, name: 'One')..manga.value = title,
        );
      });
      downloadsPaused.value = paused;
      await tester.runAsync(() async {
        await queueDownloads(container, [database.chapters.getSync(id)!]);
        await dbWriteQueue.run(() {});
      });
      await tester.pumpAndSettle();
      expect(find.text(said), findsOneWidget);
      BotToast.cleanAll();
      await tester.pumpAndSettle();
    }
  });
}
