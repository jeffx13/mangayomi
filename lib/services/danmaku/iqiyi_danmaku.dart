import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/services/danmaku/bilibili_danmaku.dart'
    show unescapeXml;
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/danmaku/iqiyi_index.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/show_issue.dart';
import 'package:mangayomi/services/show_kind.dart';

const _partSeconds = 300;

String _tag(String block, String tag) {
  final a = block.indexOf('<$tag>');
  if (a < 0) return '';
  final b = block.indexOf('</$tag>', a);
  return b < 0 ? '' : unescapeXml(block.substring(a + tag.length + 2, b));
}

/// The comments of one of iQIYI's zlib XML parts.
List<Danmaku> iqiyiComments(String xml) => [
  for (final block in xml.split('<bulletInfo>').skip(1))
    Danmaku(
      (int.tryParse(_tag(block, 'showTime')) ?? 0).toDouble(),
      _tag(block, 'content'),
      color: int.tryParse(_tag(block, 'color'), radix: 16) ?? 0xFFFFFF,
    ),
];

class IqiyiDanmaku extends DanmakuPlatform {
  IqiyiDanmaku(super.net, this._index);

  final IqiyiIndex _index;

  @override
  DanmakuSite get site => DanmakuSite.iqiyi;

  @override
  List<String> get hosts => const ['mesh.if.iqiyi.com', 'cmts.iqiyi.com'];

  @override
  Future<List<DanmakuShow>> search(String name) => _index.find(name, site);

  @override
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  }) async {
    final day = issue?.fullDay;
    bool holds(List<DanmakuEpisode> list) => day != null
        ? list.any((e) => e.day == day)
        : around == null || list.any((e) => e.number == around);
    var list = show.listed ?? const <DanmakuEpisode>[];
    if (list.isNotEmpty && holds(list)) return list;
    if (show.isA == ShowKind.variety) {
      final all = await _issues(show, day);
      return all.isEmpty ? list : all;
    }
    // Remembered, or from before the episode was out.
    if (show.listed == null) {
      final fresh = (await search(show.title)).where((s) => s.id == show.id);
      list = fresh.firstOrNull?.listed ?? list;
    }
    return list;
  }

  /// The issues of the year of [day]: the search names the latest alone.
  Future<List<DanmakuEpisode>> _issues(DanmakuShow show, DateTime? day) async {
    final year = day?.year ?? show.year ?? DateTime.now().year;
    final j = await net.json(
      Uri.https('pcw-api.iqiyi.com', '/album/source/svlistinfo', {
        'cid': '6',
        'sourceid': show.id,
        // A season can go on into the next year.
        'timelist': day == null ? '$year,${year + 1}' : '$year',
      }),
      headers: const {'Referer': 'https://www.iqiyi.com/'},
    );
    return [
      if (j['data'] case final Map years)
        for (final year in years.values)
          for (final v in year as List? ?? const [])
            DanmakuEpisode(
              id: '${v['tvId']}',
              title: '${v['shortTitle'] ?? v['subtitle'] ?? v['name']}',
              day: dayIn(v['period']),
              seconds: clockSeconds('${v['duration']}'),
            ),
    ];
  }

  @override
  Future<DanmakuEpisode> framed(
    DanmakuShow show,
    DanmakuEpisode episode,
  ) async {
    final j = await net.json(
      Uri.parse('https://pcw-api.iqiyi.com/video/video/baseinfo/${episode.id}'),
      headers: const {'Referer': 'https://www.iqiyi.com/'},
    );
    // -1 where it has none.
    int at(String key) => switch (j['data']?[key]) {
      final int second when second > 0 => second,
      _ => 0,
    };
    return episode.timed(begins: at('startTime'), ends: at('endTime'));
  }

  @override
  Future<List<DanmakuPart>> parts(
    DanmakuShow show,
    DanmakuEpisode episode,
    int seconds,
  ) async {
    final path = '0000${episode.id}';
    final dir =
        '${path.substring(path.length - 4, path.length - 2)}/'
        '${path.substring(path.length - 2)}';
    return [
      for (var i = 0; i * _partSeconds < seconds; i++)
        DanmakuPart(i * _partSeconds, (i + 1) * _partSeconds, () async {
          final answer = await net.send(
            Uri.parse(
              'https://cmts.iqiyi.com/bullet/$dir/'
              '${episode.id}_${_partSeconds}_${i + 1}.z',
            ),
          );
          if (answer.statusCode == 404) return const [];
          if (answer.statusCode != 200) {
            throw ServiceFailure(
              ServiceTrouble.refused,
              'HTTP ${answer.statusCode}',
            );
          }
          return iqiyiComments(
            utf8.decode(zlib.decode(answer.bodyBytes), allowMalformed: true),
          );
        }),
    ];
  }
}
