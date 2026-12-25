import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/utils/chapter_order.dart';

/// The rows of a source that lists [names] newest first. "Chapter 1/B" is
/// group B's.
List<Chapter> _listed(List<String> names) {
  final rows = [
    for (final (i, name) in names.indexed)
      Chapter(
        id: i,
        mangaId: 1,
        name: name.split('/').first,
        scanlator: name.contains('/') ? name.split('/').last : '',
      ),
  ];
  setPlaces('Book', rows);
  return rows;
}

List<String> _names(Iterable<Chapter> chapters) => [
  for (final c in chapters)
    c.scanlator!.isEmpty ? c.name! : '${c.name}/${c.scanlator}',
];

/// The order a source that lists [story] newest first is read in.
List<String> _read(List<String> story) =>
    _names(ChapterOrder('Book', _listed(story.reversed.toList())).chapters);

void main() {
  // Names from novels on NovelBuddy, whose side stories took the place of
  // the first chapters.
  test('numbers that count from 1 again stay where the source lists them', () {
    for (final story in [
      [
        'Chapter 1: Prologue',
        'Chapter 2: Ive reincarnated inside of my novel [1]',
        'Chapter 3: Ive reincarnated inside of my novel [2]',
        for (var i = 4; i < 12; i++) 'Chapter $i: The Lock [$i]',
        'Chapter Epilogue — Effort’s never betray you [1]',
        'Chapter Epilogue — Effort’s never betray you [2]',
        'Chapter Epilogue — Effort’s never betray you [3]',
      ],
      [
        'Chapter 1 - When I Opened My Eyes (1)',
        'Chapter 2 - When I Opened My Eyes (2)',
        for (var i = 3; i < 12; i++) 'Chapter $i - Dark Blood ($i)',
        'Side Story 1 New Employee Kim Rok Soo (1)',
        'Side Story 1 New Employee Kim Rok Soo (2)',
        'Side Story 2-2: Our team leader-nim became trash! (2)',
        'Side Story 3-1: Don’t mess with the crown prince (1)',
        'Chapter 1Book 2: : It’s exploding. An incident is exploding ()',
        'Chapter 2Book : : It’s exploding. An incident is exploding (2)',
      ],
      [
        for (var v = 1; v < 4; v++)
          for (var c = 1; c < 6; c++) 'Book $v Chapter $c',
      ],
      [
        for (var i = 1; i < 6; i++) 'Prologue $i',
        for (var i = 1; i < 20; i++) 'Chapter $i',
      ],
    ]) {
      expect(_read(story), story);
    }
  });

  test('chapters without a number stay where the source lists them', () {
    for (final story in [
      ['Prologue', 'Chapter 1', 'Chapter 2', 'Interlude', 'Chapter 3', 'End'],
      // Few names hold a number: no count to go by.
      ['Rain', 'Room 101', 'Homecoming', 'The 7th Day', 'A Letter'],
    ]) {
      expect(_read(story), story);
    }
  });

  test('a chapter listed out of place goes by its number', () {
    expect(
      _read([
        for (final i in [1, 2, 3, 4, 6, 7, 8, 5]) 'Chapter $i',
      ]),
      [for (var i = 1; i < 9; i++) 'Chapter $i'],
    );
    // MangaDex lists the chapters of a volume before those of none.
    expect(
      _read([
        'Vol.15 Ch.114.1',
        'Vol.15 Ch.114.2',
        'Vol.15 Ch.115',
        for (var i = 2; i < 114; i++) ...['Ch.$i.1', 'Ch.$i.2'],
      ]),
      [
        for (var i = 2; i < 114; i++) ...['Ch.$i.1', 'Ch.$i.2'],
        'Vol.15 Ch.114.1',
        'Vol.15 Ch.114.2',
        'Vol.15 Ch.115',
      ],
    );
  });

  test('a source may list the first chapter first', () {
    final story = ['Chapter 1', 'Chapter 2', 'Side Story 1', 'Chapter 3'];
    expect(_names(ChapterOrder('Book', _listed(story)).chapters), story);
  });

  test('rows no source has placed go by number', () {
    final rows = [
      for (final (i, name) in ['Chapter 10', 'Chapter 2', 'Extra'].indexed)
        Chapter(id: i, mangaId: 1, name: name),
    ];
    expect(_names(ChapterOrder('Book', rows).chapters), [
      'Extra',
      'Chapter 2',
      'Chapter 10',
    ]);
  });

  test('one copy of a chapter is read, and every part of it', () {
    final story = [
      'Chapter 1/A',
      'Chapter 1/B',
      'Chapter 2: Saint Paul (1)/A',
      'Chapter 2: Saint Paul (2)/A',
      'Chapter 2/B',
      'Side Story 1/A',
      'Chapter 3/A',
      'Chapter 3 v2/A',
    ];
    final order = ChapterOrder('Book', _listed(story.reversed.toList()));
    expect(_names(order.withoutCopies(order.chapters)), [
      'Chapter 1/A',
      'Chapter 2: Saint Paul (1)/A',
      'Chapter 2: Saint Paul (2)/A',
      'Side Story 1/A',
      'Chapter 3/A',
    ]);
    final fromB = order.chapters.firstWhere((c) => c.scanlator == 'B');
    expect(_names(order.withoutCopies(order.chapters, current: fromB)), [
      'Chapter 1/B',
      'Chapter 2/B',
      'Side Story 1/A',
      'Chapter 3/A',
    ]);
  });

  test('a second version of an episode is a copy of it', () {
    for (final (a, b) in [
      ('Episode 1 (Sub)', 'Episode 1 (Dub)'),
      ('第01集 国语', '第01集 粤语'),
      ('Episode 1 1080p', 'Episode 1 720p'),
    ]) {
      final rows = _listed([b, a]);
      final order = ChapterOrder('Show', rows);
      expect(order.areCopies(rows.first, rows.last), isTrue, reason: a);
    }
  });
}
