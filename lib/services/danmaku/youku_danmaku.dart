import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/show_issue.dart';

// The public app key and signing strings of Youku's web player.
const _appKey = '24679788';
const _client = 'client_id=53e6cc67237fc59a&package=com.huawei.hwvplayer.youku';
const _salt = 'MkmC9SoIw6xCkSKHhJ7b5D2r51kBiREr';

String _md5(String text) => md5.convert(utf8.encode(text)).toString();

typedef _Visitor = ({String cna, String token, String cookie});

class YoukuDanmaku extends DanmakuPlatform {
  YoukuDanmaku(super.net);

  @override
  DanmakuSite get site => DanmakuSite.youku;

  @override
  List<String> get hosts => const [
    'search.youku.com',
    'openapi.youku.com',
    'acs.youku.com',
    'log.mmstat.com',
  ];

  /// The two anonymous values Youku's own player fetches before its comments.
  Future<_Visitor>? _visitor;
  Future<_Visitor> _visit() => _visitor ??= () async {
    final answers = await Future.wait([
      net.send(Uri.parse('https://log.mmstat.com/eg.js')),
      net.send(
        Uri.parse(
          'https://acs.youku.com/h5/mtop.com.youku.aplatform.weakget/1.0/'
          '?jsv=2.5.1&appKey=$_appKey',
        ),
      ),
    ]);
    final cna = (answers[0].headers['etag'] ?? '').replaceAll('"', '');
    final cookies = {
      for (final m in RegExp(
        '(_m_h5_tk(?:_enc)?)=([^;,]+)',
      ).allMatches(answers[1].headers['set-cookie'] ?? ''))
        m[1]!: m[2]!,
    };
    final token = cookies['_m_h5_tk'];
    if (token == null) {
      throw const ServiceFailure(ServiceTrouble.refused, 'no visitor token');
    }
    return (
      cna: cna,
      token: token.split('_').first,
      cookie: [
        for (final MapEntry(:key, :value) in cookies.entries) '$key=$value',
      ].join('; '),
    );
  }();

  @override
  Future<List<DanmakuShow>> search(String name) async {
    final j = await net.json(
      Uri.parse(
        'https://search.youku.com/api/search'
        '?keyword=${Uri.encodeQueryComponent(name)}'
        '&userAgent=x&site=1&categories=0&ftype=0&ob=0&pg=1',
      ),
      headers: const {'Referer': 'https://www.youku.com/'},
    );
    return [
      for (final c in j['pageComponentList'] as List? ?? const [])
        // Rows that lead to another site's player are not Youku's.
        if (c['commonData'] case final Map d
            when d['showId'] != null && d['isYouku'] == 1)
          DanmakuShow(
            site: site,
            id: '${d['showId']}',
            title: plainText('${d['titleDTO']?['displayName'] ?? ''}'),
            kind: '${d['feature'] ?? ''}',
            year: int.tryParse('${d['feature'] ?? ''}'.split(' ').first),
            cover: '${d['posterDTO']?['vThumbUrl'] ?? ''}',
          ),
    ];
  }

  @override
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  }) async {
    // Its comments will need this: fetched beside the list, not after it.
    _visit().ignore();
    if (around == null) return _all(show);
    final page = (around - 1) ~/ 30 + 1;
    final j = await net.json(
      Uri.parse(
        'https://openapi.youku.com/v2/shows/videos.json?$_client'
        '&ext=show&show_id=${show.id}&page=$page&count=30',
      ),
    );
    return [
      for (final v in j['videos'] as List? ?? const [])
        if (int.tryParse('${v['seq']}') case final number?)
          DanmakuEpisode(
            number: number,
            id: '${v['id']}',
            title: '${v['title'] ?? ''}',
            // An issue's stage is its day, and its number but its place.
            day: dayIn(v['stage']),
            seconds: double.tryParse('${v['duration']}')?.round() ?? 0,
          ),
    ];
  }

  /// The list that names a show's issues, all in one.
  Future<List<DanmakuEpisode>> _all(DanmakuShow show) async {
    final j = await net.json(
      Uri.parse(
        'https://search.youku.com/api/search'
        '?appScene=show_episode&showIds=${show.id}',
      ),
      headers: const {'Referer': 'https://www.youku.com/'},
    );
    return [
      for (final v in j['serisesList'] as List? ?? const [])
        if (v['iconCorner']?['tagText'] != '预告')
          DanmakuEpisode(
            number: numberIn('${v['displayName']}'),
            id: '${v['videoId']}',
            title: '${v['displayName'] ?? v['title'] ?? ''}',
            day: dayIn(v['orderStage']) ?? dayIn(v['stripeBottom']),
            seconds: int.tryParse('${v['seconds']}') ?? 0,
          ),
    ];
  }

  @override
  Future<DanmakuEpisode> framed(
    DanmakuShow show,
    DanmakuEpisode episode,
  ) async {
    final j = await net.json(
      Uri.parse(
        'https://openapi.youku.com/v2/videos/show.json?$_client'
        '&ext=dvd&video_id=${episode.id}',
      ),
    );
    final point = j['dvd']?['point'];
    int at(String key) =>
        point is Map ? (int.tryParse('${point[key]}') ?? 0) ~/ 1000 : 0;
    return episode.timed(begins: at('head'), ends: at('tail'));
  }

  @override
  Future<List<DanmakuPart>> parts(
    DanmakuShow show,
    DanmakuEpisode episode,
    int seconds,
  ) async {
    // Again after a refusal.
    final ahead = _visit()..ignore();
    return [
      for (var i = 0; i * 60 < seconds; i++)
        DanmakuPart(i * 60, (i + 1) * 60, () async {
          try {
            return await _minute(episode.id, i, await ahead);
          } on ServiceFailure {
            _visitor = null;
            return _minute(episode.id, i, await _visit());
          }
        }),
    ];
  }

  Future<List<Danmaku>> _minute(String vid, int minute, _Visitor who) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final message = <String, dynamic>{
      'ctime': now,
      'ctype': 10004,
      'cver': 'v1.0',
      'guid': who.cna,
      'mat': minute,
      'mcount': 1,
      'pid': 0,
      'sver': '3.1.0',
      'type': 1,
      'vid': vid,
    };
    final packed = base64.encode(utf8.encode(jsonEncode(message)));
    message['msg'] = packed;
    message['sign'] = _md5('$packed$_salt');
    final data = jsonEncode(message);
    final sign = _md5('${who.token}&$now&$_appKey&$data');
    final j = await net.json(
      Uri.parse(
        'https://acs.youku.com/h5/mopen.youku.danmu.list/1.0/?jsv=2.5.6'
        '&appKey=$_appKey&t=$now&sign=$sign&api=mopen.youku.danmu.list'
        '&v=1.0&type=originaljson&dataType=jsonp&timeout=20000'
        '&jsonpIncPrefix=utility',
      ),
      method: 'POST',
      body: 'data=${Uri.encodeQueryComponent(data)}',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Cookie': who.cookie,
        'Referer': 'https://v.youku.com',
        'Origin': 'https://v.youku.com',
      },
    );
    final result = j['data']?['result'];
    if (result == null) {
      throw ServiceFailure(ServiceTrouble.refused, '${j['ret']}');
    }
    final list = jsonDecode(result as String)['data']?['result'] as List?;
    return [
      for (final c in list ?? const [])
        Danmaku((c['playat'] as num) / 1000, '${c['content']}'),
    ];
  }
}
