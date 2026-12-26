import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/show_issue.dart';
import 'package:mangayomi/services/show_kind.dart';

void main() {
  test('an issue is read from what sources and sites call it', () {
    // Its number, its half, its day and what it is beside the issues.
    String read(String name, String show) {
      final issue = ShowIssue.read(name, show: show);
      return [
        issue.number ?? '-',
        if (issue.part.isNotEmpty) issue.part,
        if (issue.day case final day?)
          '${issue.yearless ? '' : '${day.year}.'}${day.month}.${day.day}',
        if (issue.extra) '+${issue.kind}',
      ].join(' ');
    }

    for (final (name, show, said) in const [
      ('第12期', '', '12'),
      ('先导片', '', '0'),
      ('1219期', '', '- 12.19'),
      ('20261219期：敖子逸送钟楚曦惊喜礼物', '', '- 2026.12.19'),
      ('第11期（下）：花少团打卡“世界尽头”的日出', '', '11 下'),
      ('第5期中（下）：柏涵思念星星失声痛哭', '', '5 中下'),
      ('第10期(四) 苏醒丞磊蒙眼接水', '', '10 四'),
      ('12案：夕晖档案之好梦影院（下）', '', '12 下'),
      ('第10期上中纯享', '', '10 上中 +纯享'),
      ('第5期特别加更', '', '5 +特别加更'),
      ('加更版第16期', '', '16 +加更'),
      ('抢先逛 · 12月25日', '', '- 12.25 +抢先逛'),
      ('坞的心头好 第10期：孟子义最爱的业态', '', '10 +坞的心头好'),
      ('种地吧4第32期下 十个勤天播种水稻', '种地吧第4季', '32 下'),
      ('大侦探 第十一季 12案上', '大侦探第十一季', '12 上'),
    ]) {
      expect(read(name, show), said, reason: name);
    }
  });

  test('a title is of the kind its genres name', () {
    expect(showKindOf(const ['真人秀', '综艺']), ShowKind.variety);
    expect(showKindOf(const ['科幻片']), ShowKind.film);
    expect(showKindOf(const ['国产剧', '古装']), ShowKind.series);
    expect(showKindOf(const ['纪录片']), ShowKind.documentary);
    expect(showKindOf(const ['喜剧', 'Drama']), isNull);
  });
}
