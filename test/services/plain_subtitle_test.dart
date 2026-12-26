import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/subtitles/plain_subtitle.dart';

void main() {
  test('names, sounds, notes and dashes are left out', () {
    for (final (line, left) in [
      ('(door closes)', ''),
      ('[music]', ''),
      ('♪ ♪', ''),
      ('[TRAIN\nAPPROACHING]', ''),
      ('MAN: Wait for me.', 'Wait for me.'),
      ('MAN (ON PHONE): Wait.', 'Wait.'),
      ('- Who is it?\n- (SIGHS) Me.', 'Who is it?\nMe.'),
      ('♪ We are the champions ♪', 'We are the champions'),
      ('（ドアが開く音）', ''),
      ('（太郎）おはよう', 'おはよう'),
      ('［拍手］\n好的。', '好的。'),
      ('（脚步声）', ''),
    ]) {
      expect(plainSubtitle(line), left, reason: line);
    }
  });

  test('what is said stays', () {
    for (final line in [
      'She said: run.',
      'I saw him (yesterday) there.',
      '-5 degrees outside.',
      '...',
      '（どうしよう…）',
      '注意：前方有车。',
      '他昨天（星期一）走了。',
    ]) {
      expect(plainSubtitle(line), line, reason: line);
    }
  });
}
