import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/title/widgets/go_to_number_sheet.dart';

void main() {
  List<Chapter> named(List<String> names) => [
    for (final name in names) Chapter(mangaId: 1, name: name),
  ];

  test('a number leads to its chapter, or the nearest, in either order', () {
    final rows = named(['Chapter 1', 'Chapter 2', 'Chapter 5', 'Chapter 9']);
    for (final list in [rows, rows.reversed.toList()]) {
      String? go(double number) => nearestChapter('Show', list, number)?.name;
      expect(go(5), 'Chapter 5');
      expect(go(3), 'Chapter 2');
      expect(go(100), 'Chapter 9');
    }
  });

  test('with seasons it stays in the one asked for', () {
    final rows = named(['S1 E1', 'S1 E2', 'S2 E1', 'S2 E2']);
    expect(seasonsOf('Show', rows), [1, 2]);
    expect(nearestChapter('Show', rows, 2, season: 2)?.name, 'S2 E2');
    expect(nearestChapter('Show', rows, 2, season: 1)?.name, 'S1 E2');
  });

  test('where only the later seasons are named, the others are the first', () {
    final rows = named(['第1集', '第2集', '第2季 第1集', '第2季 第2集', '番外']);
    expect(seasonsOf('Show', rows), [1, 2]);
    expect(nearestChapter('Show', rows, 2, season: 1)?.name, '第2集');
    expect(nearestChapter('Show', rows, 2, season: 2)?.name, '第2季 第2集');
    expect(seasonsOf('Show', named(['第1集', '第2集', '番外'])), isEmpty);
  });
}
