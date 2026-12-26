import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_text.dart';

/// Xunlei's player search: by name only and fuzzy, so its rows are sifted. It
/// needs no key, and is the widest source in Chinese.
class XunleiSource extends SubtitleSource {
  XunleiSource(this.net);
  final ServiceNet net;

  @override
  SubtitleSourceId get id => SubtitleSourceId.xunlei;

  /// Its servers are far: a handshake alone can take ten seconds.
  @override
  Duration get limit => const Duration(seconds: 16);

  /// What is typed into it for [name].
  static String queryOf(String name, int season, int? episode, bool film) {
    // Without a subtitle of the title: a long name is answered late or not.
    final short = seasonIn(name).$2.split(RegExp(r'[:：]')).first.trim();
    if (film || episode == null) return short;
    final number = '$episode'.padLeft(2, '0');
    if (season <= 1) return '$short $number';
    return RegExp(r'[一-鿿]').hasMatch(short)
        ? '$short 第$season季 $number'
        : '$short Season $season $number';
  }

  /// The title as the app has it, and at once; its Chinese name once that is
  /// known. One query each, since one can answer in 1 s and the next in 15.
  @override
  Future<List<SubtitleHit>> find(SubtitleAsk ask) async {
    final q = ask.episode;
    final typed = _ask(ask, q.title);
    final other = ask.ids.then((ids) {
      final name = ids.chinese;
      return name == null || squashed(name) == squashed(q.title)
          ? Future.value(const <SubtitleHit>[])
          : _ask(ask, name);
    });
    final answers = await Future.wait([typed, other]);
    return [...answers[0], ...answers[1]];
  }

  Future<List<SubtitleHit>> _ask(SubtitleAsk ask, String name) async {
    final q = ask.episode;
    final j = await net.json(
      Uri.https('api-shoulei-ssl.xunlei.com', '/oracle/subtitle', {
        'name': queryOf(name, q.season, q.episode, q.film),
      }),
      within: limit,
    );
    final names = (await ask.ids).names;
    return [
      for (final r in j['data'] as List? ?? const [])
        if (subtitleFileName.hasMatch('${r['name']}') &&
            namesShow('${r['name']}', names))
          SubtitleHit(
            source: id,
            language: languageOfLabel(
              '${(r['languages'] as List?)?.firstOrNull ?? ''}',
              '${r['name']}',
            ),
            name: '${r['name']}',
            url: Uri.parse('${r['url']}'),
            lengthMs: switch (r['duration']) {
              final int ms when ms > 0 && ms < 86400000 => ms,
              _ => null,
            },
          ),
    ];
  }
}
