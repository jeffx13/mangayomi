import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';

import '../../support/test_db.dart';

Manga _title(int id, String name) => Manga(
  id: id,
  source: 'Demo',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'zh',
  link: '/show',
  name: name,
  status: Status.ongoing,
  description: '',
  sourceId: null,
  itemType: ItemType.anime,
);

/// Subjects by id: name, first number, episodes, first day.
final _subjects = {
  1: ('仙途', 1, 10, DateTime(2025, 1, 4)),
  2: ('仙途 第二季', 11, 10, DateTime(2026, 2, 28)),
  3: ('旧梦', 1, 3, DateTime(2024, 1, 1)),
  4: ('长生', 1, 3, DateTime(2024, 1, 1)),
  // Announced, without days.
  5: ('长生 第二季', 4, 2, DateTime(2099, 1, 1)),
};

void main() {
  late Isar db;
  late Directory dir;
  late DateTime now;
  var offline = false;

  /// What was asked: keywords, and subjects' ids.
  final asked = <Object>[];

  setUp(() async {
    db = await openTestDb();
    dir = await Directory.systemTemp.createTemp('bangumi-');
    now = DateTime(2026, 4, 3, 12);
    offline = false;
    asked.clear();
  });
  tearDown(() => dir.delete(recursive: true));

  BangumiStore store() => BangumiStore(
    directory: () async => dir,
    now: () => now,
    pause: (_) async {},
  );

  Manga stored(int id, String name, {int episodes = 12}) {
    final manga = _title(id, name);
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      for (var n = 1; n <= episodes; n++) {
        final chapter = Chapter(mangaId: id, name: '第$n集')..manga.value = manga;
        db.chapters.putSync(chapter);
        chapter.manga.saveSync();
      }
    });
    return manga;
  }

  Future<T> online<T>(Future<T> Function() body) => http.runWithClient(
    body,
    () => MockClient((request) async {
      if (offline) throw const SocketException('offline');
      final Object answer;
      if (request.method == 'POST') {
        final keyword = (jsonDecode(request.body) as Map)['keyword'] as String;
        asked.add(keyword);
        answer = {
          'data': [
            for (final MapEntry(:key, :value) in _subjects.entries)
              if (value.$1.startsWith(keyword))
                {'id': key, 'name': value.$1, 'type': 2, 'platform': 'WEB'},
          ],
        };
      } else {
        final id = int.parse(request.url.queryParameters['subject_id']!);
        asked.add(id);
        final (_, from, count, first) = _subjects[id]!;
        answer = {
          'total': count,
          'data': [
            for (var i = 0; i < count; i++)
              {
                'sort': from + i,
                'ep': i + 1,
                'airdate': DateTime(
                  first.year,
                  first.month,
                  first.day + 7 * i,
                ).toIso8601String().substring(0, 10),
                'name': '$id-${i + 1}',
              },
          ],
        };
      }
      return http.Response.bytes(utf8.encode(jsonEncode(answer)), 200);
    }),
  );

  test('keeps the days, and reads them again from the device', () async {
    final manga = stored(1, '仙途');
    final first = store();
    expect(first.peek(manga), isNull);
    expect(await online(() => first.refresh([manga])), isTrue);
    expect(asked, ['仙途', 1, 2]);
    expect(first.peek(manga)![13], (day: DateTime(2026, 3, 14), name: '2-3'));

    final second = store();
    await second.load();
    expect(second.peek(manga), first.peek(manga));
  });

  test('a title whose page is open is asked about before those that wait; '
      'offline none is', () async {
    final shows = [stored(1, '仙途'), stored(3, '旧梦'), stored(4, '长生')];
    final store_ = store();
    final (all, page) = await online(() async {
      final all = store_.refresh(shows.take(2));
      final page = store_.refresh([shows.last], first: true);
      return (await all, await page);
    });
    expect((all, page), (true, true));
    expect(asked.whereType<String>(), ['长生', '仙途', '旧梦']);

    offline = true;
    now = now.add(const Duration(days: 8));
    expect(
      await online(() => store_.refresh(shows))
          .timeout(const Duration(seconds: 5)),
      isFalse,
    );
    expect(store_.peek(shows.first), isNotEmpty);
  });

  test('one answer that takes too long says nothing of the others, three in a '
      'row do', () async {
    final shows = [stored(1, '长生'), stored(2, '仙途'), stored(3, '旧梦')];
    late Set<String> slow;
    final asked = <String>[];
    Future<bool> refresh(BangumiStore store) => http.runWithClient(
      () => store.refresh(shows),
      () => MockClient((request) async {
        if (request.method != 'POST') return http.Response('{"data": []}', 200);
        final keyword = (jsonDecode(request.body) as Map)['keyword'] as String;
        asked.add(keyword);
        return http.Response(
          '{"data": []}',
          slow.contains(keyword) ? 504 : 200,
        );
      }),
    );

    slow = {'长生'};
    final kept = store();
    expect(await refresh(kept), isTrue);
    // One that failed is asked for once more.
    expect(asked, ['长生', '长生', '仙途', '旧梦']);
    expect(
      [for (final show in shows) kept.peek(show)],
      [null, isEmpty, isEmpty],
    );

    asked.clear();
    shows.add(stored(4, '无名'));
    now = now.add(const Duration(days: 31));
    slow = {'长生', '仙途', '旧梦'};
    expect(await refresh(kept), isFalse);
    expect(asked.toSet(), {'长生', '仙途', '旧梦'});
  });

  test('a title that waits already is not asked about twice', () async {
    final shows = [stored(1, '仙途'), stored(3, '旧梦'), stored(4, '长生')];
    final kept = store();
    await online(() async {
      final all = kept.refresh(shows);
      final again = kept.refresh(shows.skip(1));
      final page = kept.refresh([shows.last], first: true);
      expect([await all, await again, await page], everyElement(isTrue));
    });
    expect(asked.whereType<String>(), ['长生', '仙途', '旧梦']);
  });

  test('asks of episodes to come daily, the running season alone', () async {
    final manga = stored(1, '仙途');
    final kept = store();
    await online(() => kept.refresh([manga]));
    asked.clear();

    now = now.add(const Duration(hours: 23));
    expect(await online(() => kept.refresh([manga])), isFalse);
    expect(asked, isEmpty);
    now = now.add(const Duration(hours: 1));
    expect(await online(() => kept.refresh([manga])), isTrue);
    expect(asked, [2]);
  });

  test('asks as soon as the newest day it knows has passed', () async {
    final manga = stored(1, '仙途');
    final kept = store();
    // The day of the last episode, late in it.
    now = DateTime(2026, 5, 2, 23);
    await online(() => kept.refresh([manga]));
    asked.clear();
    now = DateTime(2026, 5, 3, 1);
    await online(() => kept.refresh([manga]));
    expect(asked, [2]);
  });

  test('asks weekly with none to come, without reading what is over', () async {
    final manga = stored(1, '旧梦', episodes: 3);
    final kept = store();
    await online(() => kept.refresh([manga]));
    asked.clear();

    now = now.add(const Duration(days: 6));
    await online(() => kept.refresh([manga]));
    expect(asked, isEmpty);
    now = now.add(const Duration(days: 1));
    await online(() => kept.refresh([manga]));
    expect(asked, ['旧梦']);
  });

  test('knows that a season without days is still to come', () async {
    final manga = stored(1, '长生', episodes: 3);
    final over = stored(2, '旧梦', episodes: 3);
    final kept = store();
    await online(() => kept.refresh([manga, over]));
    expect((kept.undated(manga), kept.undated(over)), (true, false));
  });

  test('asks monthly for one Bangumi does not have', () async {
    final manga = stored(1, '无名');
    final kept = store();
    expect(await online(() => kept.refresh([manga])), isTrue);
    expect(kept.peek(manga), isEmpty);
    asked.clear();

    now = now.add(const Duration(days: 29));
    await online(() => kept.refresh([manga]));
    expect(asked, isEmpty);
    now = now.add(const Duration(days: 1));
    await online(() => kept.refresh([manga]));
    expect(asked, ['无名']);
  });

  test('asks a renamed title again', () async {
    final manga = stored(1, '旧梦', episodes: 3);
    final kept = store();
    await online(() => kept.refresh([manga]));
    asked.clear();

    manga.name = '仙途';
    expect(kept.peek(manga), isNull);
    await online(() => kept.refresh([manga]));
    expect(asked, ['仙途', 1, 2]);
  });

  test('passes over what it cannot tell, and stops at an error', () async {
    final latin = stored(1, 'Weekly');
    final empty = stored(2, '仙途', episodes: 0);
    final manga = stored(3, '仙途');
    final kept = store();
    await online(() => kept.refresh([latin, empty]));
    expect(asked, isEmpty);

    offline = true;
    expect(await online(() => kept.refresh([manga])), isFalse);
    expect(kept.peek(manga), isNull);
  });

  test('takes a day from a chapter only where it tells one', () {
    final at = DateTime.utc(2026, 3, 1, 20).millisecondsSinceEpoch;
    final loaded = DateTime.utc(2026, 3, 9, 4).millisecondsSinceEpoch;
    final here = episodesHere('仙途', [
      Chapter(mangaId: 1, name: '第1集', dateUpload: '$loaded'),
      Chapter(mangaId: 1, name: '第2集', dateUpload: '$loaded'),
      Chapter(mangaId: 1, name: '第3集', dateUpload: '$at'),
      Chapter(mangaId: 1, name: '第4集', dateUpload: '$at', isTrailer: true),
      Chapter(mangaId: 1, name: '第5集', isExtra: true),
    ], now: now);
    expect(here.numbers, {1, 2, 3});
    // Already the next day in China.
    expect(here.days, {3: DateTime(2026, 3, 2)});
  });
}
