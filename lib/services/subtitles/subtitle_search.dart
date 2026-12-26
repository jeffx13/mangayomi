import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/services/danmaku/bangumi_data.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/series_memory.dart';
import 'package:mangayomi/services/subtitles/assrt_source.dart';
import 'package:mangayomi/services/subtitles/cinemeta.dart';
import 'package:mangayomi/services/subtitles/gestdown_source.dart';
import 'package:mangayomi/services/subtitles/jimaku_source.dart';
import 'package:mangayomi/services/subtitles/kitsunekko_source.dart';
import 'package:mangayomi/services/subtitles/opensubtitles_source.dart';
import 'package:mangayomi/services/subtitles/picked_title.dart';
import 'package:mangayomi/services/subtitles/subdl_source.dart';
import 'package:mangayomi/services/subtitles/subhd_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_keys.dart';
import 'package:mangayomi/services/subtitles/subtitle_lines.dart';
import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_options.dart';
import 'package:mangayomi/services/subtitles/subtitle_ranking.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_text.dart';
import 'package:mangayomi/services/subtitles/xunlei_source.dart';
import 'package:mangayomi/src/rust/api/rar.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/text_decoder.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where one source stands: a chip of the page.
enum SubtitleSourceState { searching, done, failed, needsKey, off }

class SubtitleSourceStatus {
  SubtitleSourceStatus(this.source, this.state);
  final SubtitleSourceId source;
  SubtitleSourceState state;

  /// How many of its rows fit.
  int count = 0;
  ServiceFailure? failure;
}

/// A subtitle that was fetched, read and written as UTF-8.
typedef SubtitleFile = ({
  String path,
  String language,
  String title,
  SubtitleHit hit,
  List<SubtitleLine> lines,
});

/// Fewer lines than this are a fragment, not a film's or an episode's.
const _fewestLines = 12;

/// All sources at once for one episode: rows as they come, best first, each
/// source's trouble its own; then the file, checked by its words.
class SubtitleSearch extends ChangeNotifier {
  SubtitleSearch({
    required EpisodeQuery episode,
    EpisodeQuery? playing,
    this.length,
    this.imdb,
    List<String>? languages,
    List<SubtitleSource>? sources,
    ServiceNet? net,
    Future<Directory> Function()? cache,
    RarReader? rar,
    SubtitleOptions? options,
    Future<String> Function(SubtitleSourceId)? keyOf,
  }) : playing = playing ?? episode,
       episode = playing == null
           ? pickedTitleOf(episode)?.episode ?? episode
           : episode,
       options = options ?? SubtitleOptions.read(),
       _given = sources,
       _net = net ?? ServiceNet(),
       _cache = cache ?? getApplicationCacheDirectory,
       _rar = rar ?? _appRar,
       _keyOf = keyOf ?? SubtitleKeys.read {
    this.languages = languages ?? this.options.languages;
  }

  static Future<List<SubtitleBytes>> _appRar(String path) async => [
    for (final file in await extractRarSubtitles(archivePath: path))
      (name: file.name, bytes: file.bytes),
  ];

  static const _kind = 'subtitles';
  static const _missKept = Duration(minutes: 30);

  /// What is looked for: what plays, as the title last picked by hand for the
  /// series counts it.
  final EpisodeQuery episode, playing;
  final Duration? length;

  /// A title picked by hand, else it is found by name.
  final String? imdb;
  SubtitleOptions options;
  late final List<String> languages;

  final List<SubtitleSource>? _given;
  final ServiceNet _net;
  final Future<Directory> Function() _cache;
  final RarReader? _rar;
  final Future<String> Function(SubtitleSourceId) _keyOf;

  /// Opens the page of a hit that is had there, and answers with the address of
  /// the file the person was given; null where they left without.
  Future<Uri?> Function(SubtitleHit hit)? openPage;

  /// Best first; what is on screen keeps its place once [freeze] was called.
  final List<SubtitleHit> hits = [];
  final List<SubtitleSourceStatus> sources = [];

  /// What is fetched now, and what is in use.
  SubtitleHit? fetching, chosen;

  final _keys = <String>{};
  SubtitleAsk? _asked;
  var _built = const <SubtitleSource>[];

  /// The name the title has where its id was found or picked.
  String? _named;
  bool _frozen = false, _disposed = false;

  /// Whether the connection kept anything of the search back.
  bool _unreached = false;
  Future<void>? _searching;

  bool get searching =>
      sources.any((s) => s.state == SubtitleSourceState.searching);

  Map<String, dynamic> get _memory => switch (episode.seriesId) {
    final series? => {...?SeriesMemory.read(series, _kind)},
    null => {},
  };

  void _keep(Map<String, dynamic> memory) {
    if (episode.seriesId case final series?) {
      SeriesMemory.write(series, _kind, memory);
    }
  }

  /// The show the series' last subtitle was found under, where it is known.
  CinemetaTitle? get show => switch (pickedTitleOf(playing)) {
    (:final imdb, :final title, film: _, episode: _) => CinemetaTitle(
      imdb: imdb,
      name: title,
      film: episode.film,
    ),
    null => null,
  };

  /// Once the person scrolls: what arrives later goes below.
  void freeze() => _frozen = true;

  Future<ShowIds> _ids() async {
    final names = {...episode.names};
    final cinemeta = Cinemeta(_net);
    final memory = _memory;
    final kept = imdb == null && memory['season'] == playing.season;
    var id = imdb ?? (kept ? memory['imdb'] as String? : null);
    _named = imdb != null ? episode.title : null;
    if (kept && id != null) {
      if (memory['title'] case final String title) {
        names.add(_named = title);
      }
    }
    Future<void> find() async {
      if (id != null) return;
      final title = await cinemeta.find(episode);
      if (title == null) return;
      id = title.imdb;
      names.add(_named = title.name);
    }

    Future<String?> chineseName() async {
      final own = names.where(isChineseName).firstOrNull;
      if (own != null) return own;
      if (episode.malId == null && episode.aniListId == null) return null;
      final found = await BangumiData(_net).find(
        names: episode.names,
        season: episode.season,
        malId: episode.malId,
        aniListId: episode.aniListId,
      );
      return found?.chinese;
    }

    try {
      await find();
    } on ServiceFailure catch (e) {
      AppLogger.log('[subtitles] Cinemeta: $e');
    }
    String? chinese;
    try {
      chinese = await chineseName().timeout(const Duration(seconds: 6));
    } catch (e) {
      AppLogger.log('[subtitles] no Chinese name: $e');
    }
    if (chinese != null) names.add(chinese);
    return (imdb: id, names: names.toList(), chinese: chinese);
  }

  Future<List<SubtitleSource>> _sources() async {
    if (_given case final given?) return given;
    final keys = {for (final id in SubtitleKeys.sources) id: await _keyOf(id)};
    final all = <SubtitleSource?>[
      OpenSubtitlesSource(_net),
      XunleiSource(_net),
      GestdownSource(_net),
      if (languages.contains('ja')) KitsunekkoSource(_net, directory: _cache),
      if (languages.any((language) => language.startsWith('zh')))
        SubhdSource(_net),
      if (keys[SubtitleSourceId.subdl]!.isNotEmpty)
        SubdlSource(_net, keys[SubtitleSourceId.subdl]!),
      if (keys[SubtitleSourceId.assrt]!.isNotEmpty)
        AssrtSource(_net, keys[SubtitleSourceId.assrt]!),
      if (keys[SubtitleSourceId.jimaku]!.isNotEmpty && languages.contains('ja'))
        JimakuSource(_net, keys[SubtitleSourceId.jimaku]!),
    ];
    for (final id in SubtitleKeys.sources) {
      if (keys[id]!.isEmpty) {
        sources.add(SubtitleSourceStatus(id, SubtitleSourceState.needsKey));
      }
    }
    return all.nonNulls.toList();
  }

  /// Asks every source; safe to call again, and each call starts afresh.
  Future<void> search() => _searching = _search();

  Future<void> _search() async {
    hits.clear();
    sources.clear();
    _keys.clear();
    _frozen = _unreached = false;
    final asked = _built = await _sources();
    final ask = _asked = SubtitleAsk(
      episode: episode,
      languages: languages,
      ids: _ids(),
      length: length,
    );
    final on = <SubtitleSource>[];
    for (final source in asked) {
      final off = options.off.contains(source.id);
      sources.add(
        SubtitleSourceStatus(
          source.id,
          off ? SubtitleSourceState.off : SubtitleSourceState.searching,
        ),
      );
      if (!off) on.add(source);
    }
    _changed();
    await Future.wait([for (final source in on) _from(source, ask)]);
  }

  /// Asks one source once more.
  Future<void> retry(SubtitleSourceId id) async {
    final ask = _asked;
    final source = _built.where((s) => s.id == id).firstOrNull;
    if (ask == null || source == null) return;
    _drop(id, SubtitleSourceState.searching);
    await _from(source, ask);
  }

  /// Switches a source off or on, for good.
  Future<void> setOn(SubtitleSourceId id, bool on) async {
    options = options.copyWith(
      off: on ? ({...options.off}..remove(id)) : {...options.off, id},
    );
    unawaited(options.save());
    if (on) return retry(id);
    _drop(id, SubtitleSourceState.off);
  }

  void _drop(SubtitleSourceId id, SubtitleSourceState state) {
    hits.removeWhere((hit) => hit.source == id);
    _keys.removeWhere((key) => key.startsWith('${id.name} '));
    for (final status in sources) {
      if (status.source != id) continue;
      status
        ..state = state
        ..count = 0
        ..failure = null;
    }
    _changed();
  }

  Future<void> _from(SubtitleSource source, SubtitleAsk ask) async {
    final status = sources.firstWhere((s) => s.source == source.id);
    try {
      final found = await source.find(ask).timeout(source.limit);
      if (!identical(ask, _asked)) return;
      final memory = _memory;
      final before = switch (memory) {
        {'source': final String s, 'pattern': final String p} => (
          source: s,
          pattern: p,
        ),
        _ => null,
      };
      final fresh = <SubtitleHit>[];
      for (final hit in found) {
        if (!rankSubtitle(hit, ask, before: before)) continue;
        // The same file under "name (1)" is one row.
        final key =
            '${hit.source.name} ${hit.language} '
            '${squashed(hit.name.replaceAll(RegExp(r' \(\d+\)'), ''))}';
        if (_keys.add(key)) fresh.add(hit);
      }
      status
        ..state = SubtitleSourceState.done
        ..count = fresh.length;
      int best(SubtitleHit a, SubtitleHit b) => b.score.compareTo(a.score);
      if (_frozen) {
        hits.addAll(fresh..sort(best));
      } else {
        hits
          ..addAll(fresh)
          ..sort(best);
      }
    } catch (error) {
      if (!identical(ask, _asked)) return;
      final failure = ServiceFailure.of(error);
      AppLogger.log('[subtitles] ${source.id.label}: $failure');
      status
        ..state = SubtitleSourceState.failed
        ..failure = failure;
      _unreached |= failure.unreached;
    }
    _changed();
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  /// What was handed over on the page of [hit] stays: a pack holds the next
  /// episodes too.
  Future<File?> keptOf(SubtitleHit hit) async {
    if (!hit.onPage) return null;
    final folder = Directory(p.join((await _cache()).path, 'subtitles_found'));
    if (!await folder.exists()) return null;
    final name = _pageName(hit);
    await for (final file in folder.list()) {
      if (file is File && p.basenameWithoutExtension(file.path) == name) {
        return file;
      }
    }
    return null;
  }

  static String _pageName(SubtitleHit hit) =>
      'page-${md5.convert(utf8.encode(hit.url.path))}';

  /// The bytes of [hit] and the ending of their name; null where the person
  /// left its page without a file.
  Future<(List<int>, String)?> _bytesOf(SubtitleHit hit) async {
    Future<List<int>> from(Uri url) => _net.bytes(
      url,
      headers: hit.headers,
      within: const Duration(seconds: 20),
    );
    if (!hit.onPage) return (await from(hit.url), '');
    if (await keptOf(hit) case final kept?) {
      return (await kept.readAsBytes(), p.extension(kept.path));
    }
    final given = await openPage?.call(hit);
    if (given == null) return null;
    final bytes = await from(given);
    final ending = p.extension(given.path);
    final file = File(
      p.join(
        (await _cache()).path,
        'subtitles_found',
        '${_pageName(hit)}$ending',
      ),
    );
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
    return (bytes, ending);
  }

  /// The file of [hit], checked: null with [SubtitleHit.problem] set when it
  /// cannot be read, is a fragment, or its words are of another language.
  /// Throws a [ServiceFailure] when it cannot be downloaded.
  Future<SubtitleFile?> fetch(SubtitleHit hit) async {
    fetching = hit;
    _changed();
    try {
      final given = await _bytesOf(hit);
      if (given == null) return null;
      final (bytes, ending) = given;
      final files = await subtitleFilesIn(
        bytes,
        '${hit.name}$ending',
        rar: _rar,
      );
      final file = _ofEpisode(files, hit.language);
      if (file == null) return _spoiled(hit, SubtitleProblem.broken);
      final text = decodeText(file.bytes);
      final lines = parseSubtitleLines(text);
      if (lines.isEmpty) return _spoiled(hit, SubtitleProblem.broken);
      if (lines.length < _fewestLines) {
        return _spoiled(hit, SubtitleProblem.fragment);
      }
      final said = languageOfText(
        [for (final l in lines) '${l.text}\n${l.second ?? ''}'].join('\n'),
      );
      if (said != null && said != hit.language) {
        String base(String code) => code.split('-').first;
        final wanted = languages.contains(said);
        // A file in two languages is labelled either way.
        final two =
            base(said) == 'zh' && lines.any((l) => l.second != null) && wanted;
        final same = base(said) == base(hit.language);
        hit.language = said;
        if (!wanted && !same || wanted && !same && !two) {
          return _spoiled(hit, SubtitleProblem.otherLanguage);
        }
      }
      final format = RegExp(
        r'\.(ass|ssa|vtt)$',
        caseSensitive: false,
      ).firstMatch(file.name)?[1]?.toLowerCase();
      final kept = File(
        p.join(
          (await _cache()).path,
          'subtitles_found',
          '${md5.convert(utf8.encode('${hit.url} ${file.name}'))}'
              '.${format ?? 'srt'}',
        ),
      );
      await kept.parent.create(recursive: true);
      await kept.writeAsString(text);
      return (
        path: kept.path,
        language: hit.language,
        title: '${hit.source.label} · ${hit.name}',
        hit: hit,
        lines: lines,
      );
    } finally {
      if (identical(fetching, hit)) fetching = null;
      _changed();
    }
  }

  /// From a pack, the episode's own in [language]; none where it names others
  /// only.
  SubtitleBytes? _ofEpisode(List<SubtitleBytes> files, String language) {
    SubtitleBytes? best(List<SubtitleBytes> some) {
      for (final wanted in [language, '?']) {
        for (final file in some) {
          if (languageOfLabel('', file.name) == wanted) return file;
        }
      }
      return some.firstOrNull;
    }

    final number = episode.episode;
    if (files.length < 2 || episode.film || number == null) return best(files);
    final said = [for (final file in files) _numbersOf(file.name)];
    final own = [
      for (final (i, (season, ep)) in said.indexed)
        if (ep == number && (season == null || season == episode.season))
          files[i],
    ];
    return own.isEmpty && said.any((s) => s.$2 != null)
        ? null
        : best(own.isEmpty ? files : own);
  }

  /// A file of a pack is numbered itself, or the folder it is in: 07/chs.srt.
  static (int?, int?) _numbersOf(String path) {
    final said = numbersIn(p.basename(path));
    if (said.$2 != null) return said;
    final folder = p.basename(p.dirname(path));
    final plain = RegExp(r'^\D{0,3}(\d{1,3})\D{0,3}$').firstMatch(folder)?[1];
    return plain == null ? numbersIn('$folder.srt') : (null, int.parse(plain));
  }

  Null _spoiled(SubtitleHit hit, SubtitleProblem problem) {
    hit.problem = problem;
  }

  /// Takes [hit], or when it cannot be used the next best of its language, and
  /// remembers the choice for the series, for the [second] line apart.
  Future<SubtitleFile?> take(SubtitleHit hit, {bool second = false}) async {
    final language = hit.language;
    // The page of another is not opened unasked.
    final others = [
      hit,
      ...hits.where((h) => h != hit && h.language == language && !h.onPage),
    ];
    // The one tapped is tried again: what failed may have been the network.
    final due = others.where((h) => h == hit || h.problem == null);
    for (final next in due.take(4)) {
      next.problem = null;
      try {
        final file = await fetch(next);
        if (file == null && next.onPage && next.problem == null) return null;
        if (file == null) continue;
        chosen = next;
        await remember(next, second: second);
        _changed();
        return file;
      } catch (e) {
        final failure = ServiceFailure.of(e);
        AppLogger.log('[subtitles] ${next.source.label}: $failure');
        next.problem = SubtitleProblem.broken;
        _unreached |= failure.unreached;
        _changed();
      }
    }
    return null;
  }

  Future<void> remember(SubtitleHit hit, {bool second = false}) async {
    final ids = await _asked?.ids;
    final file = {
      'source': hit.source.name,
      'language': hit.language,
      'pattern': originPattern(hit.name),
    };
    final by = switch ((episode.episode, playing.episode)) {
      (final int there, final int here) => there - here,
      _ => null,
    };
    _keep({
      ..._memory
        ..remove(second ? '' : 'missed')
        ..remove('asked'),
      'season': playing.season,
      if (by != null && (by != 0 || episode.season != playing.season))
        'asked': {'season': episode.season, 'by': by},
      'imdb': ?ids?.imdb,
      'title': ?_named,
      'film': episode.film,
      if (second) 'second': file else ...file,
    });
  }

  /// Whether the series' last subtitle was found here, so the next episode is
  /// looked for by itself, and not missed in the last half hour.
  String? get wantedByItself {
    final memory = _memory;
    final language = memory['language'] as String?;
    if (memory['missed'] case {'episode': final int e, 'at': final int at}
        when e == episode.episode &&
            DateTime.now().millisecondsSinceEpoch - at <
                _missKept.inMilliseconds) {
      return null;
    }
    return language;
  }

  /// The next episode's subtitle: the source and release of last time first.
  Future<SubtitleFile?> auto({bool second = false}) async {
    final kept = _memory['second'] as Map?;
    final language = second ? (kept?['language'] as String?) : wantedByItself;
    if (language == null) return null;
    await (_searching ?? search());
    final candidates = [
      for (final hit in hits)
        if (hit.language == language &&
            (hit.sameRelease || hit.saysEpisode || episode.film) &&
            (!hit.onPage || await keptOf(hit) != null))
          hit,
    ];
    final file = candidates.isEmpty
        ? null
        : await take(candidates.first, second: second);
    if (file == null && !second && !_unreached) {
      _keep({
        ..._memory,
        'missed': {
          'episode': episode.episode,
          'at': DateTime.now().millisecondsSinceEpoch,
        },
      });
    }
    return file;
  }

  @override
  void dispose() {
    _disposed = true;
    _asked = null;
    super.dispose();
  }
}
