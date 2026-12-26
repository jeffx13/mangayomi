import 'dart:async';
import 'dart:math' show max;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/services/update_errors_provider.dart';

import '../support/test_db.dart';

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
  lastUpdate: 1,
);

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
    addTearDown(() => dbWriteQueue.run(() {}));
    db.writeTxnSync(() {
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
  test('asks every source at once, each for its next title when one is '
      'done', () async {
    overlapAfter = const Duration(hours: 1);
    addTearDown(() => overlapAfter = const Duration(milliseconds: 500));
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
    expect(progress, [(0, 0, 6), (1, 1, 6)]);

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

    // Stop ends the run at once: no other title is asked for, and the one
    // under way comes in unseen.
    updater.stop();
    final result = await run;
    updater.end();
    await answer('/3');
    expect(answers, isEmpty);
    expect(result.attempted, [4, 2, 6, 1]);
    expect(
      [for (final f in result.failures) f.mangaId],
      [4],
      reason: result.failures.map((f) => f.error).join('\n'),
    );
    expect((result.stopped, next.last, progress.last), (true, 3, (4, 1, 6)));
  });

  /// A container whose sources answer with [detail], and the links they were
  /// asked for.
  (ProviderContainer, List<String>) sources(
    MManga Function(String url) detail,
  ) {
    final asked = <String>[];
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        getDetailProvider.overrideWith((ref, args) async {
          asked.add(args.url);
          return detail(args.url);
        }),
      ],
    );
    addTearDown(container.dispose);
    return (container, asked);
  }

  test('asks a slow source for up to three titles at once', () async {
    overlapAfter = Duration.zero;
    addTearDown(() => overlapAfter = const Duration(milliseconds: 500));
    var going = 0, most = 0;
    final answers = <Completer<void>>[];
    final done = <int>[];
    final run = runGrouped([1, 2, 3, 4, 5], (_) => 'A', (title) async {
      most = max(most, ++going);
      answers.add(Completer());
      await answers.last.future;
      going--;
      done.add(title);
    });
    await pumpEventQueue();
    expect(going, 3);
    answers[1].complete();
    await pumpEventQueue();
    expect(done, [2]);
    expect(going, 3);
    for (var i = 0; i < 5; i++) {
      if (!answers[i].isCompleted) answers[i].complete();
      await pumpEventQueue();
    }
    await run;
    expect(done, [2, 1, 3, 4, 5]);
    expect(most, 3);
  });

  test('leaves a chapter the source lists as before unwritten', () async {
    db.writeTxnSync(() {
      final manga = _manga(1, 'A');
      db.mangas.putSync(manga);
      db.chapters.putAllSync([
        for (final n in [1, 2])
          Chapter(mangaId: 1, name: 'Chapter $n', url: '/1/$n', scanlator: '')
            ..manga.value = manga,
      ]);
    });
    String day(int n) => '${n * Duration.millisecondsPerDay}';
    var date = day(2);
    final (container, asked) = sources(
      (url) => MManga(
        link: url,
        chapters: [
          MChapter(name: 'Chapter 2', url: '/1/2', dateUpload: date),
          MChapter(name: 'Chapter 1', url: '/1/1', dateUpload: day(1)),
        ],
      ),
    );
    Future<void> update() async {
      final result = await container
          .read(libraryUpdateProvider.notifier)
          .runUpdate(mangaList: [db.mangas.getSync(1)!], itemtype: '');
      expect([for (final f in result.failures) f.error], isEmpty);
      await pumpEventQueue();
    }

    // The first run gives each its date and its place.
    await update();
    var written = 0;
    final watch = db.chapters.watchObjectLazy(1).listen((_) => written++);
    addTearDown(watch.cancel);
    date = day(3);
    await update();
    expect(asked, hasLength(2));
    expect(db.chapters.getSync(2)!.dateUpload, day(3));
    expect(written, 0);
  });

  test('tells what was new, and how many titles the rules left out', () async {
    final titles = [
      _manga(1, 'A'),
      // New to the library: its whole list is no news.
      _manga(2, 'A'),
      _manga(3, 'A')
        ..status = Status.completed
        ..lastUpdate = DateTime.now().millisecondsSinceEpoch,
      // Sent by another device with the one chapter read there: no news
      // either, and nothing to download.
      _manga(4, 'A')..lastUpdate = null,
    ];
    db.writeTxnSync(() {
      db.mangas.putAllSync(titles);
      for (final title in [titles.first, titles[2], titles.last]) {
        db.chapters.putSync(
          Chapter(mangaId: title.id, name: 'Chapter 1', url: '${title.link}/1')
            ..manga.value = title,
        );
      }
      db.settings.putSync(Settings()..downloadNewChapters = true);
    });
    final (container, asked) = sources(
      (url) => MManga(
        name: 'Title',
        link: url,
        chapters: [
          for (final n in [3, 2, 1])
            MChapter(name: 'Chapter $n', url: '$url/$n'),
        ],
      ),
    );
    final progress = <(int, int, int)>[];
    final result = await container
        .read(libraryUpdateProvider.notifier)
        .runUpdate(
          mangaList: titles,
          itemtype: 'Manga',
          onProgress: (done, failed, total) =>
              progress.add((done, failed, total)),
        );
    expect(asked, ['/1', '/2', '/4']);
    expect(progress.first, (0, 0, 3));
    expect((result.newChapters, result.newTitles, result.skipped), (2, 1, 1));
    expect(result.queued, 2);
  });

  test("another group's copy of a chapter read is no news", () async {
    final title = _manga(1, 'A');
    db.writeTxnSync(() {
      db.mangas.putSync(title);
      db.chapters.putSync(
        Chapter(
          mangaId: 1,
          name: 'Chapter 1',
          url: '/1/a',
          scanlator: 'A',
          isRead: true,
        )..manga.value = title,
      );
    });
    final (container, _) = sources(
      (url) => MManga(
        name: 'Title',
        link: url,
        chapters: [
          for (final group in ['b', 'a'])
            MChapter(
              name: 'Chapter 1',
              url: '/1/$group',
              scanlator: group.toUpperCase(),
            ),
        ],
      ),
    );

    final result = await container
        .read(libraryUpdateProvider.notifier)
        .runUpdate(mangaList: [title], itemtype: 'Manga');

    expect(db.chapters.countSync(), 2);
    expect((result.newChapters, result.newTitles), (0, 0));
  });

  for (final (slow, asks) in [(true, 3), (false, 5)]) {
    test('asks a source that ${slow ? 'never answers' : 'says no'} for $asks '
        'of 5 titles', () async {
      final titles = [for (var id = 1; id <= 5; id++) _manga(id, 'A')];
      db.writeTxnSync(() => db.mangas.putAllSync([...titles, _manga(6, 'B')]));
      stalledAfter = slow ? Duration.zero : const Duration(hours: 1);
      addTearDown(() => stalledAfter = const Duration(seconds: 10));
      final (container, asked) = sources(
        (url) => url == '/6' ? MManga(link: url) : throw 'no answer to $url',
      );
      final result = await container
          .read(libraryUpdateProvider.notifier)
          .runUpdate(mangaList: db.mangas.where().findAllSync(), itemtype: '');
      expect(asked, hasLength(asks + 1));
      expect(asked, contains('/6'));
      expect([for (final f in result.failures) f.mangaId], [1, 2, 3, 4, 5]);
      expect(result.failures.last.error, 'no answer to /$asks');
      expect(result.attempted, unorderedEquals([1, 2, 3, 4, 5, 6]));
    });
  }

  test('gives no source up for the time the app was away', () async {
    overlapAfter = Duration.zero;
    stalledAfter = const Duration(milliseconds: 300);
    addTearDown(() {
      overlapAfter = const Duration(milliseconds: 500);
      stalledAfter = const Duration(seconds: 10);
    });
    final titles = [for (var id = 1; id <= 5; id++) _manga(id, 'A')];
    db.writeTxnSync(() => db.mangas.putAllSync(titles));
    final cutOff = Completer<MManga>();
    final asked = <String>[];
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        getDetailProvider.overrideWith((ref, args) {
          asked.add(args.url);
          return asked.length <= 3 ? cutOff.future : throw 'not connected yet';
        }),
      ],
    );
    addTearDown(container.dispose);
    final updater = container.read(libraryUpdateProvider.notifier)..begin();
    final run = updater.runUpdate(mangaList: titles, itemtype: '');
    await pumpEventQueue(times: 200);
    expect(asked, ['/1', '/2', '/3']);

    updater.hold();
    cutOff.completeError('connection closed');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    updater.release();
    await run;
    updater.end();
    expect(asked.skip(3), unorderedEquals(['/1', '/2', '/3', '/4', '/5']));
  });

  test(
    'a scheduled run cut short long ago starts with what it did then',
    () async {
      final now = DateTime.now();
      int ago(Duration time) => now.subtract(time).millisecondsSinceEpoch;
      final titles = [
        for (final (i, updated) in [
          ago(const Duration(days: 4)),
          ago(const Duration(hours: 1)),
          null,
        ].indexed)
          _manga(i + 1, 'A')
            ..favorite = true
            ..lastUpdate = updated,
      ];
      db.writeTxnSync(() {
        db.mangas.putAllSync(titles);
        db.settings.putSync(
          Settings()
            ..autoLibraryUpdateInterval = 24
            ..autoLibraryUpdateWifiOnly = false
            ..autoLibraryUpdateCursor = 2,
        );
      });
      final (container, asked) = sources((url) => MManga(link: url));
      await container.read(libraryUpdateProvider.notifier).autoUpdateIfDue();
      expect(asked, ['/1', '/3']);
      final settings = db.settings.getSync(227)!;
      expect(settings.autoLibraryUpdateCursor, isNull);
      expect(settings.libraryCheckedAt, everyElement(isPositive));
    },
  );

  test('a scheduled run that loses Wi-Fi stops and goes on later', () async {
    var link = 'wifi';
    const connectivity = MethodChannel(
      'dev.fluttercommunity.plus/connectivity',
    );
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(connectivity, (_) async => [link]);
    addTearDown(() => messenger.setMockMethodCallHandler(connectivity, null));
    final titles = [
      for (var id = 1; id <= 3; id++) _manga(id, 'A')..favorite = true,
    ];
    db.writeTxnSync(() {
      db.mangas.putAllSync(titles);
      db.settings.putSync(Settings()..autoLibraryUpdateInterval = 24);
    });
    final (container, asked) = sources((url) {
      if (url == '/2') {
        link = 'mobile';
        throw 'connection lost';
      }
      return MManga(link: url);
    });
    await container.read(libraryUpdateProvider.notifier).autoUpdateIfDue();
    expect(asked, ['/1', '/2']);
    final settings = db.settings.getSync(227)!;
    expect(settings.lastAutoLibraryUpdate, isNull);
    expect(settings.libraryCheckedAt, isNull);
    expect(settings.autoLibraryUpdateCursor, 1);
    expect(container.read(updateErrorsProvider), isEmpty);
  });

  test('a title that left the library takes its failure along', () async {
    UpdateError failure(int id) => UpdateError(mangaId: id, error: 'down');
    db.writeTxnSync(() {
      db.mangas.putAllSync([
        _manga(1, 'A')..favorite = true,
        _manga(2, 'A')..favorite = false,
      ]);
      db.settings.putSync(
        Settings()..updateErrorsList = [failure(1), failure(2), failure(3)],
      );
    });
    final (container, _) = sources((url) => MManga(link: url));
    container.read(updateErrorsProvider.notifier).prune();
    expect(
      [for (final e in container.read(updateErrorsProvider)) e.mangaId],
      [1],
    );
  });

  test('a run replaces the failures of the entries it tried', () {
    UpdateError failure(int id, [String text = 'x']) =>
        UpdateError(mangaId: id, name: 'm$id', error: text);
    final merged = mergeUpdateErrors(
      [failure(1, 'old'), failure(2), failure(3)],
      [1, 2],
      [failure(1, 'new')],
    );
    expect(merged.map((e) => (e.mangaId, e.error)), [(3, 'x'), (1, 'new')]);
  });
}
