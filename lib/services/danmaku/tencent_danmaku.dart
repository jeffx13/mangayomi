import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/danmaku/iqiyi_index.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/show_issue.dart';

const _rpc = 'https://pbaccess.video.qq.com/trpc';
const _site = {'Origin': 'https://v.qq.com', 'Referer': 'https://v.qq.com/'};

class TencentDanmaku extends DanmakuPlatform {
  TencentDanmaku(super.net, this._index);

  final IqiyiIndex _index;

  @override
  DanmakuSite get site => DanmakuSite.tencent;

  @override
  List<String> get hosts => const ['pbaccess.video.qq.com', 'dm.video.qq.com'];

  Future<dynamic> _post(String path, Object body) async {
    final j = await net.json(
      Uri.parse('$_rpc.$path'),
      method: 'POST',
      headers: _site,
      body: body,
    );
    if (j['ret'] != 0) {
      throw ServiceFailure(ServiceTrouble.refused, 'ret ${j['ret']}');
    }
    return j;
  }

  /// Rows that lead to another site's player have ids of another form.
  static final _ownId = RegExp(r'^(?!sdp)[0-9a-z]{14,}$');

  @override
  Future<List<DanmakuShow>> search(String name) async {
    final j = await _post(
      'videosearch.mobile_search.MultiTerminalSearch/MbSearch?vplatform=2',
      {
        'version': '25071701',
        'clientType': 1,
        'query': name,
        'pagenum': 0,
        'pagesize': 30,
        'extraInfo': {},
      },
    );
    final data = j['data'];
    final boxes = data['areaBoxList'] as List? ?? const [];
    // What it found is in the list, or in a box of its own; the other boxes
    // hold what is like it, though they come first.
    bool isFound(dynamic box) => '${box['boxId']}' == 'MainNeed';
    return [
      for (final item in [
        for (final box in boxes.where(isFound))
          ...box['itemList'] as List? ?? const [],
        ...data['normalList']?['itemList'] as List? ?? const [],
        for (final box in boxes.whereNot(isFound))
          ...box['itemList'] as List? ?? const [],
      ])
        if (item['videoInfo'] case final Map v)
          if (_ownId.hasMatch('${item['doc']['id']}'))
            DanmakuShow(
              site: site,
              id: '${item['doc']['id']}',
              title: plainText('${v['title']}'),
              kind: '${v['typeName'] ?? ''}',
              year: switch (v['year']) {
                final int year when year > 0 => year,
                _ => null,
              },
              episodeCount: v['subjectDoc']?['videoNum'] as int?,
              cover: '${v['imgUrl'] ?? ''}',
            ),
    ];
  }

  /// Its own search leaves out what it does not play in the viewer's country.
  @override
  Future<List<DanmakuShow>> searchBeside(String name) =>
      _index.find(name, site);

  @override
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  }) async {
    if (around == null) return _all(show.id, issue);
    final from = (around - 1) ~/ 30 * 30 + 1;
    var (:tabs, :list, chapters: _) = await _page(
      show.id,
      'cid=${show.id}&detail_page_type=1&episode_begin=$from'
      '&episode_end=${from + 29}&episode_step=30&page_num=${from ~/ 30}'
      '&page_size=30&req_from=web_vsite&id_type=1',
    );
    // The numbers may count on from another season: the tab holding the place.
    final at = (around - 1) ~/ 30;
    if (!list.any((e) => e.number == around) && at < tabs.length) {
      list = (await _page(show.id, '${tabs[at]['page_context']}')).list;
    }
    return list;
  }

  /// A film, or a show's issues; of a show of many years those around the day
  /// of [issue], and what comes beside them where that is asked for.
  Future<List<DanmakuEpisode>> _all(String cid, ShowIssue? issue) async {
    final first = await _page(cid, '', size: '100');
    final kind = issue?.kind ?? '';
    final chapters = kind.isEmpty ? const <String, String>{} : first.chapters;
    final called = {
      for (final MapEntry(key: name, :value) in chapters.entries)
        if (kind.contains(name) || name.contains(kind)) name: value,
    };
    final lists = await Future.wait([
      _issues(cid, first.tabs, first.list, issue?.fullDay),
      for (final MapEntry(key: name, :value)
          in (called.isEmpty ? chapters : called).entries)
        _page(cid, value, chapter: name).then((page) => page.list),
    ]);
    final ids = <String>{};
    return [
      for (final list in lists)
        for (final e in list)
          if (ids.add(e.id)) e,
    ];
  }

  Future<List<DanmakuEpisode>> _issues(
    String cid,
    List tabs,
    List<DanmakuEpisode> first,
    DateTime? day,
  ) async {
    final rest = [
      for (final tab in tabs)
        if (tab['selected'] != true) '${tab['page_context']}',
    ];
    if (rest.length <= 5 || day == null) {
      final more = await Future.wait([
        for (final context in rest) _page(cid, context),
      ]);
      return [...first, for (final page in more) ...page.list];
    }
    List<DateTime> daysOf(List<DanmakuEpisode> list) => [
      for (final e in list) ?e.day,
    ];
    final days = daysOf(first);
    if (days.isEmpty) return first;
    final rising = !days.first.isAfter(days.last);
    var list = first, low = 0, high = rest.length - 1;
    // In the order of their days: the tab that holds the day is closed in on.
    for (;;) {
      final days = daysOf(list)..sort();
      if (days.isEmpty || low > high) return list;
      if (!day.isBefore(days.first) && !day.isAfter(days.last)) return list;
      final middle = (low + high) ~/ 2;
      list = (await _page(cid, rest[middle])).list;
      final there = daysOf(list)..sort();
      if (there.isEmpty) return list;
      if (day.isBefore(there.first) == rising) {
        high = middle - 1;
      } else {
        low = middle + 1;
      }
    }
  }

  /// One page of a show's list, where the others are and its [chapters] by
  /// their names: 纯享, 陪看 and the like, each a list of its own.
  Future<({List tabs, List<DanmakuEpisode> list, Map<String, String> chapters})>
  _page(
    String cid,
    String context, {
    String size = '',
    String chapter = '',
  }) async {
    final j = await _post(
      'universal_backend_service.page_server_rpc.PageServer/GetPageData'
      '?video_appid=3000010&vversion_name=8.2.96&vversion_platform=2',
      {
        'has_cache': 1,
        'page_params': {
          'req_from': 'web_vsite',
          'page_id': 'vsite_episode_list',
          'page_type': 'detail_operation',
          'id_type': '1',
          'page_size': size,
          'cid': cid,
          'vid': '',
          'lid': '',
          'page_num': '',
          'page_context': context,
          'detail_page_type': '1',
        },
      },
    );
    var tabs = [];
    final list = <DanmakuEpisode>[];
    final chapters = <String, String>{};
    for (final m in j['data']?['module_list_datas'] as List? ?? const []) {
      for (final d in m['module_datas'] as List? ?? const []) {
        final t = d['module_params']?['tabs'];
        if (t is String && t.isNotEmpty) tabs = jsonDecode(t) as List;
        for (final item
            in d['item_data_lists']?['item_datas'] as List? ?? const []) {
          final p = item['item_params'];
          if (p == null || p['is_trailer'] == '1') continue;
          var label = '${p['title'] ?? ''}';
          if (p['vid'] == null) {
            if ('${item['item_type']}' == '60' && label != '正片') {
              chapters[label] = '${p['page_context']}';
            }
            continue;
          }
          // 第10期 there is the tenth of its own kind.
          if (!label.contains(chapter)) label = '$chapter $label';
          final number = numberIn(label) ?? numberIn('${p['play_title']}');
          final about = '${p['video_subtitle'] ?? ''}';
          list.add(
            DanmakuEpisode(
              number: number,
              id: '${p['vid']}',
              title: number != null && about.isNotEmpty ? about : label,
              day: dayIn(p['publish_date']),
              seconds: int.tryParse('${p['duration']}') ?? 0,
            ),
          );
        }
      }
    }
    return (tabs: tabs, list: list, chapters: chapters);
  }

  @override
  Future<DanmakuEpisode> framed(
    DanmakuShow show,
    DanmakuEpisode episode,
  ) async {
    final text = await net.text(
      Uri.parse(
        'https://union.video.qq.com/fcgi-bin/data?otype=json&tid=682'
        '&appid=20001238&appkey=6c03bbe9658448a4&union_platform=1'
        '&idlist=${episode.id}',
      ),
    );
    // QZOutputJson={…};
    final j = jsonDecode(
      text.substring(text.indexOf('{'), text.lastIndexOf('}') + 1),
    );
    final fields = (j['results'] as List?)?.firstOrNull?['fields'];
    final head = int.tryParse('${fields?['head_time']}') ?? 0;
    // Counted from the end, and 1 where it has none.
    final tail = int.tryParse('${fields?['tail_time']}') ?? 0;
    return episode.timed(
      begins: head > 1 ? head : 0,
      ends: tail > 1 ? episode.seconds - tail : 0,
    );
  }

  @override
  Future<List<DanmakuPart>> parts(
    DanmakuShow show,
    DanmakuEpisode episode,
    int seconds,
  ) async {
    final j = await net.json(
      Uri.parse('https://dm.video.qq.com/barrage/base/${episode.id}'),
    );
    final names = <int, String>{
      for (final s in (j['segment_index'] as Map? ?? const {}).entries)
        int.parse('${s.key}'): '${s.value['segment_name']}',
    };
    final starts = names.keys.toList()..sort();
    // Four of the index's 30 s windows in one request, which the CDN serves.
    return [
      for (var i = 0; i < starts.length; i += 4)
        _part(episode.id, [
          for (final start in starts.skip(i).take(4)) names[start]!,
        ]),
    ];
  }

  DanmakuPart _part(String vid, List<String> names) {
    final first = names.first.split('/'), last = names.last.split('/');
    final wide = '${first.take(first.length - 1).join('/')}/${last.last}';
    final from = int.parse(first[first.length - 2]) ~/ 1000;
    final to = int.parse(last.last) ~/ 1000;
    return DanmakuPart(from, to, () async {
      final one = await _window(vid, wide);
      if (one != null) return one;
      final each = await Future.wait([for (final n in names) _window(vid, n)]);
      return [for (final list in each) ...?list];
    });
  }

  Future<List<Danmaku>?> _window(String vid, String name) async {
    final answer = await net.send(
      Uri.parse('https://dm.video.qq.com/barrage/segment/$vid/$name'),
    );
    if (answer.statusCode == 404) return null;
    if (answer.statusCode != 200) {
      throw ServiceFailure(ServiceTrouble.refused, 'HTTP ${answer.statusCode}');
    }
    final j = jsonDecode(utf8.decode(answer.bodyBytes, allowMalformed: true));
    return [
      for (final c in j['barrage_list'] as List? ?? const [])
        Danmaku(
          (int.tryParse('${c['time_offset']}') ?? 0) / 1000,
          '${c['content']}',
        ),
    ];
  }
}
