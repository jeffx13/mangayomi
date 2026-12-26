import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';

const _host = 'https://api.gestdown.info';

const _words = {
  'en': 'English',
  'zh-Hans': 'Chinese (Simplified)',
  'zh-Hant': 'Chinese (Traditional)',
  'ja': 'Japanese',
  'ko': 'Korean',
  'fr': 'French',
  'de': 'German',
  'es': 'Spanish',
  'it': 'Italian',
  'pt': 'Portuguese',
};

/// Addic7ed and SuperSubtitles through Gestdown: series, by name; no key.
class GestdownSource extends SubtitleSource {
  GestdownSource(this.net);
  final ServiceNet net;

  @override
  SubtitleSourceId get id => SubtitleSourceId.gestdown;

  /// Null for what it doesn't have, which it answers with 404.
  Future<dynamic> _json(String path) =>
      net.json(Uri.parse('$_host$path'), absent: const {400, 404});

  @override
  Future<List<SubtitleHit>> find(SubtitleAsk ask) async {
    final q = ask.episode;
    if (q.film || q.episode == null) return const [];
    Map? show;
    for (final name in (await ask.ids).names) {
      final j = await _json('/shows/search/${Uri.encodeComponent(name)}');
      show = (j?['shows'] as List?)
          ?.cast<Map>()
          .where((s) => squashed('${s['name']}') == squashed(name))
          .firstOrNull;
      if (show != null) break;
    }
    final found = show;
    if (found == null) return const [];
    final lists = await Future.wait([
      for (final language in ask.languages)
        if (_words[language] case final word?)
          _json(
            '/subtitles/get/${found['id']}/${q.season}/${q.episode}/'
            '${Uri.encodeComponent(word)}',
          ).then(
            (j) => [
              for (final s in j?['matchingSubtitles'] as List? ?? const [])
                if (s['completed'] != false)
                  SubtitleHit(
                    source: id,
                    language: language,
                    name: '${found['name']} ${s['version']}.srt',
                    url: Uri.parse('$_host${s['downloadUri']}'),
                    downloads: s['downloadCount'] as int?,
                    hearingImpaired: s['hearingImpaired'] == true,
                  ),
            ],
          ),
    ]);
    return [for (final list in lists) ...list];
  }
}
