import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_text.dart';

/// Jimaku: Japanese subtitles of anime and drama, with a key of one's own.
class JimakuSource extends SubtitleSource {
  JimakuSource(this.net, this.key);
  final ServiceNet net;
  final String key;

  @override
  SubtitleSourceId get id => SubtitleSourceId.jimaku;

  Future<List> _list(String path, Map<String, String> query) async =>
      await net.json(
        Uri.https('jimaku.cc', '/api$path', query),
        // It takes the key bare.
        headers: {'Authorization': key},
      ) as List;

  @override
  Future<List<SubtitleHit>> find(SubtitleAsk ask) async {
    if (!ask.wants('ja')) return const [];
    final q = ask.episode;
    var entries = <Map>[];
    // By AniList id, else by name, anime first.
    if (q.aniListId case final aniList?) {
      entries = (await _list('/entries/search', {
        'anilist_id': '$aniList',
      })).cast<Map>().take(2).toList();
    }
    final names = entries.isEmpty ? (await ask.ids).names : const <String>[];
    for (final anime in const ['true', 'false']) {
      for (final name in names) {
        if (entries.isNotEmpty) break;
        final found = await _list('/entries/search', {
          'anime': anime,
          'query': name,
        });
        entries = found
            .cast<Map>()
            .where(
              (e) => ['name', 'english_name', 'japanese_name'].any((k) {
                final (season, bare) = seasonIn('${e[k]}');
                return squashed(bare) == squashed(name) &&
                    (season ?? 1) == q.season;
              }),
            )
            .take(2)
            .toList();
      }
    }
    final lists = await Future.wait([
      for (final entry in entries)
        _list('/entries/${entry['id']}/files', {
          if (!q.film && q.episode != null) 'episode': '${q.episode}',
        }),
    ]);
    return [
      for (final files in lists)
        for (final f in files)
          if (subtitleFileName.hasMatch('${f['name']}'))
            SubtitleHit(
              source: id,
              language: 'ja',
              name: '${f['name']}',
              url: Uri.parse('${f['url']}'),
            ),
    ];
  }
}
