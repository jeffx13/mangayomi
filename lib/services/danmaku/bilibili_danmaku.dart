import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/show_issue.dart';

const _api = 'https://api.bilibili.com';
const _partSeconds = 360;

/// The fields of a protobuf message, numbers as int and the rest as bytes.
Iterable<(int, Object)> protobufFields(List<int> bytes) sync* {
  var i = 0;
  int varint() {
    var n = 0, shift = 0;
    while (true) {
      final c = bytes[i++];
      n |= (c & 127) << shift;
      shift += 7;
      if (c < 128) return n;
    }
  }

  while (i < bytes.length) {
    final key = varint(), wire = key & 7;
    if (wire == 0) {
      yield (key >> 3, varint());
    } else {
      final length = switch (wire) {
        2 => varint(),
        5 => 4,
        _ => 8,
      };
      yield (key >> 3, bytes.sublist(i, i + length));
      i += length;
    }
  }
}

/// The comments of one of Bilibili's protobuf parts.
List<Danmaku> bilibiliComments(List<int> bytes) => [
  for (final (field, value) in protobufFields(bytes))
    if (field == 1)
      if ({for (final (k, v) in protobufFields(value as List<int>)) k: v}
          case final f when f[7] is List<int>)
        Danmaku(
          ((f[2] as int?) ?? 0) / 1000,
          utf8.decode(f[7] as List<int>, allowMalformed: true),
          mode: (f[3] as int?) ?? 1,
          color: (f[5] as int?) ?? 0xFFFFFF,
          weight: (f[9] as int?) == 0 ? null : f[9] as int?,
        ),
];

/// The older XML list, asked where the parts are refused.
List<Danmaku> bilibiliXml(String xml) => [
  for (final m in RegExp('<d p="([^"]*)">([^<]*)</d>').allMatches(xml))
    if (m[1]!.split(',') case final p when p.length > 3)
      Danmaku(
        double.tryParse(p[0]) ?? 0,
        unescapeXml(m[2]!),
        mode: int.tryParse(p[1]) ?? 1,
        color: int.tryParse(p[3]) ?? 0xFFFFFF,
      ),
];

String unescapeXml(String text) => text.replaceAllMapped(
  RegExp(r'&(#x?[0-9a-fA-F]+|amp|lt|gt|quot|apos);'),
  (m) {
    final e = m[1]!;
    if (e[0] != '#') {
      return const {
        'amp': '&',
        'lt': '<',
        'gt': '>',
        'quot': '"',
        'apos': "'",
      }[e]!;
    }
    final code = e[1] == 'x'
        ? int.tryParse(e.substring(2), radix: 16)
        : int.tryParse(e.substring(1));
    return code == null || code > 0x10FFFF ? '' : String.fromCharCode(code);
  },
);

class BilibiliDanmaku extends DanmakuPlatform {
  BilibiliDanmaku(super.net);

  @override
  DanmakuSite get site => DanmakuSite.bilibili;

  @override
  List<String> get hosts => const ['api.bilibili.com'];

  /// The id Bilibili hands any visitor: a search without one is refused.
  Future<Map<String, String>>? _visitor;
  Future<Map<String, String>> _headers() => _visitor ??= net
      .json(Uri.parse('$_api/x/frontend/finger/spi'))
      .then<Map<String, String>>(
        (j) => {
          'Cookie': 'buvid3=${j['data']['b_3']}',
          'Referer': 'https://www.bilibili.com/',
        },
        onError: (Object e, StackTrace stack) {
          _visitor = null;
          Error.throwWithStackTrace(ServiceFailure.of(e), stack);
        },
      );

  Future<dynamic> _json(String path) async {
    final j = await net.json(
      Uri.parse('$_api$path'),
      headers: await _headers(),
    );
    final code = j['code'];
    if (code != null && code != 0) {
      throw ServiceFailure(ServiceTrouble.refused, '$code ${j['message']}');
    }
    return j;
  }

  @override
  Future<List<DanmakuShow>> search(String name) async {
    final found = await Future.wait([
      for (final type in ['media_bangumi', 'media_ft'])
        _json(
          '/x/web-interface/search/type?search_type=$type'
          '&keyword=${Uri.encodeQueryComponent(name)}',
        ),
    ]);
    return [
      for (final j in found)
        for (final r in j['data']?['result'] as List? ?? const [])
          DanmakuShow(
            site: site,
            id: '${r['season_id']}',
            title: plainText('${r['title']}'),
            kind: '${r['season_type_name'] ?? ''}',
            year: switch (r['pubtime']) {
              final int time when time > 0 =>
                DateTime.fromMillisecondsSinceEpoch(time * 1000).year,
              _ => null,
            },
            episodeCount: (r['eps'] as List?)?.length,
            cover: '${r['cover'] ?? ''}',
          ),
    ];
  }

  /// The show Bilibili lists as [mediaId], which a search from abroad may not
  /// find by name.
  Future<DanmakuShow?> byMediaId(String mediaId) async {
    final j = await _json('/pgc/review/user?media_id=$mediaId');
    final media = j['result']?['media'];
    if (media == null) return null;
    return DanmakuShow(
      site: site,
      id: '${media['season_id']}',
      title: '${media['title']}',
    );
  }

  @override
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  }) async {
    if (around == null) return _all(show.id);
    final j = await _json('/pgc/web/season/section?season_id=${show.id}');
    return [
      for (final e
          in j['result']?['main_section']?['episodes'] as List? ?? const [])
        if (e['badge'] != '预告')
          if (_number('${e['title']}') case final number?)
            DanmakuEpisode(
              number: number,
              id: '${e['cid']}',
              title: '${e['long_title'] ?? ''}',
              data: {'aid': e['aid']},
            ),
    ];
  }

  /// 20231230 is a day.
  static int? _number(String title) => switch (int.tryParse(title)) {
    final n? when n < 10000 => n,
    _ => null,
  };

  /// The larger answer, which says each video's length and day.
  Future<List<DanmakuEpisode>> _all(String season) async {
    final j = await _json('/pgc/view/web/season?season_id=$season');
    return [
      for (final e in j['result']?['episodes'] as List? ?? const [])
        if (e['badge'] != '预告')
          if (['${e['title'] ?? ''}'.trim(), '${e['long_title'] ?? ''}'.trim()]
              case [final title, final about])
            DanmakuEpisode(
              number: e['section_type'] == 0 ? _number(title) : null,
              id: '${e['cid']}',
              title: [
                if (_number(title) == null || about.isEmpty) title,
                if (about.isNotEmpty) about,
              ].join('：'),
              day: e['pub_time'] is int
                  ? ShowIssue.dayOf((e['pub_time'] as int) * 1000)
                  : null,
              seconds: ((e['duration'] ?? 0) as num) ~/ 1000,
              begins: (e['skip']?['op']?['end'] as num? ?? 0).toInt(),
              ends: (e['skip']?['ed']?['start'] as num? ?? 0).toInt(),
              data: {'aid': e['aid']},
            ),
    ];
  }

  /// The visitor's cookie goes with the comments too.
  Future<List<Danmaku>> _part(String cid, Object? aid, int index) async {
    final answer = await net.send(
      Uri.parse(
        '$_api/x/v2/dm/web/seg.so?type=1&oid=$cid&pid=$aid'
        '&segment_index=$index',
      ),
      headers: await _headers(),
    );
    if (answer.statusCode == 304) return const [];
    final bytes = answer.bodyBytes;
    // A refusal is JSON, a part is protobuf.
    if (answer.statusCode != 200 || bytes.isNotEmpty && bytes.first == 0x7B) {
      throw ServiceFailure(
        ServiceTrouble.refused,
        'HTTP ${answer.statusCode} '
        '${utf8.decode(bytes.take(90).toList(), allowMalformed: true)}',
      );
    }
    return bilibiliComments(bytes);
  }

  Future<List<Danmaku>> _whole(String cid) async {
    var bytes = await net.bytes(
      Uri.parse('$_api/x/v1/dm/list.so?oid=$cid'),
      headers: await _headers(),
    );
    // Sent as raw deflate, which not every client takes off.
    if (bytes.isNotEmpty && bytes.first != 0x3C) {
      bytes = ZLibDecoder(raw: true).convert(bytes);
    }
    return bilibiliXml(utf8.decode(bytes, allowMalformed: true));
  }

  @override
  Future<List<DanmakuPart>> parts(
    DanmakuShow show,
    DanmakuEpisode episode,
    int seconds,
  ) async {
    Future<List<Danmaku>>? whole;
    return [
      for (var i = 0; i * _partSeconds < seconds; i++)
        DanmakuPart(i * _partSeconds, (i + 1) * _partSeconds, () async {
          try {
            return await _part(episode.id, episode.data['aid'], i + 1);
          } on ServiceFailure catch (refused) {
            if (refused.trouble != ServiceTrouble.refused) rethrow;
            final all = await (whole ??= _whole(episode.id));
            if (all.isEmpty) rethrow;
            return [
              for (final d in all)
                if (d.time >= i * _partSeconds &&
                    d.time < (i + 1) * _partSeconds)
                  d,
            ];
          }
        }),
    ];
  }

  /// Asked for apart, as the list of a season doesn't say it.
  @override
  Future<DanmakuEpisode> measured(DanmakuEpisode episode) async {
    if (episode.seconds > 0) return episode;
    final j = await _json('/x/player/pagelist?aid=${episode.data['aid']}');
    for (final page in j['data'] as List? ?? const []) {
      if ('${page['cid']}' == episode.id) {
        return episode.timed(seconds: page['duration'] as int);
      }
    }
    return episode;
  }

  @override
  Future<DanmakuEpisode> framed(
    DanmakuShow show,
    DanmakuEpisode episode,
  ) async {
    final all = await _all(show.id);
    final same = all.where((e) => e.id == episode.id).firstOrNull;
    return episode.timed(begins: same?.begins, ends: same?.ends);
  }
}
