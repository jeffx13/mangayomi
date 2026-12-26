import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/services/danmaku/bangumi_data.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/danmaku/danmaku_search.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/series_memory.dart';
import 'package:mangayomi/services/show_issue.dart';
import 'package:mangayomi/services/show_kind.dart';

/// A site with one made-up show of 30 episodes, counting what is asked.
class _Site extends DanmakuPlatform {
  _Site(this.site, {this.title = '庆余年 第二季'}) : super(ServiceNet());

  @override
  final DanmakuSite site;
  final String title;
  final asked = <String>[];

  /// Where the episode list ends, how long each is, and what a search waits
  /// for.
  int last = 30, seconds = 2700;
  Future<void>? held;

  /// What another site's search names of its shows; null when that one fails.
  List<String>? beside = const [];

  /// How often each part still fails to arrive, and the search.
  final failing = <int, int>{};
  int lost = 0;

  @override
  List<String> get hosts => const [];

  @override
  Future<List<DanmakuShow>> search(String name) async {
    asked.add('search $name');
    await held;
    if (lost-- > 0) throw const SocketException('offline');
    return [
      DanmakuShow(site: site, id: '1', title: '$title 解说'),
      DanmakuShow(site: site, id: '2', title: title),
    ];
  }

  @override
  Future<List<DanmakuShow>> searchBeside(String name) async {
    asked.add('beside $name');
    return [
      for (final (i, title)
          in (beside ?? (throw const SocketException('offline'))).indexed)
        DanmakuShow(site: site, id: 'b$i', title: title),
    ];
  }

  @override
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  }) async {
    asked.add('episodes ${show.id}');
    return [
      for (var n = 1; n <= last; n++)
        DanmakuEpisode(number: n, id: 'e$n', seconds: seconds),
    ];
  }

  @override
  Future<List<DanmakuPart>> parts(
    DanmakuShow show,
    DanmakuEpisode episode,
    int seconds,
  ) async => [
    for (var i = 0; i * 300 < seconds; i++)
      DanmakuPart(i * 300, (i + 1) * 300, () async {
        final left = failing[i] ?? 0;
        if (left > 0) {
          failing[i] = left - 1;
          throw const SocketException('offline');
        }
        asked.add('part ${episode.number}.$i');
        return [Danmaku(i * 300 + 1, 'c$i')];
      }),
  ];
}

/// A site whose whole list ends before the episode, and begins with an extra.
class _Around extends _Site {
  _Around() : super(DanmakuSite.tencent);

  @override
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  }) async => [
    if (around == null) const DanmakuEpisode(id: 'extra'),
    for (var n = around == null ? 1 : around - 1; n <= (around ?? 38) + 1; n++)
      DanmakuEpisode(number: n, id: 'e$n'),
  ];
}

/// A site with what it is given: its shows, and the rows of each by its id.
class _Listed extends DanmakuPlatform {
  _Listed(this.shows, this.rows, {this.framing}) : super(ServiceNet());

  final List<(String title, String kind, int? year)> shows;
  final Map<int, List<DanmakuEpisode>> rows;

  /// Where an episode's opening and ending are, told when asked for.
  final (int, int)? framing;
  final asked = <String>[];

  @override
  DanmakuSite get site => DanmakuSite.iqiyi;

  @override
  List<String> get hosts => const [];

  @override
  Future<List<DanmakuShow>> search(String name) async {
    asked.add(name);
    return [
      for (final (i, (title, kind, year)) in shows.indexed)
        DanmakuShow(site: site, id: '$i', title: title, kind: kind, year: year),
    ];
  }

  @override
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  }) async => rows[int.parse(show.id)] ?? const [];

  @override
  Future<DanmakuEpisode> framed(
    DanmakuShow show,
    DanmakuEpisode episode,
  ) async => episode.timed(begins: framing?.$1, ends: framing?.$2);

  @override
  Future<List<DanmakuPart>> parts(
    DanmakuShow show,
    DanmakuEpisode episode,
    int seconds,
  ) async => [
    DanmakuPart(
      0,
      seconds,
      () async => const [Danmaku(30, 'opening'), Danmaku(150, 'story')],
    ),
  ];
}

class _NoNames extends BangumiData {
  _NoNames([this.found]) : super(ServiceNet());

  final AnimeNames? found;

  @override
  Future<AnimeNames?> find({
    required List<String> names,
    required int season,
    int? malId,
    int? aniListId,
  }) async => found;
}

void main() {
  final memory = <String, Map<String, dynamic>>{};

  setUp(() {
    memory.clear();
    SeriesMemory.read = (series, kind) => memory['$series $kind'];
    SeriesMemory.write = (series, kind, value) =>
        memory['$series $kind'] = value!;
  });

  DanmakuSearch search(
    List<_Site> sites, {
    int? episode = 10,
    int season = 2,
  }) => DanmakuSearch(
    query: () async => EpisodeQuery(
      names: const ['慶餘年'],
      season: season,
      episode: episode,
      seriesId: 7,
    ),
    platforms: sites,
    anime: _NoNames(),
  );

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('seasons, scripts and other cuts are told apart', () {
    final wanted = DanmakuWanted(const ['慶餘年'], 2);
    expect(wanted.query, '庆余年 第2季');
    expect(wanted.judge('庆余年第二季'), (true, null));
    expect(wanted.judge('庆余年 Season 2'), (true, null));
    expect(wanted.judge('庆余年'), (true, DanmakuDoubt.season));
    expect(wanted.judge('庆余年2 解说版').$1, isFalse);
    expect(wanted.judge('藏海传').$1, isFalse);
  });

  test('numbering that counts on from a season before is mapped', () {
    expect(episodeOf({13: 'a', 14: 'b'}, 2), 'b');
    expect(episodeOf({1: 'a', 2: 'b'}, 2), 'b');
  });

  test('parts load from the playhead on, and a seek loads its own', () async {
    final site = _Site(DanmakuSite.tencent);
    final found = search([site])..playingAt(const Duration(seconds: 650));
    await found.start();
    await settle();
    expect(found.results.single.state, DanmakuState.found);
    final parts = site.asked.where((a) => a.startsWith('part')).toList();
    expect(parts, ['part 10.2', 'part 10.3', 'part 10.4']);
    expect(found.comments.map((c) => c.time), [601, 901, 1201]);
    found.playingAt(const Duration(seconds: 2400));
    await settle();
    expect(site.asked, contains('part 10.8'));
    found.dispose();
  });

  test('the next episode asks no search, and a miss is not asked', () async {
    final hit = _Site(DanmakuSite.tencent);
    final miss = _Site(DanmakuSite.mango, title: '别的戏');
    await search([hit, miss]).start();
    hit.asked.clear();
    miss.asked.clear();
    final next = search([hit, miss], episode: 11);
    await next.start();
    await settle();
    expect(hit.asked.where((a) => !a.startsWith('part')), ['episodes 2']);
    expect(miss.asked, isEmpty);
    expect(next.results.last.state, DanmakuState.notFound);
  });

  test('another length is offered, not loaded, until taken', () async {
    final site = _Site(DanmakuSite.iqiyi);
    final found = search([site])..videoLength = const Duration(minutes: 23);
    await found.start();
    final result = found.results.single;
    expect(result.state, DanmakuState.unsure);
    expect(result.doubt, DanmakuDoubt.length);
    expect(found.comments, isEmpty);
    await found.use(DanmakuSite.iqiyi);
    await settle();
    expect(found.results.single.state, DanmakuState.found);
    expect(found.comments, isNotEmpty);
  });

  test('where no site has this cut the nearest is taken', () async {
    final far = _Site(DanmakuSite.tencent);
    final near = _Site(DanmakuSite.youku)..seconds = 2600;
    final found = search([far, near])
      ..videoLength = const Duration(seconds: 2350);
    await found.start();
    expect(
      [for (final r in found.results) r.state],
      [DanmakuState.unsure, DanmakuState.found],
    );
    // One that has it leaves the others an offer.
    final right = _Site(DanmakuSite.mango)..seconds = 2350;
    memory.clear();
    final again = search([far, near, right])
      ..videoLength = const Duration(seconds: 2350);
    await again.start();
    expect(
      [for (final r in again.results) r.state],
      [DanmakuState.unsure, DanmakuState.unsure, DanmakuState.found],
    );
  });

  test('the nearest cut goes once a site has this one', () async {
    final near = _Site(DanmakuSite.tencent)..seconds = 2600;
    final right = _Site(DanmakuSite.youku)
      ..seconds = 2350
      ..lost = 1;
    final found = search([near, right])
      ..videoLength = const Duration(seconds: 2350);
    await found.start();
    expect(found.results.first.state, DanmakuState.found);
    await found.retry(DanmakuSite.youku);
    await settle();
    expect(
      [for (final r in found.results) r.state],
      [DanmakuState.unsure, DanmakuState.found],
    );
    expect(found.results.first.count, 0);
  });

  test('of two shows of one name the one with this cut is taken', () async {
    final site = _Listed(
      const [('射雕英雄传', '电视剧', null), ('射雕英雄传', '电视剧', null)],
      const {
        0: [DanmakuEpisode(number: 5, id: 'old', seconds: 2580)],
        1: [DanmakuEpisode(number: 5, id: 'new', seconds: 2700)],
      },
    );
    final found = DanmakuSearch(
      query: () async => const EpisodeQuery(names: ['射雕英雄传'], episode: 5),
      platforms: [site],
      anime: _NoNames(),
    )..videoLength = const Duration(seconds: 2700);
    await found.start();
    expect(found.results.single.episode!.id, 'new');
  });

  test('an issue picked by hand is that one the next time too', () async {
    final site = _Listed(
      const [('现在就出发 第2季', '综艺', 2025)],
      {
        0: [
          DanmakuEpisode(
            id: 'games',
            title: '游戏特辑：全票打飞大将军',
            day: DateTime.utc(2025, 1, 12),
            seconds: 2383,
          ),
        ],
      },
    );
    DanmakuSearch of(int day) => DanmakuSearch(
      query: () async => EpisodeQuery(
        names: const ['现在就出发'],
        season: 2,
        kind: ShowKind.variety,
        issue: ShowIssue.read('正片', day: DateTime.utc(2025, 1, day)),
        seriesId: 7,
      ),
      platforms: [site],
      anime: _NoNames(),
    )..videoLength = const Duration(seconds: 3000);
    final first = of(5);
    await first.start();
    expect(first.results.single.state, isNot(DanmakuState.found));
    final show = (await first.shows(site.site, '现在就出发')).single;
    await first.pick(show, (await first.episodesOf(show).last).single);
    final again = of(5);
    await again.start();
    expect(again.results.single.state, DanmakuState.found);
    expect(again.results.single.episode!.id, 'games');
    final other = of(20);
    await other.start();
    expect(other.results.single.state, isNot(DanmakuState.found));
  });

  test('a show picked on one site is looked for on the others', () async {
    const title = '奔跑吧·大湾区篇';
    final one = _Site(DanmakuSite.tencent, title: title);
    final other = _Site(DanmakuSite.youku, title: title);
    final found = search([one, other], season: 1);
    await found.start();
    expect({for (final r in found.results) r.state}, {DanmakuState.notFound});
    final show = (await found.shows(DanmakuSite.tencent, title)).first;
    await found.pick(show, const DanmakuEpisode(number: 10, id: 'e10'));
    await settle();
    expect(found.results.last.state, DanmakuState.found);
    expect(found.results.last.picked, isFalse);
    await found.forget(DanmakuSite.tencent);
    expect(memory['7 danmaku']!['called'], isNull);
    expect(found.results.first.state, DanmakuState.notFound);
  });

  test('what was typed is listed first, then its other seasons', () async {
    const variety = '综艺';
    // As Tencent had them, what is only like it first.
    final site = _Listed(const [
      ('五十公里桃花坞 第6季', variety, 2026),
      ('现在就出发 第3季', variety, 2025),
      ('现在就出发·狼人杀棍王特辑', variety, null),
      ('现在就出发 第4季', variety, 2026),
      ('现在就出发', variety, 2023),
    ], const {});
    final found = DanmakuSearch(
      query: () async => const EpisodeQuery(names: ['x']),
      platforms: [site],
      anime: _NoNames(),
    );
    expect(
      [for (final show in await found.shows(site.site, '现在就出发4')) show.title],
      ['现在就出发 第4季', '现在就出发 第3季', '现在就出发', '现在就出发·狼人杀棍王特辑', '五十公里桃花坞 第6季'],
    );
  });

  test('a show without the episode is named, another is not offered', () async {
    final site = _Listed(
      const [('奔跑吧 第9季', '综艺', 2025), ('奔跑吧·大湾区篇', '综艺', 2026)],
      const {
        0: [DanmakuEpisode(id: 'a', title: '第7期：别的季', seconds: 6100)],
        1: [DanmakuEpisode(id: 'b', title: '第6期：熟人加盟', seconds: 6157)],
      },
    );
    final found = DanmakuSearch(
      query: () async => EpisodeQuery(
        names: const ['奔跑吧大湾区篇'],
        kind: ShowKind.variety,
        issue: ShowIssue.read('第7期'),
      ),
      platforms: [site],
      anime: _NoNames(),
    )..videoLength = const Duration(seconds: 6120);
    await found.start();
    final result = found.results.single;
    expect(result.state, DanmakuState.notFound);
    expect(result.show!.title, '奔跑吧·大湾区篇');
  });

  test('a list to pick from begins around the episode, then is whole', () async {
    final site = _Around();
    final found = search([site], episode: 40);
    final show = DanmakuShow(site: site.site, id: '2', title: '庆余年 第二季');
    final lists = await found.episodesOf(show).toList();
    expect(
      [for (final list in lists) list.map((e) => e.number).toList()],
      [
        [39, 40, 41],
        // What the whole list leaves out stays, and what has no number is last.
        [for (var n = 1; n <= 41; n++) n, null],
      ],
    );
  });

  test('a hand pick keeps its offset, and a site can be off', () async {
    final site = _Site(DanmakuSite.youku);
    final first = search([site]);
    await first.start();
    final show = (await first.shows(DanmakuSite.youku, 'x')).last;
    await first.pick(
      show,
      const DanmakuEpisode(number: 22, id: 'e22', seconds: 2700),
    );
    site.asked.clear();
    final next = search([site], episode: 11);
    await next.start();
    await settle();
    expect(next.results.single.episode!.number, 23);
    next.setOn(DanmakuSite.youku, false);
    expect(next.comments, isEmpty);
    final again = search([site], episode: 12);
    await again.start();
    expect(again.results.single.on, isFalse);
  });

  test('another episode and name are asked of the sites and kept', () async {
    final site = _Site(DanmakuSite.youku);
    final first = search([site]);
    await first.start();
    await first.askFor(14);
    expect(first.results.single.episode!.number, 14);
    final next = search([site], episode: 11);
    await next.start();
    expect(next.results.single.episode!.number, 15);
    site.asked.clear();
    await next.searchAs('别名');
    expect(site.asked, contains('search 别名 第2季'));
    await next.askFor(11);
    expect(memory['7 danmaku']!['shift'], isNull);
    await next.searchAs('Joy of Life');
    expect(site.asked, contains('search Joy of Life 第2季'));
  });

  test('another season leaves what one was given', () async {
    final site = _Site(DanmakuSite.youku);
    final second = search([site]);
    await second.start();
    await second.askFor(14);
    final first = search([site], season: 1);
    await first.start();
    await first.askFor(12);
    final back = search([site]);
    await back.start();
    expect(back.results.single.episode!.number, 14);
  });

  test('a part that did not arrive is asked for again later', () async {
    final site = _Site(DanmakuSite.tencent)..failing.addAll({0: 2, 1: 2, 2: 2});
    final found = search([site]);
    await found.start();
    await settle();
    await settle();
    expect(found.comments, isEmpty);
    found.playingAt(const Duration(seconds: 25));
    await settle();
    expect(found.comments, hasLength(3));
    found.dispose();
  });

  test(
    'a site that was not reached is asked again as the video plays',
    () async {
      final site = _Site(DanmakuSite.tencent)..lost = 1;
      final found = search([site]);
      await found.start();
      expect(found.results.single.state, DanmakuState.unreachable);
      found.playingAt(const Duration(seconds: 25));
      await settle();
      expect(found.results.single.state, DanmakuState.found);
      expect(found.results.single.count, greaterThan(0));
    },
  );

  test('a download asks a failed part twice, and says what it lacks', () async {
    final once = search([_Site(DanmakuSite.tencent)..failing[8] = 1]);
    expect(await once.everything(), hasLength(9));
    expect(once.cutShort, isFalse);
    final twice = search([_Site(DanmakuSite.tencent)..failing[8] = 2]);
    expect(await twice.everything(), hasLength(8));
    expect(twice.cutShort, isTrue);
  });

  test('a pick on a special is not taken for the series', () async {
    final site = _Site(DanmakuSite.youku);
    final special = search([site], episode: null);
    await special.pick(
      (await special.shows(DanmakuSite.youku, 'x')).last,
      const DanmakuEpisode(number: 22, id: 'e22', seconds: 2700),
    );
    expect(special.results.single.state, DanmakuState.found);
    expect(memory['7 danmaku']?['sites'], isNull);
  });

  test('a show picked or own comments off are searched for later', () async {
    final site = _Site(DanmakuSite.youku);
    expect(await search([site]).chosen(), isFalse);
    final first = search([site]);
    await first.pick(
      (await first.shows(DanmakuSite.youku, 'x')).last,
      const DanmakuEpisode(number: 10, id: 'e10', seconds: 2700),
    );
    expect(await search([site]).chosen(), isTrue);
    first.setOn(DanmakuSite.youku, false);
    expect(await search([site]).chosen(), isFalse);
    first.ownOn = false;
    expect(await search([site]).chosen(), isTrue);
  });

  test('a Chinese name that could not be looked up records no miss', () async {
    final site = _Site(DanmakuSite.tencent, title: '葬送的芙莉莲');
    final found = DanmakuSearch(
      query: () async =>
          const EpisodeQuery(names: ['Frieren'], episode: 1, seriesId: 7),
      platforms: [site],
      net: ServiceNet(
        client: MockClient((_) async => throw const SocketException('slow')),
      ),
      anime: _NoNames(),
    );
    await found.start();
    expect(found.results.single.state, DanmakuState.notFound);
    expect(memory['7 danmaku']?['sites'], isNull);
  });

  test('what a site leaves out of its search is asked beside it', () async {
    final whole = _Site(DanmakuSite.tencent);
    final lacking = _Site(DanmakuSite.mango, title: '别的戏')
      ..beside = ['庆余年 第二季'];
    final cut = _Site(DanmakuSite.youku, title: '别的戏')..beside = null;
    final found = search([whole, lacking, cut]);
    await found.start();
    await settle();
    expect(whole.asked.where((a) => a.startsWith('beside')), isEmpty);
    expect(found.results.map((r) => r.show?.id), ['2', 'b0', null]);
    // The one that could not be asked is asked again with the next episode.
    expect((memory['7 danmaku']!['sites'] as Map).keys, ['tencent', 'mango']);
  });

  test('an episode not listed yet is no miss for the series', () async {
    final site = _Site(DanmakuSite.tencent)..last = 9;
    await search([site], episode: 9).start();
    final early = search([site]);
    await early.start();
    expect(early.results.single.state, DanmakuState.notFound);
    final back = search([site], episode: 9);
    await back.start();
    expect(back.results.single.state, DanmakuState.found);
  });

  test('a choice made before the search keeps what was remembered', () async {
    await search([_Site(DanmakuSite.tencent)]).start();
    final later = search([_Site(DanmakuSite.tencent)])..ownOn = false;
    await settle();
    expect(later.ownOn, isFalse);
    expect(memory['7 danmaku']!['own'], isFalse);
    expect(memory['7 danmaku']!['sites'], isNotEmpty);
  });

  test('a hand pick does not wait for the other sites', () async {
    final held = Completer<void>();
    final slow = _Site(DanmakuSite.youku)..held = held.future;
    final quick = _Site(DanmakuSite.tencent);
    final found = search([quick, slow]);
    unawaited(found.start());
    await settle();
    await found
        .pick(
          (await found.shows(DanmakuSite.tencent, 'x')).last,
          const DanmakuEpisode(number: 3, id: 'e3', seconds: 2700),
        )
        .timeout(const Duration(seconds: 1));
    await found
        .pick(
          DanmakuShow(site: DanmakuSite.youku, id: '9', title: 'picked'),
          const DanmakuEpisode(number: 10, id: 'e10', seconds: 2700),
        )
        .timeout(const Duration(seconds: 1));
    held.complete();
    await settle();
    await settle();
    // What the slow search then finds does not undo the pick.
    expect(found.results.last.show!.id, '9');
    final sites = memory['7 danmaku']!['sites'] as Map;
    expect(sites['youku']['show']['id'], '9');
  });

  test('a download that searches undoes no choice made meanwhile', () async {
    final held = Completer<void>();
    final download = search([_Site(DanmakuSite.tencent)..held = held.future]);
    unawaited(download.start());
    await settle();
    final player = search([
      _Site(DanmakuSite.tencent),
      _Site(DanmakuSite.youku),
    ]);
    await player.start();
    await player.pick(
      DanmakuShow(site: DanmakuSite.tencent, id: '9', title: 'picked'),
      const DanmakuEpisode(number: 10, id: 'e10', seconds: 2700),
    );
    player.setOn(DanmakuSite.youku, false);
    held.complete();
    await settle();
    await settle();
    expect(download.results.single.state, DanmakuState.found);
    final kept = memory['7 danmaku']!;
    expect((kept['sites'] as Map)['tencent']['show']['id'], '9');
    expect(kept['off'], ['youku']);
  });

  test('a length told late takes the match back and keeps it', () async {
    final site = _Site(DanmakuSite.iqiyi);
    final found = search([site]);
    await found.start();
    found.videoLength = const Duration(minutes: 3);
    found.videoLength = const Duration(minutes: 45);
    await settle();
    expect(found.results.single.state, DanmakuState.found);
    expect((memory['7 danmaku']!['sites'] as Map)['iqiyi'], isNotNull);
  });

  DanmakuSearch searchFor(
    EpisodeQuery query,
    _Listed site, [
    AnimeNames? names,
  ]) => DanmakuSearch(
    query: () async => query,
    platforms: [site],
    anime: _NoNames(names),
  );

  test('an issue is looked for in the season that aired that day', () async {
    DanmakuEpisode issue(String title, DateTime day, [int seconds = 5400]) =>
        DanmakuEpisode(id: title, title: title, day: day, seconds: seconds);
    final site = _Listed(
      const [
        ('令人心动的offer 第8季', '综艺', 2026),
        ('令人心动的offer 第2季', '综艺', 2020),
        ('令人心动的offer', '综艺', 2019),
      ],
      {
        0: [issue('第6期：首次淘汰', DateTime.utc(2026, 11, 26))],
        1: [issue('第6期：新的老师', DateTime.utc(2020, 12, 30))],
        2: [
          issue('第6期：实习生收集证据', DateTime.utc(2019, 12, 4)),
          issue('第6期加更：幕后', DateTime.utc(2019, 12, 4), 1200),
        ],
      },
    );
    final found = searchFor(
      EpisodeQuery(
        names: const ['令人心动的offer'],
        kind: ShowKind.variety,
        issue: ShowIssue.read('1204期', day: DateTime.utc(2019, 12, 4)),
      ),
      site,
    )..videoLength = const Duration(seconds: 5402);
    await found.start();
    expect(found.results.single.state, DanmakuState.found);
    expect(found.results.single.episode!.title, '第6期：实习生收集证据');
  });

  test('a copy without its opening gets its comments earlier', () async {
    final site = _Listed(
      const [('狂飙', '电视剧', 2023)],
      const {
        0: [DanmakuEpisode(number: 39, id: 'e', seconds: 2733)],
      },
      framing: (92, 2588),
    );
    final found = searchFor(
      const EpisodeQuery(names: ['狂飙'], episode: 39, kind: ShowKind.series),
      site,
    );
    await found.start();
    await settle();
    expect(found.comments.map((c) => c.time), [30, 150]);
    // The length comes once the video is open.
    found.videoLength = const Duration(seconds: 2501);
    expect(found.comments, isEmpty);
    await settle();
    await settle();
    expect(found.results.single.state, DanmakuState.found);
    expect(found.comments.map((c) => (c.time, c.text)), [(58, 'story')]);
  });

  test('an anime is found under its other name', () async {
    final site = _Listed(
      const [('航海王', '动漫', null)],
      const {
        0: [DanmakuEpisode(number: 557, id: 'e', seconds: 1420)],
      },
    );
    final found = searchFor(
      const EpisodeQuery(names: ['海贼王'], episode: 557, kind: ShowKind.anime),
      site,
      (chinese: '海贼王', others: ['航海王'], bilibili: null),
    );
    await found.start();
    expect(found.results.single.state, DanmakuState.found);
    // Its first answer had it already.
    expect(site.asked, ['海贼王']);
  });

  test('a title that ends in a number is itself', () {
    final wanted = DanmakuWanted(const ['Kaiju No. 8'], 1);
    expect(wanted.judge('Kaiju No. 8'), (true, null));
  });

  test('anime names are fetched once, and a cut file again', () async {
    final folder = Directory.systemTemp.createTempSync('bangumi_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    File('${folder.path}/bangumi_names.json').writeAsStringSync('[{"zh":"');
    var asked = 0;
    final net = ServiceNet(
      client: MockClient((_) async {
        asked++;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'items': [
                {
                  'title': 'Frieren',
                  'titleTranslate': {
                    'zh-Hans': ['葬送的芙莉莲'],
                  },
                },
              ],
            }),
          ),
          200,
        );
      }),
    );
    Future<AnimeNames?> find() => BangumiData(
      net,
      directory: () async => folder,
    ).find(names: const ['Frieren'], season: 1);
    final found = await Future.wait([find(), find(), find()]);
    expect(found.map((f) => f?.chinese).toSet(), {'葬送的芙莉莲'});
    expect(asked, 1);
  });

  test('a comment on screen keeps its lane when more arrive', () {
    final placer = DanmakuPlacer(
      width: 400,
      lanes: 3,
      scrollSecs: 10,
      most: 0,
      widthOf: (_) => 100,
    )..add(const [Danmaku(10, 'a'), Danmaku(11, 'b')]);
    final before = [for (final p in placer.placed) (p.comment.text, p.lane)];
    placer.add(const [Danmaku(9, 'earlier'), Danmaku(10, 'a')]);
    final after = {for (final p in placer.placed) p.comment.text: p.lane};
    for (final (text, lane) in before) {
      expect(after[text], lane);
    }
    expect(placer.placed.first.comment.text, 'earlier');
    expect(after['earlier'], isNot(after['a']));
    expect(placer.placed, hasLength(3));
  });
}
