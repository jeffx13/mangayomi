import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_text.dart';

/// assrt.net (字幕服务由assrt.net提供), with a token of one's own.
class AssrtSource extends SubtitleSource {
  AssrtSource(this.net, this.key);
  final ServiceNet net;
  final String key;

  @override
  SubtitleSourceId get id => SubtitleSourceId.assrt;

  Future<Map> _call(String path, Map<String, String> query) async {
    final j = await net.json(
      Uri.https('api.assrt.net', '/v1/$path', query),
      headers: {'Authorization': 'Bearer $key'},
    ) as Map;
    if (j['status'] == 0) return j;
    final said = '${j['errmsg'] ?? j['status']}';
    throw ServiceFailure(
      said.contains('token')
          ? ServiceTrouble.keyRefused
          : said.contains('quota') || said.contains('limit')
          ? ServiceTrouble.limit
          : ServiceTrouble.refused,
      said,
    );
  }

  @override
  Future<List<SubtitleHit>> find(SubtitleAsk ask) async {
    final q = ask.episode;
    final name = (await ask.ids).chinese ?? q.title;
    final number = q.episode;
    final found = await _call('sub/search', {
      'q': q.film || number == null
          ? name
          : '$name S${'${q.season}'.padLeft(2, '0')}'
                'E${'$number'.padLeft(2, '0')}',
      'cnt': '8',
    });
    // It takes 20 requests a minute: only the first three hits are opened.
    final hits = ((found['sub']?['subs'] as List?) ?? const []).take(3);
    final details = await Future.wait([
      for (final hit in hits) _call('sub/detail', {'id': '${hit['id']}'}),
    ]);
    return [
      for (final detail in details)
        for (final sub in (detail['sub']?['subs'] as List?) ?? const [])
          for (final f in (sub['filelist'] as List?) ?? const [])
            if (subtitleFileName.hasMatch('${f['f']}'))
              SubtitleHit(
                source: id,
                language: languageOfLabel(
                  '',
                  '${f['f']} ${sub['lang']?['desc']}',
                ),
                name: '${f['f']}',
                url: Uri.parse('${f['url']}'),
                downloads: sub['down_count'] as int?,
              ),
    ];
  }
}
