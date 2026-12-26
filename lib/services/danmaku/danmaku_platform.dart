import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/show_issue.dart';
import 'package:mangayomi/services/show_kind.dart';

/// The sites comments are looked for on.
enum DanmakuSite {
  bilibili('Bilibili'),
  tencent('Tencent Video'),
  iqiyi('iQIYI'),
  mango('Mango TV'),
  youku('Youku');

  const DanmakuSite(this.label);
  final String label;
}

/// A show on a site. [data] is what finds its episodes again.
class DanmakuShow {
  const DanmakuShow({
    required this.site,
    required this.id,
    required this.title,
    this.kind = '',
    this.year,
    this.episodeCount,
    this.cover = '',
    this.data = const {},
    this.listed,
  });

  factory DanmakuShow.fromJson(DanmakuSite site, Map json) => DanmakuShow(
    site: site,
    id: '${json['id']}',
    title: '${json['title']}',
    kind: '${json['kind'] ?? ''}',
    year: (json['year'] as num?)?.toInt(),
    cover: '${json['cover'] ?? ''}',
    data: (json['data'] as Map?)?.cast<String, dynamic>() ?? const {},
  );

  final DanmakuSite site;
  final String id;
  final String title;

  /// As the site names it: 电视剧, 动漫, 电影, 综艺.
  final String kind;
  final int? year, episodeCount;

  /// Its poster's address, empty where the search names none.
  final String cover;
  final Map<String, dynamic> data;

  /// Its episodes, where the search names them all already.
  final List<DanmakuEpisode>? listed;

  ShowKind? get isA => showKindOf(kind.split(RegExp('[·,/ ]+')));

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    if (kind.isNotEmpty) 'kind': kind,
    'year': ?year,
    if (cover.isNotEmpty) 'cover': cover,
    if (data.isNotEmpty) 'data': data,
  };

  /// Whether [list], its episodes, go by their numbers and not by their days.
  bool numbers(List<DanmakuEpisode> list) =>
      isA != ShowKind.variety &&
      list.where((e) => e.number != null).length * 2 > list.length;
}

/// One episode of a [DanmakuShow].
class DanmakuEpisode {
  const DanmakuEpisode({
    this.number,
    required this.id,
    this.title = '',
    this.day,
    this.seconds = 0,
    this.begins = 0,
    this.ends = 0,
    this.data = const {},
  });

  /// Null for a film, and for an issue of a variety show, which its [title]
  /// and [day] tell apart.
  final int? number;
  final String id;

  /// What the site calls it: 第3期（上）：…, or what an episode is about.
  final String title;

  /// The day it came out, at midnight UTC.
  final DateTime? day;

  /// Its length, 0 where the list doesn't say.
  final int seconds;

  /// Where its opening is over and where its ending starts, 0 where the site
  /// doesn't say.
  final int begins, ends;
  final Map<String, dynamic> data;

  DanmakuEpisode timed({int? seconds, int? begins, int? ends}) =>
      DanmakuEpisode(
        number: number,
        id: id,
        title: title,
        day: day,
        seconds: seconds ?? this.seconds,
        begins: begins ?? this.begins,
        ends: ends ?? this.ends,
        data: data,
      );
}

/// The comments of the seconds [from] to [to], fetched when they are due.
class DanmakuPart {
  const DanmakuPart(this.from, this.to, this.fetch);
  final int from, to;
  final Future<List<Danmaku>> Function() fetch;
}

/// One site's search, episode lists and comments.
abstract class DanmakuPlatform {
  DanmakuPlatform(this.net);

  final ServiceNet net;
  DanmakuSite get site;

  /// Where its requests go, for connections opened ahead.
  List<String> get hosts;

  /// The shows the site finds for [name], in its own order.
  Future<List<DanmakuShow>> search(String name);

  /// Its shows for [name] that another site's search names, asked where
  /// [search] finds none that surely fits.
  Future<List<DanmakuShow>> searchBeside(String name) async => const [];

  /// The episodes of [show] without previews: at least those around episode
  /// [around], or all there are, at least what may be [issue].
  Future<List<DanmakuEpisode>> episodes(
    DanmakuShow show, {
    int? around,
    ShowIssue? issue,
  });

  /// [episode] with its length, where the list didn't say it.
  Future<DanmakuEpisode> measured(DanmakuEpisode episode) async => episode;

  /// [episode] with its opening and ending, which some sources cut off.
  Future<DanmakuEpisode> framed(
    DanmakuShow show,
    DanmakuEpisode episode,
  ) async => episode;

  /// The comments of [episode] in parts, its length taken as [seconds] where
  /// the site names none.
  Future<List<DanmakuPart>> parts(
    DanmakuShow show,
    DanmakuEpisode episode,
    int seconds,
  );
}

final _episodeNumber = RegExp(
  r'^\s*(?:([0-9]{1,4})\s*$|第\s*([0-9]{1,4})\s*[集话話回])|'
  r'第\s*([0-9]{1,4})\s*[集话話回]\s*$',
);

/// The number in 12, 第1集：小粒英雄 and 人之初 第01集; null for an issue's 第1期.
int? numberIn(String label) {
  final m = _episodeNumber.firstMatch(label);
  return m == null ? null : int.parse((m[1] ?? m[2] ?? m[3])!);
}

final _day = RegExp(
  r'^\s*((?:199|20[0-9])[0-9])-?([01][0-9])-?([0-3][0-9])(?![0-9])',
);

/// The day that 2026-12-20 00:00:00 and 20261220 begin with, at midnight UTC;
/// 1970-01-01 is how a site says none.
DateTime? dayIn(Object? text) {
  final m = _day.firstMatch('$text');
  return m == null
      ? null
      : DateTime.utc(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
}

/// The seconds of 1:12:30.
int clockSeconds(String text) => text
    .split(':')
    .fold(0, (total, part) => total * 60 + (int.tryParse(part) ?? 0));
