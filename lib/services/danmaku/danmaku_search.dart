import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/services/danmaku/bangumi_data.dart';
import 'package:mangayomi/services/danmaku/bilibili_danmaku.dart';
import 'package:mangayomi/services/danmaku/danmaku_match.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/danmaku/iqiyi_danmaku.dart';
import 'package:mangayomi/services/danmaku/iqiyi_index.dart';
import 'package:mangayomi/services/danmaku/mango_danmaku.dart';
import 'package:mangayomi/services/danmaku/tencent_danmaku.dart';
import 'package:mangayomi/services/danmaku/youku_danmaku.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/series_memory.dart';
import 'package:mangayomi/services/show_kind.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// Where one site's search stands.
enum DanmakuState { searching, found, unsure, notFound, refused, unreachable }

/// A show that may be the one, and its episodes once they were asked for.
class _Candidate {
  _Candidate(
    this.show, {
    this.far = 0,
    this.doubt,
    this.unlike = false,
    this.another = false,
  });

  final DanmakuShow show;

  /// How far it is from what is asked, by its name and year.
  final int far;

  /// What speaks against its name.
  final DanmakuDoubt? doubt;

  /// It is another kind of show: only its length can tell.
  final bool unlike;

  /// By its name it is another show, or not the season that is asked for.
  final bool another;
  List<DanmakuEpisode>? list;

  /// Whether nothing speaks against its being the show.
  bool get certain => doubt == null && !unlike;
}

/// What one site has for the episode: a row of the page.
class DanmakuResult {
  DanmakuResult(this.site);

  final DanmakuSite site;
  DanmakuState state = DanmakuState.searching;

  /// Why an [DanmakuState.unsure] one isn't loaded by itself.
  DanmakuDoubt? doubt;

  /// What was taken or is offered; where nothing is, the [show] the site has
  /// without this episode, if it has it.
  DanmakuShow? show;
  DanmakuEpisode? episode;

  /// The matched episode's length, 0 where the site names none.
  int seconds = 0;

  /// From the series' memory, and chosen there by hand.
  bool remembered = false, picked = false;

  /// Its comments are wanted, a choice kept for the series.
  bool on = true;
  String? error;
  int _offset = 0;

  /// The episodes picked by hand in [show] that no number leads to, by what
  /// each is here ([DanmakuSearch._place]).
  Map<String, dynamic> _chosen = const {};

  /// It is another cut, taken only while no site shows this one.
  bool _stopgap = false;

  /// The seconds of the site's video before the point where this one starts.
  int _lacks = 0;

  /// The shows it is looked for in, the likeliest first.
  List<_Candidate> _candidates = const [];

  /// Whether [show] is surely the one, whatever its episode's length.
  bool _certain(DanmakuShow? show) =>
      _candidates.any((one) => one.certain && one.show.id == show?.id);

  /// Whether what the site's own search leaves out could not be asked for.
  bool _halfAsked = false;

  /// Counts the times it was looked for, of which the last one wins, and those
  /// after the site was not reached.
  int _turn = 0, _again = 0;

  List<DanmakuPart> _parts = const [];
  final _loaded = <int, List<Danmaku>>{};
  final _fetching = <int>{};
  final _failed = <int, int>{};

  /// Those of [_failed] that did not arrive, to be asked again later.
  final _away = <int>{};

  /// The comments loaded so far.
  int get count => _loaded.values.fold(0, (sum, list) => sum + list.length);
  bool get loading => state == DanmakuState.searching || _fetching.isNotEmpty;

  bool get _shown => on && state == DanmakuState.found;

  void _clear() {
    _parts = const [];
    _loaded.clear();
    _fetching.clear();
    _failed.clear();
    _away.clear();
  }
}

/// The comments of one episode from every site at once: each site's answer as
/// it comes, the part being watched first and some ten minutes ahead.
class DanmakuSearch extends ChangeNotifier {
  DanmakuSearch({
    required Future<EpisodeQuery> Function() query,
    List<DanmakuPlatform>? platforms,
    ServiceNet? net,
    BangumiData? anime,
    DateTime Function()? now,
  }) : this._(query, net ?? ServiceNet(), platforms, anime, now);

  DanmakuSearch._(
    this._ask,
    this._net,
    List<DanmakuPlatform>? platforms,
    BangumiData? anime,
    DateTime Function()? now,
  ) : platforms = platforms ?? _sites(_net, IqiyiIndex(_net)),
      _anime = anime ?? BangumiData(_net),
      _now = now ?? DateTime.now;

  static List<DanmakuPlatform> _sites(ServiceNet net, IqiyiIndex index) => [
    BilibiliDanmaku(net),
    TencentDanmaku(net, index),
    IqiyiDanmaku(net, index),
    MangoDanmaku(net, index),
    YoukuDanmaku(net),
  ];

  static const _kind = 'danmaku';
  static const _ofSeason = ['sites', 'name', 'called', 'shift'];
  static const _ahead = 600;
  static const _atOnce = 6;

  /// How many shows of one site are looked into.
  static const _shows = 4;
  static const _missKept = Duration(days: 1);

  /// Up to how many hundredths another cut may differ to be taken where no
  /// site has this one.
  static const _nearest = 15;

  final Future<EpisodeQuery> Function() _ask;
  final ServiceNet _net;
  final List<DanmakuPlatform> platforms;
  final BangumiData _anime;
  final DateTime Function() _now;

  late final Future<EpisodeQuery> _query = _ask();
  Future<void>? _started;
  Future<AnimeNames?>? _animeNames;
  final _results = <DanmakuSite, DanmakuResult>{};
  Map<String, dynamic> _memory = {};
  EpisodeQuery? _asked;
  int _position = 0, _videoSeconds = 0;
  bool _disposed = false, _drawn = false;
  Timer? _later;
  List<Danmaku>? _comments;
  bool _partFailed = false;

  /// Whether a site or a part of one's comments was not reached, or a part
  /// failed.
  bool get cutShort =>
      _partFailed || results.any((r) => r.state == DanmakuState.unreachable);

  /// [cutShort], or a site refused.
  bool get incomplete =>
      cutShort || results.any((r) => r.state == DanmakuState.refused);

  /// One row for each site, in a fixed order, once the search has begun.
  List<DanmakuResult> get results => [
    for (final platform in platforms) ?_results[platform.site],
  ];

  bool get started => _started != null;
  bool get searching =>
      _started != null &&
      (_results.isEmpty ||
          _results.values.any((r) => r.state == DanmakuState.searching));

  /// The name the sites are asked for.
  String get name =>
      _memory['name'] as String? ??
      _searchedAs ??
      results.map((r) => r.show?.title).nonNulls.firstOrNull ??
      _asked?.title ??
      '';
  String? _searchedAs;

  /// The episode looked for; null for a film, or before the query is read.
  int? get episode => _asked?.episode;
  bool get film => _asked?.film ?? false;

  /// Whether it is an issue of a variety show, which has no number to change.
  bool get anIssue => _asked?.issue != null;

  /// The video's length in seconds, 0 where nobody said.
  int get videoSeconds => _videoSeconds;

  /// Whether [episode] is as long as the video, but for what frames it.
  bool fits(DanmakuEpisode episode) => sameCut(episode, _videoSeconds);

  /// Whether [title] is but another way to write the [name] looked for.
  bool isCalled(String title) =>
      DanmakuWanted([name], 1, typed: name).judge(title) == (true, null);

  /// What the sites that are on have so far, in no order.
  List<Danmaku> get comments => _comments ??= [
    for (final result in results)
      if (result._shown)
        for (final list in result._loaded.values) ...list,
  ];

  /// Whether the source's own comments show beside these, kept for the series.
  bool get ownOn => _memory['own'] != false;
  set ownOn(bool on) => _choose(() => _memory['own'] = on);

  /// A choice for the series, once what was kept of it has been read: it
  /// would else be written over it, or not at all.
  void _choose(void Function() change) {
    void apply() {
      _refresh();
      change();
      _keep();
      _changed(now: true);
    }

    if (_asked != null) return apply();
    unawaited(
      _query.then((q) {
        if (_disposed) return;
        _read(q);
        apply();
      }),
    );
  }

  /// Whether the series was given something that only a search shows: the
  /// source's own comments off, or a show picked by hand.
  Future<bool> chosen() async {
    final q = await _query;
    if (_disposed) return false;
    _read(q);
    final sites = _memory['sites'] as Map? ?? const {};
    return !ownOn ||
        sites.entries.any(
          (e) => (e.value as Map)['picked'] == true && !_off.contains(e.key),
        );
  }

  /// Reads what the series was given, and opens the connections a search will
  /// need before the video has loaded, where one may come.
  Future<void> warmUp({bool connect = true}) async {
    final q = await _query;
    if (_disposed) return;
    _read(q);
    _changed(now: true);
    if (!connect) return;
    final sites = _memory['sites'] as Map? ?? const {};
    await Future.wait([
      for (final platform in platforms)
        if (sites.isEmpty ||
            (sites[platform.site.name] as Map?)?['show'] != null)
          for (final host in platform.hosts) _net.warm(host),
    ]);
  }

  /// Searches every site, once.
  Future<void> start() => _started ??= _run();

  Future<void> _run() async {
    final q = await _query;
    if (q.title.isEmpty || _disposed) return;
    _read(q);
    for (final platform in platforms) {
      _results[platform.site] = DanmakuResult(platform.site)
        ..on = !_off.contains(platform.site.name);
    }
    _changed(now: true);
    await Future.wait([for (final platform in platforms) _find(platform)]);
    _changed(now: true);
  }

  void _read(EpisodeQuery q) {
    _asked = q;
    _refresh();
    // The sites may count the series' episodes from elsewhere.
    _asked = q.shifted((_memory['shift'] as num?)?.toInt() ?? 0);
  }

  /// Reads what is stored of the series by now: the player's search and a
  /// download's may run at once, and neither undoes what the other kept.
  void _refresh() {
    final season = _asked?.season;
    final series = _asked?.seriesId;
    if (series == null) return;
    _memory = {...?SeriesMemory.read(series, _kind)};
    if (_memory['season'] == season) return;
    // Another season is another show: what one was given waits under its
    // number while another plays.
    final aside = {...?(_memory['seasons'] as Map?)?.cast<String, dynamic>()};
    if (_memory['season'] case final num left) {
      aside['${left.toInt()}'] = {
        for (final key in _ofSeason) key: ?_memory[key],
      };
    }
    _ofSeason.forEach(_memory.remove);
    _memory
      ..addAll({...?(aside.remove('$season') as Map?)?.cast<String, dynamic>()})
      ..['season'] = season
      ..['seasons'] = aside;
  }

  void _keep() {
    if (_asked?.seriesId case final series?) {
      SeriesMemory.write(series, _kind, _memory);
    }
  }

  Set<String> get _off => {...?(_memory['off'] as List?)?.cast<String>()};

  /// What was picked by hand goes only [byHand], or for another pick.
  void _rememberSite(
    DanmakuSite site,
    Map<String, dynamic>? entry, {
    bool byHand = false,
  }) {
    // Without a number there is nothing the other episodes could go by.
    if (entry != null && episode == null && !film && !anIssue) return;
    _refresh();
    final sites = {...?(_memory['sites'] as Map?)?.cast<String, dynamic>()};
    final picked = (sites[site.name] as Map?)?['picked'] == true;
    if (picked && !byHand && entry?['picked'] != true) return;
    entry == null ? sites.remove(site.name) : sites[site.name] = entry;
    _memory['sites'] = sites;
    _keep();
  }

  /// bangumi-data's Chinese name and Bilibili page, asked once.
  Future<AnimeNames?> _names(EpisodeQuery q) => _animeNames ??= _anime
      .find(
        names: q.names,
        season: q.season,
        malId: q.malId,
        aniListId: q.aniListId,
      )
      .timeout(const Duration(seconds: 4))
      .then<AnimeNames?>(
        (names) => names,
        onError: (Object error) {
          _lookupFailed = true;
          AppLogger.log('[danmaku] bangumi-data: $error');
          return null;
        },
      );

  /// Whether a lookup of the Chinese name did not answer, and whether the
  /// sites were searched without it for that.
  bool _lookupFailed = false, _unnamed = false;

  /// A lookup that failed is made again when asked again.
  void _forgetFailedLookups() {
    if (!_lookupFailed) return;
    _animeNames = _fromBangumi = null;
    _lookupFailed = _unnamed = false;
  }

  Future<DanmakuWanted> _wanted(EpisodeQuery q) async {
    final typed = _memory['name'] as String?;
    final names = [?typed, ?_memory['called'] as String?, ...q.names];
    if (!names.any(isChineseName)) {
      final chinese = (await _names(q))?.chinese ?? await _bangumiName(q);
      if (chinese != null) names.insert(0, chinese);
      _unnamed = chinese == null && _lookupFailed;
    }
    final wanted = DanmakuWanted(
      names,
      q.season,
      film: q.film,
      typed: typed,
      year: q.issue?.fullDay?.year,
      beside: q.issue?.usual ?? false ? q.issue!.kind : '',
    );
    _searchedAs = wanted.query;
    return wanted;
  }

  Future<String?>? _fromBangumi;

  /// Bangumi's own search, for what bangumi-data doesn't list.
  Future<String?> _bangumiName(EpisodeQuery q) => _fromBangumi ??= () async {
    try {
      final j = await _net.json(
        Uri.parse('https://api.bgm.tv/v0/search/subjects?limit=5'),
        method: 'POST',
        body: {
          'keyword': q.title,
          'filter': {
            'type': [2],
          },
        },
        within: const Duration(seconds: 3),
      );
      final wanted = DanmakuWanted(q.names, q.season);
      for (final r in j['data'] as List? ?? const []) {
        final chinese = '${r['name_cn'] ?? ''}';
        if (chinese.isNotEmpty &&
            wanted.judge('${r['name']}') == (true, null)) {
          return chinese;
        }
      }
    } on ServiceFailure catch (e) {
      _lookupFailed = true;
      AppLogger.log('[danmaku] Bangumi: $e');
    }
    return null;
  }();

  DanmakuPlace? _placeIn(_Candidate one, DanmakuResult result) {
    final list = one.list ?? const <DanmakuEpisode>[];
    if (_handPicked(result) case final id?) {
      if (list.firstWhereOrNull((e) => e.id == id) case final episode?) {
        final lacks = lacksOf(episode, _videoSeconds);
        return (episode: episode, doubt: null, lacks: lacks);
      }
    }
    return placeOf(
      list,
      _asked!,
      show: one.show,
      doubt: one.doubt,
      unlike: one.unlike,
      seconds: _videoSeconds,
      offset: result._offset,
    );
  }

  /// What a hand pick of this very episode is kept under, where no number
  /// leads from it to the others.
  String? get _place => switch (_asked) {
    EpisodeQuery(:final issue?) => [
      issue.number ?? '',
      issue.part,
      issue.kind,
      '${issue.fullDay ?? ''}'.split(' ').first,
    ].join('|'),
    EpisodeQuery(film: true) => 'film',
    _ => null,
  };

  /// The episode picked by hand for this one before.
  String? _handPicked(DanmakuResult result) =>
      result._chosen[_place] as String?;

  /// Whether [place] is this very cut, or nobody knows better.
  bool _exact(DanmakuPlace place, DanmakuResult result) =>
      _videoSeconds == 0 ||
      place.episode.seconds == 0 ||
      fits(place.episode) ||
      place.episode.id == _handPicked(result);

  /// The shows of [platform] that can hold the episode, the likeliest first.
  Future<List<_Candidate>> _candidatesOf(
    DanmakuPlatform platform,
    DanmakuResult result,
    DanmakuWanted wanted,
    EpisodeQuery q,
  ) async {
    result._halfAsked = false;
    // A typed name is a correction, which the names of an id would undo.
    final anime =
        wanted.typed == null && (q.kind == null || q.kind == ShowKind.anime);
    Future<_Candidate?> byId() async {
      if (platform is! BilibiliDanmaku || !anime) return null;
      final id = (await _names(q))?.bilibili;
      final show = id == null ? null : await platform.byMediaId(id);
      return show == null ? null : _Candidate(show);
    }

    // With an id of its season known, Bilibili needs no search.
    if (platform is BilibiliDanmaku && (q.malId ?? q.aniListId) != null) {
      if (await byId() case final one?) return [one];
    }
    final shows = <String, DanmakuShow>{};
    var found = <_Candidate>[];
    bool sure() => found.any((one) => one.doubt == null && !one.unlike);
    void rate(DanmakuWanted wanted) => found = [
      for (final show in shows.values)
        if (wanted.rate(show.title, year: show.year) case (
          far: final int far,
          :final doubt,
        ))
          if (holdsAsked(q, show.isA) case final kind?)
            _Candidate(
              show,
              far: far + (kind ? 0 : 5),
              doubt: doubt,
              unlike: !kind,
              another:
                  doubt == DanmakuDoubt.name ||
                  doubt == DanmakuDoubt.season && wanted.saysSeason,
            ),
    ];
    Future<void> ask(DanmakuWanted wanted, Iterable<String> names) async {
      for (final name in names) {
        for (final search in [
          platform.search,
          (String name) => _beside(platform, name, result),
        ]) {
          for (final show in await search(name)) {
            shows.putIfAbsent(show.id, () => show);
          }
          rate(wanted);
          if (sure()) return;
        }
      }
    }

    await ask(wanted, [wanted.query, ?wanted.seasonQuery, ?wanted.plainQuery]);
    if (!sure()) {
      if (await byId() case final one?) return [one, ...found];
      final others = anime ? (await _names(q))?.others ?? const [] : const [];
      if (others.isNotEmpty) {
        final also = wanted.calledAlso([...others]);
        rate(also);
        if (!sure()) {
          await ask(also, others.take(2).map((name) => also.queryFor(name)));
        }
      }
    }
    // In the site's own order where nothing else tells them apart.
    return (found.indexed.toList()..sort((a, b) {
          final by = a.$2.far - b.$2.far;
          return by != 0 ? by : a.$1 - b.$1;
        }))
        .map((one) => one.$2)
        .toList();
  }

  /// What the site's own search leaves out, nothing where that is not to be
  /// had in time.
  Future<List<DanmakuShow>> _beside(
    DanmakuPlatform platform,
    String name, [
    DanmakuResult? result,
  ]) async {
    try {
      return await platform
          .searchBeside(name)
          .timeout(const Duration(seconds: 4));
    } catch (error) {
      AppLogger.log('[danmaku] beside ${platform.site.label}: $error');
      result?._halfAsked = true;
      return const [];
    }
  }

  /// Goes through [result]'s shows until one surely has the episode, and says
  /// which has it best; null where none does.
  Future<(_Candidate, DanmakuPlace)?> _look(
    DanmakuPlatform platform,
    DanmakuResult result,
  ) async {
    final q = _asked!;
    // Of shows that are doubtful by their name alone one is enough to offer,
    // where nothing but a number could tell it from the others.
    final byNumber = q.issue == null && !q.film;
    var looked = 0, nearly = false;
    for (final one in result._candidates) {
      if (looked == _shows ||
          byNumber && one.doubt != null && looked > 0 ||
          nearly && !one.certain) {
        break;
      }
      looked++;
      if (one.list == null) {
        final number = one.show.isA == ShowKind.variety ? null : q.episode;
        one.list = await platform.episodes(
          one.show,
          around: q.film || number == null ? null : number + result._offset,
          issue: q.issue,
        );
        if (_replaced(result)) return null;
      }
      var place = _placeIn(one, result);
      // Its length only where that decides: the comments don't wait for it
      // where the show is already sure.
      for (final more in [
        if (!result.remembered) platform.measured,
        (DanmakuEpisode e) => _framed(platform, one.show, e),
      ]) {
        final episode = place?.episode;
        if (episode == null) break;
        final told = await more(episode);
        if (_replaced(result)) return null;
        if (identical(told, episode)) continue;
        one.list = [
          for (final e in one.list!) identical(e, episode) ? told : e,
        ];
        place = _placeIn(one, result);
      }
      if (place != null && place.doubt == null) {
        // Another show of that name can have this very cut.
        if (_exact(place, result)) break;
        nearly = true;
      }
    }
    return _best(result);
  }

  /// [episode] with its opening and ending, where a copy without them would
  /// have the video's length.
  Future<DanmakuEpisode> _framed(
    DanmakuPlatform platform,
    DanmakuShow show,
    DanmakuEpisode episode,
  ) async {
    if (!mayBeCut(episode, _videoSeconds)) return episode;
    try {
      return await platform.framed(show, episode);
    } catch (error) {
      AppLogger.log('[danmaku] ${platform.site.label}: $error');
      return episode;
    }
  }

  /// What fits best of all that was looked into. Beside the show itself
  /// another one is offered only where the episode says that it is the one.
  (_Candidate, DanmakuPlace)? _best(DanmakuResult result) {
    final there = result._candidates.any((one) => one.certain);
    (_Candidate, DanmakuPlace)? nearly, unsure;
    for (final one in result._candidates) {
      final place = _placeIn(one, result);
      if (place == null) continue;
      if (place.doubt == null) {
        if (_exact(place, result)) return (one, place);
        nearly ??= (one, place);
        continue;
      }
      // Of what is called otherwise only its length says that it is the one.
      final told = _videoSeconds > 0 && place.episode.seconds > 0;
      if (place.doubt == DanmakuDoubt.name && !told) continue;
      if (!there || !one.another) unsure ??= (one, place);
    }
    return nearly ?? unsure;
  }

  /// Where no site has this very video, the one whose length is nearest is
  /// taken, if it is surely this episode.
  Future<void> _takeNearest() async {
    if (_disposed ||
        _videoSeconds == 0 ||
        searching ||
        _results.values.any((r) => r._shown)) {
      return;
    }
    int apart(DanmakuResult r) => (r.seconds - _videoSeconds).abs();
    final near = [
      for (final r in results)
        if (r.on &&
            r.state == DanmakuState.unsure &&
            r.doubt == DanmakuDoubt.length &&
            r._certain(r.show) &&
            apart(r) * 100 <= _videoSeconds * _nearest)
          r,
    ]..sort((a, b) => apart(a) - apart(b));
    if (near.firstOrNull case final result?) {
      final platform = _platform(result.site);
      // One at a time: the other sites come here too.
      result
        ..state = DanmakuState.searching
        .._stopgap = true;
      try {
        await _take(platform, result, result.show!, result.episode!, null);
      } catch (error) {
        _failed(result, error);
      }
    }
  }

  Future<void> _find(DanmakuPlatform platform) async {
    await _findOn(platform);
    await _takeNearest();
  }

  Future<void> _findOn(DanmakuPlatform platform) async {
    final site = platform.site;
    final result = _results[site]!;
    try {
      final kept = (_memory['sites'] as Map?)?[site.name] as Map?;
      if (kept?['show'] case final Map saved) {
        result
          .._offset = (kept!['offset'] as num?)?.toInt() ?? 0
          .._chosen = {...?(kept['episodes'] as Map?)?.cast<String, dynamic>()}
          .._candidates = [_Candidate(DanmakuShow.fromJson(site, saved))]
          ..remembered = true
          ..picked = kept['picked'] == true;
      } else if (kept?['none'] case final int at
          when _now().millisecondsSinceEpoch - at < _missKept.inMilliseconds) {
        result
          ..remembered = true
          ..state = DanmakuState.notFound;
        return _changed();
      }
      await _settle(platform, result);
    } catch (error) {
      _failed(result, error);
    }
  }

  void _failed(DanmakuResult result, Object error) {
    if (_replaced(result)) return;
    final failure = ServiceFailure.of(error);
    AppLogger.log('[danmaku] ${result.site.label}: $failure');
    result
      ..state = failure.unreached
          ? DanmakuState.unreachable
          : DanmakuState.refused
      ..error = '$failure';
    _changed();
  }

  /// Looks in what [result] was given, else searches the site, and takes what
  /// fits.
  Future<void> _settle(DanmakuPlatform platform, DanmakuResult result) async {
    final turn = ++result._turn;
    result._stopgap = false;
    bool over() => _replaced(result) || turn != result._turn;
    final q = _asked!;
    final kept = result.remembered;
    var found = result._candidates.isEmpty
        ? null
        : await _look(platform, result);
    if (over()) return;
    // A series stays with the show picked for it; a variety show goes on in
    // the show of its next season.
    final stays = result.picked && !anIssue;
    final sure = found != null && found.$2.doubt == null;
    if (kept ? !sure && !stays : result._candidates.isEmpty) {
      result
        ..remembered = false
        ..picked = false
        .._offset = 0;
      final wanted = await _wanted(q);
      final candidates = await _candidatesOf(platform, result, wanted, q);
      if (over()) return;
      result._candidates = candidates;
      found = await _look(platform, result);
      if (over()) return;
      if (candidates.isEmpty && !kept && !_unnamed && !result._halfAsked) {
        _rememberSite(platform.site, {'none': _now().millisecondsSinceEpoch});
      }
    }
    if (found == null) {
      result
        ..state = DanmakuState.notFound
        ..show = result._candidates
            .where((one) => one.certain)
            .firstOrNull
            ?.show
        ..episode = null;
      return _changed();
    }
    final (one, place) = found;
    // A hand pick whose length came late is on screen already.
    if (result.picked &&
        result._parts.isNotEmpty &&
        result.episode?.id == place.episode.id &&
        result._lacks == place.lacks) {
      result.state = DanmakuState.found;
      return _changed();
    }
    result._lacks = place.lacks;
    await _take(platform, result, one.show, place.episode, place.doubt);
  }

  /// Whether another row has taken [result]'s place, as after a hand pick.
  bool _replaced(DanmakuResult result) =>
      _disposed || !identical(_results[result.site], result);

  Future<void> _take(
    DanmakuPlatform platform,
    DanmakuResult result,
    DanmakuShow show,
    DanmakuEpisode episode,
    DanmakuDoubt? doubt,
  ) async {
    result
      ..show = show
      ..episode = episode
      ..seconds = episode.seconds
      ..doubt = result.picked ? null : doubt;
    if (result.doubt != null) {
      result
        ..state = DanmakuState.unsure
        .._clear();
      return _changed();
    }
    if (await _load(platform, result)) _remember(result);
  }

  void _remember(DanmakuResult result) => _rememberSite(result.site, {
    'show': result.show!.toJson(),
    if (result._offset != 0) 'offset': result._offset,
    if (result._chosen.isNotEmpty) 'episodes': result._chosen,
    if (result.picked) 'picked': true,
  });

  /// Whether nothing else was found for [result] meanwhile.
  Future<bool> _load(DanmakuPlatform platform, DanmakuResult result) async {
    result._clear();
    final turn = result._turn;
    final length = result.seconds > 0
        ? result.seconds
        : _videoSeconds > 0
        ? _videoSeconds
        // What an episode mostly runs.
        : 1500;
    final parts = await platform.parts(result.show!, result.episode!, length);
    if (_replaced(result) || turn != result._turn) return false;
    result
      .._parts = parts
      ..state = DanmakuState.found;
    if (!result._stopgap) {
      for (final other in _results.values.where((r) => r._stopgap)) {
        other
          .._stopgap = false
          ..state = DanmakuState.unsure
          ..doubt = DanmakuDoubt.length
          .._clear();
      }
    }
    _pump(result);
    _changed();
    return true;
  }

  /// Says where the video plays, in the comments' own time.
  void playingAt(Duration position) {
    final seconds = position.inSeconds;
    final moved = seconds ~/ 20 != _position ~/ 20;
    _position = seconds;
    if (!moved) return;
    for (final platform in platforms) {
      final result = _results[platform.site];
      if (result == null) continue;
      if (result.state == DanmakuState.unreachable && result._again++ < 2) {
        result.state = DanmakuState.searching;
        _forgetFailedLookups();
        unawaited(_find(platform));
        continue;
      }
      result._away.forEach(result._failed.remove);
      result._away.clear();
      _pump(result);
    }
  }

  /// The video's length, which tells another cut of the episode apart, and
  /// which of several shows or halves it is.
  set videoLength(Duration length) {
    if (length.inSeconds == _videoSeconds) return;
    _videoSeconds = length.inSeconds;
    for (final platform in platforms) {
      final result = _results[platform.site];
      if (result == null || result._candidates.isEmpty) continue;
      // What is still searching or didn't answer comes to it by itself.
      final had = result.state == DanmakuState.found;
      if (!had &&
          result.state != DanmakuState.unsure &&
          result.state != DanmakuState.notFound) {
        continue;
      }
      final best = _best(result);
      if (had &&
          best != null &&
          best.$2.doubt == null &&
          best.$2.episode.id == result.episode?.id &&
          best.$2.lacks == result._lacks) {
        continue;
      }
      result.state = DanmakuState.searching;
      if (had && !result.picked) {
        // Its comments go at once, whatever is found instead.
        result._clear();
        _rememberSite(platform.site, null);
      }
      _changed(now: had);
      unawaited(
        _settle(platform, result)
            .catchError((Object error) => _failed(result, error))
            .then((_) => _takeNearest()),
      );
    }
  }

  /// Fetches what is due around the playhead.
  void _pump(DanmakuResult result) {
    if (_disposed || !result._shown) return;
    final now = _position + result._lacks;
    for (var i = 0; i < result._parts.length; i++) {
      if (result._fetching.length >= _atOnce) return;
      final part = result._parts[i];
      if (part.to <= now || part.from > now + _ahead) continue;
      if (result._loaded.containsKey(i) ||
          result._fetching.contains(i) ||
          (result._failed[i] ?? 0) > 1) {
        continue;
      }
      unawaited(_fetch(result, i));
    }
  }

  /// [comments] where this video has what they speak of, [lacks] seconds
  /// before the site's.
  static List<Danmaku> _placed(List<Danmaku> comments, int lacks) => lacks == 0
      ? comments
      : [
          for (final one in comments)
            if (one.time >= lacks) one.at(one.time - lacks),
        ];

  Future<void> _fetch(DanmakuResult result, int index) async {
    final parts = result._parts;
    result._fetching.add(index);
    try {
      final comments = await parts[index].fetch();
      if (_disposed || !identical(parts, result._parts)) return;
      result._loaded[index] = _placed(comments, result._lacks);
      _changed();
    } catch (error) {
      if (_disposed || !identical(parts, result._parts)) return;
      final failure = ServiceFailure.of(error);
      AppLogger.log('[danmaku] ${result.site.label} part $index: $failure');
      result
        .._failed[index] = (result._failed[index] ?? 0) + 1
        ..error = '$failure';
      if (failure.unreached) result._away.add(index);
      if (result._loaded.isEmpty &&
          result._fetching.length == 1 &&
          failure.trouble == ServiceTrouble.refused) {
        result.state = DanmakuState.refused;
      }
      _changed();
    } finally {
      if (identical(parts, result._parts)) {
        result._fetching.remove(index);
        _pump(result);
        if (result._fetching.isEmpty) _changed();
      }
    }
  }

  /// The first comments are told at once, later ones a few times a second.
  void _changed({bool now = false}) {
    _comments = null;
    if (_disposed) return;
    final first = !_drawn && _results.values.any((r) => r._loaded.isNotEmpty);
    if (now || first) {
      _drawn |= first;
      _later?.cancel();
      _later = null;
      return notifyListeners();
    }
    _later ??= Timer(const Duration(milliseconds: 300), () {
      _later = null;
      if (!_disposed) notifyListeners();
    });
  }

  DanmakuPlatform _platform(DanmakuSite site) =>
      platforms.firstWhere((p) => p.site == site);

  /// Switches a site's comments on or off for the series.
  void setOn(DanmakuSite site, bool on) => _choose(() {
    final off = _off;
    on ? off.remove(site.name) : off.add(site.name);
    _memory['off'] = off.toList();
    if (_results[site] case final result?) {
      result.on = on;
      _pump(result);
    }
  });

  /// Takes an unsure match after all, as if picked by hand.
  Future<void> use(DanmakuSite site) async {
    final result = _results[site];
    if (result?.show == null || result?.episode == null) return;
    await pick(result!.show!, result.episode!);
  }

  /// Begins the search and waits for its rows, not for every site's answer.
  Future<void> _rows() async {
    unawaited(start());
    final q = await _query;
    if (_asked == null) _read(q);
  }

  /// Asks one site again, as after a refusal.
  Future<void> retry(DanmakuSite site) async {
    await _rows();
    _forgetFailedLookups();
    _results[site] = DanmakuResult(site)..on = !_off.contains(site.name);
    if ((_memory['sites'] as Map?)?[site.name] case {'none': _}) {
      _rememberSite(site, null);
    }
    _changed(now: true);
    await _find(_platform(site));
  }

  /// Searches every site again under [name], which the series keeps; an empty
  /// one goes back to the series' own.
  Future<void> searchAs(String name) => _askAnew(() {
    name.trim().isEmpty
        ? _memory.remove('name')
        : _memory['name'] = name.trim();
    _memory.remove('called');
    _searchedAs = null;
  });

  /// Looks for episode [number] in this one's place, and as far off in the
  /// series' other episodes.
  Future<void> askFor(int number) async {
    final own = (await _query).episode;
    if (own == null) return;
    await _askAnew(() {
      number == own ? _memory.remove('shift') : _memory['shift'] = number - own;
    });
  }

  Future<void> _askAnew(void Function() change) async {
    final q = await _query;
    if (_disposed) return;
    _read(q);
    change();
    _memory.remove('sites');
    _forgetFailedLookups();
    _keep();
    _read(q);
    if (!started) return start();
    for (final platform in platforms) {
      _results[platform.site] = DanmakuResult(platform.site)
        ..on = !_off.contains(platform.site.name);
    }
    _changed(now: true);
    await Future.wait([for (final platform in platforms) _find(platform)]);
    _changed(now: true);
  }

  /// The shows a site has for [title], typed by hand or the series' own: the
  /// one it names first, then its other seasons and what else bears the name,
  /// each in the site's own order.
  Future<List<DanmakuShow>> shows(DanmakuSite site, String title) async {
    final platform = _platform(site);
    final wanted = DanmakuWanted([title], 1, typed: title);
    int rank(DanmakuShow show) =>
        switch (wanted.rate(show.title, year: show.year)) {
          (far: final int far, doubt: null) => far,
          (far: _?, doubt: DanmakuDoubt.season) => 10,
          _ => wanted.holds(show.title) ? 11 : 12,
        };
    final found = <String, DanmakuShow>{};
    for (final name in {title, ?wanted.seasonQuery, ?wanted.plainQuery}) {
      final beside = _beside(platform, name);
      try {
        for (final show in [...await platform.search(name), ...await beside]) {
          found.putIfAbsent(show.id, () => show);
        }
      } catch (_) {
        if (found.isEmpty) rethrow;
      }
      if (found.values.any((show) => rank(show) < 10)) break;
    }
    return found.values.sortedByCompare(rank, (a, b) => a - b);
  }

  /// The episodes of [show] for a hand to pick from: those around the one that
  /// plays as soon as they are there, then all there are.
  Stream<List<DanmakuEpisode>> episodesOf(DanmakuShow show) async* {
    await _rows();
    final platform = _platform(show.site), issue = _asked?.issue;
    final around = switch (_asked?.episode) {
      // Bilibili's whole list is one answer.
      final number?
          when show.isA != ShowKind.variety &&
              show.site != DanmakuSite.bilibili =>
        number + _offsetOf(show),
      _ => null,
    };
    final near = await platform.episodes(show, around: around, issue: issue);
    final whole = around == null && issue == null;
    if (whole || near.isNotEmpty) yield _inOrder(show, near);
    if (whole) return;
    try {
      final all = await platform.episodes(show);
      final ids = {for (final e in all) e.id};
      final more = near.where((e) => !ids.contains(e.id));
      yield _inOrder(show, [...all, ...more]);
    } catch (error) {
      if (near.isEmpty) rethrow;
      AppLogger.log('[danmaku] all of ${platform.site.label}: $error');
    }
  }

  /// A series by its numbers, issues by their days, what has none behind them.
  static List<DanmakuEpisode> _inOrder(
    DanmakuShow show,
    List<DanmakuEpisode> list,
  ) {
    if (show.numbers(list)) {
      return list.sortedBy<num>((e) => e.number ?? double.infinity);
    }
    // Of one day's rows a list that begins with the newest has the last first.
    final days = [for (final e in list) ?e.day];
    final falls = days.isNotEmpty && days.first.isAfter(days.last);
    return (falls ? list.reversed : list).sortedBy(
      (e) => e.day ?? DateTime.utc(9999),
    );
  }

  /// How far the numbers of [show] were set off by hand.
  int _offsetOf(DanmakuShow show) => switch (_results[show.site]) {
    final result? when result.show?.id == show.id => result._offset,
    _ => 0,
  };

  /// The one of [episodes] of [show], which was picked by hand, that is this
  /// one, though perhaps in another cut.
  DanmakuEpisode? fitting(DanmakuShow show, List<DanmakuEpisode> episodes) {
    if (_asked == null) return null;
    final place = placeOf(
      episodes,
      _asked!,
      show: show,
      seconds: _videoSeconds,
      offset: _offsetOf(show),
    );
    return place?.doubt == DanmakuDoubt.issue ? null : place?.episode;
  }

  /// Where in [episodes] to look for this one, where none is surely it: at its
  /// number, or at the day nearest to its own.
  int nearestTo(List<DanmakuEpisode> episodes) {
    final day = _asked?.issue?.fullDay, number = _asked?.episode;
    int? far(DanmakuEpisode e) => day != null
        ? e.day?.difference(day).inDays.abs()
        : number == null || e.number == null
        ? null
        : (e.number! - number).abs();
    var at = 0;
    int? least;
    for (final (i, episode) in episodes.indexed) {
      if (far(episode) case final apart? when apart < (least ?? apart + 1)) {
        (at, least) = (i, apart);
      }
    }
    return at;
  }

  /// Takes [episode] of [show], which wins from now on; how far its number is
  /// from the series' own is kept for the other episodes. The sites that have
  /// not found it are asked for the show by the name it has here, and for what
  /// was [typed].
  Future<void> pick(
    DanmakuShow show,
    DanmakuEpisode episode, {
    String? typed,
  }) async {
    await _rows();
    final number = _asked!.episode, theirs = episode.number;
    final platform = _platform(show.site);
    final named = typed != null && typed.trim().isNotEmpty;
    // A special's show is not the series'.
    final another =
        (named || !(_results[show.site]?._certain(show) ?? false)) &&
        (number != null || film || anIssue);
    final before = (_memory['sites'] as Map?)?[show.site.name] as Map?;
    final result = DanmakuResult(show.site)
      ..picked = true
      ..on = true
      ..show = show
      ..episode = episode
      ..seconds = episode.seconds
      .._offset = number == null || theirs == null ? 0 : theirs - number
      .._chosen = {
        if ((before?['show'] as Map?)?['id'] == show.id)
          ...?(before?['episodes'] as Map?)?.cast<String, dynamic>(),
        ?_place: episode.id,
      };
    _results[show.site] = result;
    _choose(() {
      if (named) _memory['name'] = typed.trim();
      if (another) _memory['called'] = firstName(show.title);
      _memory['off'] = (_off..remove(show.site.name)).toList();
    });
    // Whether or not its comments arrive.
    _remember(result);
    if (another) _askOthers(show.site);
    try {
      final framed = await _framed(platform, show, episode);
      if (_replaced(result)) return;
      result._lacks = lacksOf(framed, _videoSeconds);
      await _take(platform, result, show, framed, null);
    } catch (error) {
      result
        ..state = DanmakuState.refused
        ..error = '$error';
    }
    _changed(now: true);
  }

  /// Asks the sites but [but] again that have not surely found the episode.
  void _askOthers(DanmakuSite but) {
    for (final platform in platforms) {
      final site = platform.site;
      if (site == but || (_results[site]?.picked ?? false)) continue;
      if (_results[site]?.state
          case DanmakuState.searching ||
              DanmakuState.unsure ||
              DanmakuState.notFound) {
        _rememberSite(site, null);
        _results[site] = DanmakuResult(site)..on = !_off.contains(site.name);
        unawaited(_find(platform));
      }
    }
    _changed(now: true);
  }

  /// Drops what was picked for [site] and searches it again by the series' own
  /// names.
  Future<void> forget(DanmakuSite site) async {
    await _rows();
    _rememberSite(site, null, byHand: true);
    _memory.remove('called');
    _keep();
    await retry(site);
  }

  /// Every part of every site that surely fits, for a download.
  Future<List<Danmaku>> everything() async {
    await start();
    await Future.wait([
      for (final result in _results.values.where((r) => r._shown))
        () async {
          var next = 0;
          Future<void> worker() async {
            while (next < result._parts.length) {
              final i = next++;
              if (result._loaded.containsKey(i)) continue;
              // Twice, as a download is not come back to.
              for (var again = false; ; again = true) {
                try {
                  result._loaded[i] = _placed(
                    await result._parts[i].fetch(),
                    result._lacks,
                  );
                  break;
                } catch (error) {
                  AppLogger.log('[danmaku] ${result.site.label}: $error');
                  if (again) {
                    _partFailed = true;
                    break;
                  }
                }
              }
            }
          }

          await Future.wait([for (var i = 0; i < _atOnce; i++) worker()]);
        }(),
    ]);
    _comments = null;
    return [...comments]..sort((a, b) => a.time.compareTo(b.time));
  }

  @override
  void dispose() {
    _disposed = true;
    _later?.cancel();
    super.dispose();
  }
}
