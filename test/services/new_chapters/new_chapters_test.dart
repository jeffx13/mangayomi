import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/new_chapters/new_chapters.dart';
import 'package:mangayomi/services/new_chapters/notification_channel.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../../support/pump_until.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';
import '../../support/titles.dart';

/// Due the sooner the lower its [id].
Manga _title(int id, {ItemType itemType = ItemType.manga}) =>
    testManga(
        id: id,
        name: 'Title $id',
        source: 'A',
        sourceId: 1,
        link: '/$id',
        itemType: itemType,
      )
      ..lastUpdate = id
      ..lastRead = 1;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late Isar db;
  late List<MethodCall> posted;
  late int withdrawn;
  late List<String> asked;

  /// The chapters each title's source lists, and what it waits for before it
  /// answers.
  late Map<String, int> listed;
  Completer<void>? answer;

  setUp(() async {
    folder = useTestFolders();
    db = await openTestDb();
    debugPlatformOverride = TargetPlatform.iOS;
    posted = [];
    withdrawn = 0;
    asked = [];
    listed = {};
    answer = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(NewChapterNotifications.channel, (
          call,
        ) async {
          if (call.method == 'post') posted.add(call);
          if (call.method == 'withdraw') withdrawn++;
          return null;
        });
    db.writeTxnSync(() {
      db.settings.putSync(Settings()..notifyNewChapters = true);
      db.sources.putSync(Source(id: 1, name: 'A', lang: 'en', isAdded: true));
    });
  });
  tearDown(() {
    debugPlatformOverride = null;
    roundMargin = const Duration(seconds: 6);
  });

  /// [titles], each with its first chapter loaded.
  void add(List<Manga> titles) => db.writeTxnSync(() {
    for (final manga in titles) {
      db.mangas.putSync(manga);
      final chapter = Chapter(
        mangaId: manga.id,
        name: 'Chapter 1',
        url: '${manga.link}/1',
        scanlator: '',
      )..manga.value = manga;
      db.chapters.putSync(chapter);
    }
  });

  ProviderContainer sources() {
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        getDetailProvider.overrideWith((ref, args) async {
          asked.add(args.url);
          await answer?.future;
          return MManga(
            name: 'Title ${args.url.substring(1)}',
            link: args.url,
            chapters: [
              for (var n = listed[args.url] ?? 1; n > 0; n--)
                MChapter(name: 'Chapter $n', url: '${args.url}/$n'),
            ],
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> round({
    Duration budget = const Duration(seconds: 20),
    bool unmetered = true,
    Future<void>? stop,
  }) async {
    await runNewChapterRound(
      sources(),
      budget: budget,
      unmetered: unmetered,
      stop: stop,
    );
    await dbWriteQueue.run(() {});
  }

  test('tells of new chapters once, and nothing of a muted title or a hidden '
      'kind', () async {
    add([_title(1), _title(2), _title(3), _title(4, itemType: ItemType.anime)]);
    db.writeTxnSync(
      () => db.settings.putSync(
        db.settings.getSync(227)!..hideItems = ['/AnimeLibrary'],
      ),
    );
    // The title's bell, pressed once.
    await toggleMutedTitle(3);
    listed = {'/1': 3, '/2': 2, '/3': 2, '/4': 2};
    await round();
    expect(asked, ['/1', '/2']);
    expect(posted, hasLength(1));
    expect(posted.single.arguments, containsPair('title', 'New chapters'));
    expect(
      posted.single.arguments,
      containsPair('body', 'Title 1 (2), Title 2'),
    );
    expect(posted.single.arguments, containsPair('badge', 3));
    final told = posted.single.arguments as Map;
    expect(told['chapters'], hasLength(3));
    // Reading is for one title's news.
    expect(
      [for (final button in told['actions'] as List) (button as Map)['id']],
      ['mark', 'download'],
    );
    expect(told['read'], isNull);

    // Due again, and as many chapters as before.
    File('${folder.path}/support/new_chapters.json').deleteSync();
    db.writeTxnSync(
      () => db.mangas.putAllSync([
        for (final manga in db.mangas.where().findAllSync())
          manga..lastUpdate = 1,
      ]),
    );
    await round();
    expect(asked, ['/1', '/2', '/1', '/2']);
    expect(posted, hasLength(1));
  });

  test(
    'a notification stays until Updates was open, also without a badge',
    () async {
      add([_title(1)]);
      db.writeTxnSync(
        () => db.settings.putSync(
          db.settings.getSync(227)!..showUpdatesBadge = false,
        ),
      );
      listed = {'/1': 2};
      await round();
      expect(posted.single.arguments, containsPair('badge', 0));
      await syncNewChapterBadge();
      expect(withdrawn, 0);

      db.writeTxnSync(
        () => db.settings.putSync(
          db.settings.getSync(227)!
            ..updatesLastSeenAt = DateTime.now().millisecondsSinceEpoch + 1,
        ),
      );
      await syncNewChapterBadge();
      expect(withdrawn, 1);
    },
  );

  test('a round that runs out of time goes on where it stopped', () async {
    add([for (var id = 1; id <= 5; id++) _title(id)]);
    answer = Completer();
    final running = round();
    await waitUntil(() => asked.length == 3, what: 'three to be asked for');
    // From here on no further title is started.
    roundMargin = const Duration(days: 1);
    answer!.complete();
    await running;
    expect(asked, ['/1', '/2', '/3']);

    roundMargin = Duration.zero;
    await round();
    expect(asked.skip(3), unorderedEquals(['/4', '/5']));
  });

  test('ends in its time, and a source that did not answer waits for the next '
      'turn', () async {
    add([_title(1)]);
    roundMargin = Duration.zero;
    answer = Completer();
    await round(budget: const Duration(milliseconds: 100));
    expect(asked, ['/1']);
    expect(posted, isEmpty);
    add([_title(2)]);
    answer = null;
    await round();
    expect(asked, ['/1', '/2']);
  });

  test('waits for no answer once stopped, and asks again next time', () async {
    add([_title(1)]);
    answer = Completer();
    final stop = Completer<void>();
    final running = round(stop: stop.future);
    await waitUntil(() => asked.isNotEmpty, what: 'the title to be asked for');
    stop.complete();
    await running;
    answer = null;
    await round();
    expect(asked, ['/1', '/1']);
  });

  test('opening the app asks only for what is expected by now, and not again '
      'within 30 minutes', () async {
    final now = DateTime.now();
    int ago(Duration time) => now.subtract(time).millisecondsSinceEpoch;
    final daily = const ReleasePlan({1, 2, 3, 4, 5, 6, 7}).encode();
    add([
      _title(1)
        ..releasePlan = daily
        ..lastUpdate = ago(const Duration(days: 2)),
      _title(2)
        ..nextUpdate = now.add(const Duration(days: 3)).millisecondsSinceEpoch
        ..lastUpdate = ago(const Duration(days: 2)),
      _title(3)
        ..releasePlan = daily
        ..lastUpdate = ago(const Duration(minutes: 29)),
      // Yesterday's is still not here, though asked an hour ago.
      _title(4)
        ..releasePlan = ReleasePlan({
          now.subtract(const Duration(days: 1)).weekday,
        }).encode()
        ..lastUpdate = ago(const Duration(hours: 1)),
    ]);
    Future<void> open(ConnectivityResult link) async {
      await lookForDue(sources(), links: [link]);
      await dbWriteQueue.run(() {});
    }

    await open(ConnectivityResult.mobile);
    await open(ConnectivityResult.none);
    expect(asked, isEmpty);
    expect(settingsRepository.current.libraryCheckedAt, isNull);
    listed = {'/1': 2};
    await open(ConnectivityResult.wifi);
    expect(asked, unorderedEquals(['/1', '/4']));
    expect(settingsRepository.current.libraryCheckedAt, isNotNull);
    await open(ConnectivityResult.wifi);
    // The hourly look leaves it alone too.
    await round();
    expect(asked.where((link) => link == '/1'), hasLength(1));
    // It tells nothing of what it found.
    expect(posted, isEmpty);
  });

  test('opening the app has the days to come asked for', () async {
    db.writeTxnSync(
      () => db.sources.putSync(
        Source(
          id: 1,
          name: 'A',
          lang: 'en',
          isAdded: true,
          itemType: ItemType.anime,
        ),
      ),
    );
    add([
      _title(1, itemType: ItemType.anime)
        ..name = '仙途'
        ..lastUpdate = DateTime.now().millisecondsSinceEpoch,
    ]);
    final hosts = <String>[];
    await http.runWithClient(
      () async {
        await lookForDue(sources(), links: [ConnectivityResult.wifi]);
        await waitUntil(
          () => hosts.contains('api.bgm.tv'),
          what: 'Bangumi to be asked',
        );
      },
      () => MockClient((request) async {
        hosts.add(request.url.host);
        return http.Response('', 404);
      }),
    );
    expect(asked, isEmpty);
  });

  test('an opening while another still asks does not ask again', () async {
    final daily = const ReleasePlan({1, 2, 3, 4, 5, 6, 7}).encode();
    add([for (var id = 1; id <= 3; id++) _title(id)..releasePlan = daily]);
    final container = sources();
    Future<int> open() =>
        lookForDue(container, links: [ConnectivityResult.wifi]);
    final held = answer = Completer();
    final first = open();
    await waitUntil(() => asked.length == 1, what: 'the first one');
    // The second opening gets its answers while the first still waits.
    answer = null;
    await open();
    held.complete();
    await first;
    await dbWriteQueue.run(() {});
    expect(asked, unorderedEquals(['/1', '/2', '/3']));
  });

  test('a day the source stated is kept while it is waited for', () async {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    add([
      _title(1)
        ..nextUpdate = yesterday.millisecondsSinceEpoch
        ..lastUpdate = now
            .subtract(const Duration(days: 2))
            .millisecondsSinceEpoch,
    ]);
    await lookForDue(sources(), links: [ConnectivityResult.wifi]);
    await dbWriteQueue.run(() {});
    expect(asked, ['/1']);
    expect(db.mangas.getSync(1)!.nextUpdate, yesterday.millisecondsSinceEpoch);
  });

  test('keeps to Wi-Fi when updates do', () async {
    add([_title(1)]);
    await round(unmetered: false);
    expect(asked, isEmpty);
  });

  test('names episodes as such, and no title when content is hidden', () {
    final found = [(_title(1, itemType: ItemType.anime), 2), (_title(2), 1)];
    final l10n = AppLocalizationsEn();
    expect(
      newChapterNotice(l10n, found, hidden: false).title,
      'New chapters and episodes',
    );
    expect(
      newChapterNotice(l10n, [found.first], hidden: false).link,
      'tabiyomi://title?id=1',
    );
    expect(
      [
        for (final b in newChapterButtons(l10n, [found.first]).buttons) b.title,
      ],
      ['Watch', 'Mark as watched', 'Download'],
    );
    final hidden = newChapterNotice(l10n, found, hidden: true);
    expect((hidden.body, hidden.link), ('In 2 titles', 'tabiyomi://updates'));
  });
}
