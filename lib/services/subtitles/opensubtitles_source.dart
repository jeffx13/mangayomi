import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';

/// OpenSubtitles' files by IMDb id, through Stremio's add-on; no key.
class OpenSubtitlesSource extends SubtitleSource {
  OpenSubtitlesSource(this.net);
  final ServiceNet net;

  @override
  SubtitleSourceId get id => SubtitleSourceId.openSubtitles;

  @override
  Future<List<SubtitleHit>> find(SubtitleAsk ask) async {
    final imdb = (await ask.ids).imdb;
    if (imdb == null) return const [];
    final q = ask.episode;
    final number = q.episode ?? 1;
    final paths = q.film
        ? ['movie/$imdb']
        : {
            'series/$imdb:${q.season}:$number',
            // Long runners are filed under season 1, counted through.
            if (number > 30 && q.season != 1) 'series/$imdb:1:$number',
          };
    final answers = await Future.wait([
      for (final path in paths)
        net.json(
          Uri.parse('https://opensubtitles-v3.strem.io/subtitles/$path.json'),
        ),
    ]);
    return [
      for (final answer in answers)
        for (final s in answer['subtitles'] as List? ?? const [])
          SubtitleHit(
            source: id,
            language: languageOfLabel(
              '${s['lang']}',
              '${s['subtitleFileName'] ?? ''}',
            ),
            name:
                '${s['subtitleFileName'] ?? s['movieReleaseName'] ?? s['id']}',
            url: Uri.parse('${s['url']}'),
          ),
    ];
  }
}
