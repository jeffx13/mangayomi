import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/read_aloud/speech_rules.dart';

SpeechRule plain(String f, String r) => SpeechRule(find: f, replace: r);
SpeechRule re(String f, String r) =>
    SpeechRule(find: f, replace: r, regex: true);

void main() {
  test('plain rules are literal and case-sensitive', () {
    final s = applySpeechRules(r'Dr. Who and dr. who $1', [
      plain('Dr.', 'Doctor'),
      plain(r'$1', r'$&'),
    ]);
    expect(s.text, r'Doctor Who and dr. who $&');
  });

  test('regex rules take groups, whole match and escaped dollars', () {
    expect(
      applySpeechRules('ab-cd', [re(r'(\w+)-(\w+)', r'$2 $1 [$&] $$ $5')]).text,
      r'cd ab [ab-cd] $ $5',
    );
    expect(applySpeechRules('x', [re('(y)?x', r'<$1>z')]).text, '<>z');
  });

  test('rules chain in order', () {
    expect(applySpeechRules('a', [plain('a', 'b'), plain('b', 'c')]).text, 'c');
    expect(applySpeechRules('a', [plain('b', 'c'), plain('a', 'b')]).text, 'b');
  });

  test('offsets before, inside and after a growing replacement', () {
    final s = applySpeechRules('I met Bob today', [plain('Bob', 'Robert')]);
    expect(s.text, 'I met Robert today');
    expect(s.sourceOffset(2), 2);
    expect(s.sourceOffset(6), 6); // span start
    expect(s.sourceOffset(8), 6); // inside
    expect(s.sourceOffset(12), 9); // just after: the space
    expect(s.sourceOffset(s.text.length), 'I met Bob today'.length);
  });

  test('offsets across a shrinking replacement and several matches', () {
    final s = applySpeechRules('aaa b aaa c', [plain('aaa', 'x')]);
    expect(s.text, 'x b x c');
    expect(s.sourceOffset(2), 4); // b
    expect(s.sourceOffset(4), 6); // second span
    expect(s.sourceOffset(6), 10); // c
  });

  test('deletions map to the text after them', () {
    final s = applySpeechRules('a[1]b', [re(r'\[\d\]', '')]);
    expect(s.text, 'ab');
    expect(s.sourceOffset(1), 4);
  });

  test("a book's decorations are not spoken, unless a rule names them", () {
    String said(String text, [List<SpeechRule> rules = const []]) =>
        applySpeechRules(text, rules).text.trim();
    expect(said('○ 一切的事情都从1328年开始'), '一切的事情都从1328年开始');
    expect(said('◆ 我们从一份档案开始'), '我们从一份档案开始');
    expect(said('※注意★'), '注意');
    expect(said('二○○八年，○○三号'), '二○○八年，○○三号');
    expect(said('❶ 第一'), '❶ 第一');
    for (final line in ['* * *', '＊＊＊', '———', '###', '◇◆◇']) {
      expect(said(line), isEmpty, reason: line);
    }
    expect(said('◆ 我们', [plain('◆', '第一节')]), '第一节 我们');
    expect(applySpeechRules('◆ 我们', const []).sourceOffset(1), 2);
  });

  test('offsets compose through chained rules, with Chinese text', () {
    final s = applySpeechRules('他叫阿尔法，住在北京。', [
      plain('阿尔法', 'Alpha'),
      plain('Alpha', 'A'),
      plain('北京', 'Beijing'),
    ]);
    expect(s.text, '他叫A，住在Beijing。');
    expect(s.sourceOffset(2), 2);
    expect(s.sourceOffset(3), 5); // the comma
    expect(s.sourceOffset(6), 8); // inside Beijing: span start 北
    expect(s.sourceOffset(s.text.length - 1), 10); // 。
  });

  test('a place and a word map both ways through the rules', () {
    // "Dr." is read "Doctor", "BJ" is read "Bei jing", "(x)" is not read.
    final s = applySpeechRules('Dr. Li (x) in BJ now', [
      plain('Dr.', 'Doctor'),
      plain('(x) ', ''),
      plain('BJ', 'Bei jing'),
    ]);
    expect(s.text, 'Doctor Li in Bei jing now');
    expect(s.spokenOffset(0), 0);
    expect(s.spokenOffset(4), 7); // Li
    expect(s.spokenOffset(8), 10); // inside what is not read: what follows
    expect(s.spokenOffset(17), s.text.indexOf('now'));
    String source((int, int) r) => 'Dr. Li (x) in BJ now'.substring(r.$1, r.$2);
    expect(source(s.sourceRange(0, 6)), 'Dr.');
    expect(source(s.sourceRange(7, 9)), 'Li');
    expect(source(s.sourceRange(13, 16)), 'BJ'); // Bei
    expect(source(s.sourceRange(17, 21)), 'BJ'); // jing
    expect(source(s.sourceRange(22, 25)), 'now');
  });

  test('unchanged text maps to itself and clamps', () {
    final s = applySpeechRules('hello', [plain('x', 'y')]);
    expect(s.text, 'hello');
    expect(s.sourceOffset(3), 3);
    expect(s.sourceOffset(99), 5);
    expect(s.sourceOffset(-1), 0);
  });

  test('invalid patterns, empty finds and disabled rules are skipped', () {
    final s = applySpeechRules('abc', [
      re('(', 'x'),
      plain('', 'x'),
      const SpeechRule(find: 'a', replace: 'z', enabled: false),
      plain('c', 'd'),
    ]);
    expect(s.text, 'abd');
    expect(validateSpeechPattern('('), isNotNull);
    expect(validateSpeechPattern(r'\d+'), isNull);
    expect(validateSpeechPattern(''), isNull);
  });

  test('zero-length regex matches change nothing and end', () {
    expect(applySpeechRules('abc', [re('x*', '-')]).text, 'abc');
    expect(applySpeechRules('abc', [re('^', '-')]).text, 'abc');
    expect(applySpeechRules('aab', [re('a*', '-')]).text, '-b');
  });

  test('a rule round-trips through JSON; bad JSON falls back', () {
    const r = SpeechRule(find: 'a', replace: 'b', regex: true, enabled: false);
    expect(SpeechRule.fromJson(r.toJson()), r);
    final d = SpeechRule.fromJson({'find': 3});
    expect(d, const SpeechRule(find: ''));
  });
}
