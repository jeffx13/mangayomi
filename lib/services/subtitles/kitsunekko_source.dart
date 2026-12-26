import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_text.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

const _base = 'https://subtitles.ajatt.top/';

/// The page of the show [names] mean, in [season], in the mirror's [index].
String? kitsunekkoEntry(String index, Iterable<String> names, int season) {
  final wanted = names.map(squashed).toSet()..remove('');
  final row = RegExp(
    r'class="entry_name"><a href="([^"]+)">([^<]*)</a>(.*?)</tr>',
    dotAll: true,
  );
  final other = RegExp(r'class="(?:english|japanese)_name">([^<]*)<');
  for (final m in row.allMatches(index)) {
    for (final name in [
      m[2]!,
      for (final c in other.allMatches(m[3]!)) c[1]!,
    ]) {
      final (said, bare) = seasonIn(
        name.replaceAll('&#39;', "'").replaceAll('’', "'"),
      );
      if ((said ?? 1) == season && wanted.contains(squashed(bare))) {
        return m[1];
      }
    }
  }
  return null;
}

/// Japanese subtitles of anime and drama, from the kitsunekko mirror on
/// GitHub; no key.
class KitsunekkoSource extends SubtitleSource {
  KitsunekkoSource(this.net, {Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationCacheDirectory;

  final ServiceNet net;
  final Future<Directory> Function() _directory;

  @override
  SubtitleSourceId get id => SubtitleSourceId.kitsunekko;

  Future<String> _page(Uri uri) async =>
      utf8.decode(await net.bytes(uri), allowMalformed: true);

  /// Its list of all shows, kept for a week.
  Future<String> _index() async {
    final file = File(p.join((await _directory()).path, 'kitsunekko.html'));
    if (await file.exists() &&
        DateTime.now().difference(await file.lastModified()).inDays < 7) {
      return file.readAsString();
    }
    final page = await _page(Uri.parse('${_base}index.html'));
    await file.parent.create(recursive: true);
    await file.writeAsString(page);
    return page;
  }

  @override
  Future<List<SubtitleHit>> find(SubtitleAsk ask) async {
    if (!ask.wants('ja')) return const [];
    final index = await _index();
    final entry = kitsunekkoEntry(
      index,
      (await ask.ids).names,
      ask.episode.season,
    );
    if (entry == null) return const [];
    final html = await _page(Uri.parse(_base).resolve(entry));
    return [
      for (final m in RegExp(
        r'href="(https://raw\.githubusercontent\.com/[^"]+)"',
      ).allMatches(html))
        if (subtitleFileName.hasMatch(m[1]!))
          SubtitleHit(
            source: id,
            language: 'ja',
            name: Uri.decodeComponent(m[1]!.split('/').last),
            url: Uri.parse(m[1]!),
          ),
    ];
  }
}
