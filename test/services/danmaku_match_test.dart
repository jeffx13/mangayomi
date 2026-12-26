import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/danmaku/danmaku_match.dart';
import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/danmaku/danmaku_platform.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/show_issue.dart';
import 'package:mangayomi/services/show_kind.dart';

/// Rows as the sites list them: a number or null, the title, its day and its
/// length.
List<DanmakuEpisode> _rows(List<(int?, String, String, int)> rows) => [
  for (final (i, (number, title, day, seconds)) in rows.indexed)
    DanmakuEpisode(
      number: number,
      id: '$i',
      title: title,
      day: dayIn(day),
      seconds: seconds,
    ),
];

DanmakuShow _show(String title, String kind) =>
    DanmakuShow(site: DanmakuSite.tencent, id: '1', title: title, kind: kind);

void main() {
  /// The title of what is taken for [name], with what speaks against it.
  String taken(
    List<DanmakuEpisode> rows,
    String name, {
    String show = '心动的信号 第9季',
    String day = '',
    int seconds = 0,
    DanmakuDoubt? doubt,
  }) {
    final place = placeOf(
      rows,
      EpisodeQuery(
        names: [show],
        kind: ShowKind.variety,
        issue: ShowIssue.read(name, day: dayIn(day)),
      ),
      show: _show(show, '综艺'),
      doubt: doubt,
      seconds: seconds,
    );
    return [
      place?.episode.title.split('：').first ?? 'none',
      ?place?.doubt?.name,
    ].join(' ');
  }

  test('an issue is told by its number, its half, its day and its length', () {
    final rows = _rows(const [
      (null, '第5期上：双选邀约', '2026-08-31', 4455),
      (null, '第5期下：爱要勇敢一点', '2026-09-01', 3857),
      (null, '第5期加更上：崔译航自曝', '2026-09-03', 1387),
      (null, '第5期陪看下：星涵和思译互看告白', '2026-09-04', 2511),
      (null, '花絮特辑：眼神拉丝', '2026-09-04', 1161),
      (null, '花絮特辑：全员看电影', '2026-09-11', 1200),
    ]);
    expect(taken(rows, '第5期下'), '第5期下');
    expect(taken(rows, '第5期下', seconds: 3850), '第5期下');
    expect(taken(rows, '第5期下', seconds: 2000), '第5期下 length');
    expect(taken(rows, '0831期', day: '20260831'), '第5期上');
    expect(taken(rows, '第5期陪看下', day: '20260904'), '第5期陪看下');
    expect(taken(rows, '加更版 · 9月3日', day: '20260903'), '第5期加更上');
    expect(taken(rows, '花絮特辑 · 9月11日', day: '20260911'), '花絮特辑');
    expect(taken(rows, '第6期', day: '20260908'), 'none');
    // Another season's fifth issue.
    expect(
      taken(rows, '第5期下', seconds: 3850, doubt: DanmakuDoubt.season),
      '第5期下 season',
    );
  });

  test('a copy without its opening is the same episode, later by that', () {
    // 狂飙 39 at iQIYI, and what a source kept of it.
    const episode = DanmakuEpisode(number: 39, id: 'e', seconds: 2733);
    DanmakuPlace? at(DanmakuEpisode episode, int seconds) => placeOf(
      [episode],
      const EpisodeQuery(names: ['狂飙'], episode: 39, kind: ShowKind.series),
      show: _show('狂飙', '电视剧'),
      seconds: seconds,
    );
    expect(at(episode, 2501)!.doubt, DanmakuDoubt.length);
    expect(mayBeCut(episode, 2501), isTrue);
    final framed = episode.timed(begins: 92, ends: 2588);
    expect((at(framed, 2501)!.doubt, at(framed, 2501)!.lacks), (null, 92));
    // Without the ending alone, and another cut altogether.
    expect((at(framed, 2590)!.doubt, at(framed, 2590)!.lacks), (null, 0));
    expect(at(framed, 1800)!.doubt, DanmakuDoubt.length);
  });

  test('what frames an episode may differ, a preview is none', () {
    DanmakuPlace? at(int theirs, int seconds, [DanmakuDoubt? doubt]) => placeOf(
      [DanmakuEpisode(number: 15, id: 'e', seconds: theirs)],
      const EpisodeQuery(names: ['三体'], episode: 15, kind: ShowKind.series),
      show: _show('三体', '电视剧'),
      doubt: doubt,
      seconds: seconds,
    );
    expect(at(2730, 2600)!.doubt, isNull);
    expect(at(2730, 2508)!.doubt, DanmakuDoubt.length);
    expect(at(263, 2508), isNull);
    // Another name needs the very length.
    expect(at(2730, 2600, DanmakuDoubt.name), isNull);
    expect(at(2730, 2700, DanmakuDoubt.name)!.doubt, DanmakuDoubt.name);
  });

  test('an extra under another name is told by its length', () {
    final rows = _rows(const [
      (null, '第3期加更：王祖蓝李亚男爱情长跑', '2026-12-08', 1288),
      (null, '第4期：跑男团全员转行', '2026-12-12', 6980),
      (null, '第4期特别加更：蒲熠星是沙溢死忠粉', '2026-12-14', 622),
      (null, '第4期加更：张真源语出惊人', '2026-12-15', 1325),
    ]);
    String of(String name, int seconds, [String day = '']) =>
        taken(rows, name, show: '奔跑吧大湾区篇', seconds: seconds, day: day);
    expect(of('第4期会员版', 1326), '第4期加更');
    expect(of('第4期彩蛋', 622), '第4期特别加更');
    expect(of('1212期', 6966, '20261212'), '第4期');
    expect(of('第5期', 6354), 'none');
    // As long, but beside another issue.
    expect(of('第5期加更', 1300), '第4期加更 issue');
  });

  test('the other half is not taken, though it is nearly as long', () {
    final rows = _rows(const [(null, '第5期上：双选邀约', '2026-09-01', 5400)]);
    expect(taken(rows, '第5期下', seconds: 5600, day: '20260902'), 'none');
    expect(taken(rows, '第5期下', seconds: 5450, day: '20260901'), 'none');
    expect(taken(rows, '第5期上', seconds: 5600), '第5期上');
  });

  test('an issue of another day is another season\'s', () {
    final rows = _rows(const [(null, '第10期下：收官', '2025-07-17', 5400)]);
    String of(String day) => taken(
      rows,
      '第10期下',
      day: day,
      seconds: 5350,
      doubt: DanmakuDoubt.season,
    );
    expect(of('20260717'), 'none');
    expect(of('20250717'), '第10期下');
    expect(of(''), '第10期下 season');
  });

  test('a film is told from its trailers and from its second part', () {
    final rows = _rows(const [
      (null, '流浪地球2', '', 10391),
      (null, '流浪地球2 终极预告', '', 150),
    ]);
    const film = EpisodeQuery(names: ['流浪地球2'], film: true, alone: true);
    DanmakuPlace? at(int seconds, [DanmakuDoubt? doubt]) => placeOf(
      rows,
      film,
      show: _show('流浪地球2', '电影'),
      doubt: doubt,
      seconds: seconds,
    );
    // Without its closing credits.
    expect((at(9996)!.episode.id, at(9996)!.doubt), ('0', null));
    expect(at(0)!.episode.id, '0');
    expect(at(5400)!.doubt, DanmakuDoubt.length);
    expect(at(10391, DanmakuDoubt.season), isNull);
    expect(holdsAsked(film, ShowKind.film), isTrue);
    expect(holdsAsked(film, ShowKind.series), isNull);
  });

  test('names are told apart by season, year and what stands behind', () {
    (bool, DanmakuDoubt?) judged(
      String own,
      String theirs, {
      int season = 1,
      int? year,
      int? siteYear,
      String beside = '',
    }) => DanmakuWanted(
      [own],
      season,
      year: year,
      beside: beside,
    ).judge(theirs, year: siteYear);

    for (final (own, theirs) in const [
      ('风味人间 第五季', '风味人间5·香料传奇'),
      ('花儿与少年第8季', '花儿与少年 第八季'),
      ('后宫甄嬛传', '甄嬛传(别名:后宫甄嬛传)'),
      ('你好星期六2026', '你好，星期六'),
      ('山海情', '山海情 原声版'),
      ('奔跑吧大湾区篇', '奔跑吧·大湾区篇'),
      ('现在就出发 S4', '现在就出发 第4季'),
    ]) {
      expect(judged(own, theirs), (true, null), reason: '$own, $theirs');
    }
    expect(judged('流浪地球', '流浪地球2'), (true, DanmakuDoubt.season));
    expect(judged('奔跑吧', '奔跑吧大湾区篇'), (true, DanmakuDoubt.name));
    expect(judged('庆余年 第二季', '庆余年 第二季 番外').$1, isFalse);
    expect(judged('再见爱人4', '再见爱人4 纯享版').$1, isFalse);
    expect(judged('再见爱人4', '再见爱人4 纯享版', beside: '舞台纯享'), (true, null));
    expect(DanmakuWanted(['现在就出发4'], 1).seasonQuery, '现在就出发 第4季');
    // A show of every year, by the year its issue aired.
    expect(judged('歌手', '歌手2024', year: 2024), (true, null));
    expect(judged('歌手', '歌手2024', year: 2026), (true, DanmakuDoubt.season));
  });
}
