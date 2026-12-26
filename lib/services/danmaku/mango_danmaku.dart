import 'package:collection/collection.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/danmaku/iqiyi_index.dart';
import 'package:mangayomi/services/show_issue.dart';

class MangoDanmaku extends DanmakuPlatform {
  MangoDanmaku(super.net, this._index);

  final IqiyiIndex _index;

  @override
  DanmakuSite get site => DanmakuSite.mango;

  @override
  List<String> get hosts => const [
    'mobileso.bz.mgtv.com',
    'pcweb.api.mgtv.com',
    'galaxy.bz.mgtv.com',
  ];

  @override
  Future<List<DanmakuShow>> search(String name) async {
    final j = await net.json(
      Uri.parse(
        'https://mobileso.bz.mgtv.com/aphone/search/rebirth/v2'
        '?q=${Uri.encodeQueryComponent(name)}&_support=10100001&device=x'
        '&osVersion=16&appVersion=9.3.3&did=0&mac=0&seqId=0&ticket='
        '&userId=0&osType=android&type=10&abroad=0',
      ),
    );
    return [
      for (final c in j['data']?['contents'] as List? ?? const [])
        for (final d in [
          if ('${c['type']}'.startsWith('mediaRebirth'))
            ...?(c['data'] as List?)
          // The show's other seasons.
          else if (c['type'] == 'clipMerge')
            for (final more in c['data'] as List? ?? const [])
              ...?(more['dataList'] as List?),
        ])
          if ('${d['clipId'] ?? ''}' case final id when id.isNotEmpty)
            DanmakuShow(
              site: site,
              id: id,
              title: plainText('${d['title'] ?? d['hlTitle'] ?? ''}'),
              // 综艺/2026/内地/…
              kind: '${d['info'] ?? ''}'.split('/').first,
              year: int.tryParse(
                RegExp(r'(19|20)\d\d').stringMatch('${d['info']}') ?? '',
              ),
              cover: '${d['img'] ?? ''}',
            ),
    ];
  }

  /// Its own search leaves out what it does not play in the viewer's country.
  @override
  Future<List<DanmakuShow>> searchBeside(String name) =>
      _index.find(name, site);

  Future<(int, List)> _page(String show, int page) async {
    final j = await net.json(
      Uri.parse(
        'https://pcweb.api.mgtv.com/episode/list?collection_id=$show'
        '&page=$page&size=50&_support=10000000',
      ),
    );
    final data = j['data'];
    return (
      (data?['total_page'] as num?)?.toInt() ?? 0,
      data?['list'] as List? ?? const [],
    );
  }

  @override
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  }) async {
    final first = around == null ? 1 : (around - 1) ~/ 50 + 1;
    final (pages, rows) = await _page(show.id, first);
    final list = _listed(show, rows);
    if (around != null &&
        (list.any((e) => e.number == around) || first == 1 && pages < 2)) {
      return list;
    }
    // An issue can stand on any page; so can an episode among previews.
    final others = await Future.wait([
      for (var page = 1; page <= pages; page++)
        if (page != first) _page(show.id, page),
    ]);
    return _listed(show, [...rows, for (final (_, more) in others) ...more]);
  }

  List<DanmakuEpisode> _listed(DanmakuShow show, List rows) {
    final list = <DanmakuEpisode>[];
    final byNumber = <int, int>{};
    for (final e in rows) {
      final day = dayIn(e['t4']);
      final seconds = clockSeconds('${e['time']}');
      // The day it came out stands where an episode says 第3集, and its number
      // is but its place.
      final number = day == null ? int.tryParse('${e['t1']}') : null;
      final episode = DanmakuEpisode(
        number: number,
        id: '${e['video_id']}',
        title: number != null
            ? '${e['t2'] ?? ''}'
            : ShowIssue.withoutShow('${e['t3'] ?? e['t2']}', show.title),
        day: day,
        seconds: seconds,
      );
      // A preview has its episode's number and a minute or two.
      if (byNumber[number] case final at? when number != null) {
        if (seconds > list[at].seconds) list[at] = episode;
        continue;
      }
      if (number != null) byNumber[number] = list.length;
      list.add(episode);
    }
    return list;
  }

  /// Where its opening is over and its ending starts, among the points that
  /// name its scenes.
  @override
  Future<DanmakuEpisode> framed(
    DanmakuShow show,
    DanmakuEpisode episode,
  ) async {
    final j = await net.json(
      Uri.parse(
        'https://mobile-stream.api.mgtv.com/v1/video/source'
        '?videoId=${episode.id}&clipId=${show.id}&appVersion=9.3.3'
        '&osType=android&did=0&_support=10100001',
      ),
    );
    int at(int type) => switch ((j['data']?['point'] as List? ?? const [])
        .firstWhereOrNull((point) => point['pointType'] == type)) {
      {'pointStart': final int second} => second,
      _ => 0,
    };
    return episode.timed(begins: at(1), ends: at(2));
  }

  @override
  Future<List<DanmakuPart>> parts(
    DanmakuShow show,
    DanmakuEpisode episode,
    int seconds,
  ) async => [
    for (var i = 0; i * 60 < seconds; i++)
      DanmakuPart(i * 60, (i + 1) * 60, () async {
        final j = await net.json(
          Uri.parse(
            'https://galaxy.bz.mgtv.com/rdbarrage?version=2.0.0'
            '&cid=${show.id}&vid=${episode.id}&time=${i * 60000}',
          ),
        );
        return [
          for (final c in j['data']?['items'] as List? ?? const [])
            Danmaku((c['time'] as num) / 1000, '${c['content']}'),
        ];
      }),
  ];
}
