import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/anime_screenshot_sheet.dart';

void main() {
  test('a Chinese or Japanese title stays readable', () {
    expect(
      screenshotFileName(
        '进击的巨人',
        '第 3 话',
        const Duration(minutes: 5, seconds: 7),
      ),
      '进击的巨人 第 3 话 - 00-05-07',
    );
  });

  test('only what a file name cannot hold is replaced', () {
    expect(
      screenshotFileName(
        'Re:Zero',
        'Ep 1/2?',
        const Duration(hours: 1, minutes: 2, seconds: 3, milliseconds: 456),
      ),
      'Re_Zero Ep 1_2_ - 01-02-03',
    );
  });
}
