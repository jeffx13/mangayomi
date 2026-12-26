import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/lines/word_at.dart';

void main() {
  Future<String?> word(String line, int at, [String? segmented]) async {
    final found = await wordAt(line, at, segment: (_, _) async => segmented);
    return found == null ? null : line.substring(found.$1, found.$2);
  }

  test('a word of a line is what stands between spaces and marks', () async {
    const line = "- I can't, the bag's too heavy!";
    expect(await word(line, 4), "can't");
    expect(await word(line, line.indexOf('heavy') + 4), 'heavy');
    expect(await word(line, 0), isNull, reason: 'a dash is no word');
    expect(await word(line, 3), isNull, reason: 'a space is none');
    expect(await word("'quoted' words", 2), 'quoted');
  });

  test('in Chinese the word around the letter, else the letter', () async {
    const line = '车厢已经开动了。';
    expect(await word(line, 3, '已经'), '已经');
    expect(await word(line, 3), '经');
    expect(await word(line, line.length - 1), isNull);
    expect(await word('看看 Frieren 吧', 5), 'Frieren');
  });
}
