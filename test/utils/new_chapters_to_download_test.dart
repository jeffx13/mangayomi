import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

void main() {
  var nextId = 1;
  Chapter chapter(String name, String scanlator, {bool read = false}) =>
      Chapter(
        id: nextId++,
        mangaId: 1,
        name: name,
        url: '/$name/$scanlator',
        scanlator: scanlator,
      )..isRead = read;

  List<String> names(List<Chapter> list) => [
    for (final c in list) '${c.name}/${c.scanlator}',
  ];

  setUp(() => nextId = 1);

  test('a second group\'s copy of a chapter is not downloaded', () {
    final all = [
      chapter('Chapter 1', 'A'),
      chapter('Chapter 2', 'A'),
      chapter('Chapter 2', 'B'),
    ];
    final fresh = {all[1].id, all[2].id};
    expect(names(newChaptersToDownload('Test', all, fresh)), ['Chapter 2/A']);
  });

  test('a copy of a chapter already in the series is not downloaded', () {
    final all = [chapter('Chapter 1', 'A'), chapter('Chapter 1', 'B')];
    expect(newChaptersToDownload('Test', all, {all[1].id}), isEmpty);
  });

  test('every copy is downloaded when duplicates are not skipped', () {
    final all = [chapter('Chapter 2', 'A'), chapter('Chapter 2', 'B')];
    final fresh = {all[0].id, all[1].id};
    expect(
      newChaptersToDownload('Test', all, fresh, skipDuplicates: false),
      hasLength(2),
    );
  });

  test('a hidden scanlator is not downloaded and its copy gives way', () {
    final all = [chapter('Chapter 2', 'A'), chapter('Chapter 2', 'B')];
    final fresh = {all[0].id, all[1].id};
    expect(
      names(newChaptersToDownload('Test', all, fresh, hiddenScanlators: ['A'])),
      ['Chapter 2/B'],
    );
  });

  test('read chapters and chapters the update did not add are left out', () {
    final all = [
      chapter('Chapter 1', 'A'),
      chapter('Chapter 2', 'A', read: true),
      chapter('Chapter 3', 'A'),
    ];
    expect(names(newChaptersToDownload('Test', all, {all[1].id, all[2].id})), [
      'Chapter 3/A',
    ]);
  });
}
