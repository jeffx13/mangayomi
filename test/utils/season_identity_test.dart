import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// Reported after updating 0.8.6 -> 0.8.9: whole seasons disappearing.
///
/// On AniWorld, "Clevatess" has season 1 with 12 episodes and season 2 with 8,
/// and only season 1 survived a library update. "Code Geass" has 12 films plus
/// 25 episodes in each of two seasons, and only season 2 survived.
///
/// Both are the same fault. The key deciding whether two chapters are the same
/// chapter was built from the episode number alone, so season 2 episode 1 was
/// season 1 episode 1, and whichever arrived second was skipped before it
/// reached the library. Which half survives depends only on the order the
/// source lists them in, which is why two shows lost opposite halves.
void main() {
  final recognition = ChapterRecognition();

  String? identity(String show, String name, [String? scanlator]) =>
      recognition.chapterIdentityKey(show, name, scanlator);

  group('a season is part of a chapter identity', () {
    test('the same episode number in two seasons is two chapters', () {
      expect(
        identity('Clevatess', 'Staffel 1 Folge 1'),
        isNot(identity('Clevatess', 'Staffel 2 Folge 1')),
      );
    });

    test('a shorter second season survives the first', () {
      // Clevatess: 12 then 8. The 8 collided and vanished.
      final keys = <String?>{
        for (var e = 1; e <= 12; e++)
          identity('Clevatess', 'Staffel 1 Folge $e'),
        for (var e = 1; e <= 8; e++)
          identity('Clevatess', 'Staffel 2 Folge $e'),
      };
      expect(keys, hasLength(20));
    });

    test('two full seasons of the same length both survive', () {
      // Code Geass: 25 and 25. One of them vanished entirely.
      final keys = <String?>{
        for (var e = 1; e <= 25; e++)
          identity('Code Geass', 'Season 1 Episode $e'),
        for (var e = 1; e <= 25; e++)
          identity('Code Geass', 'Season 2 Episode $e'),
      };
      expect(keys, hasLength(50));
    });

    test('de-duplication within one season still works', () {
      // Or this trades one bug for another.
      expect(
        identity('Clevatess', 'Staffel 1 Folge 3'),
        identity('Clevatess', 'Staffel 1 Folge 3'),
      );
    });
  });

  group('a volume is part of a chapter identity', () {
    // Web novels number chapters again in each volume. The volume's number
    // was read as the chapter's ("第1卷 第5章" was chapter 1), so a volume
    // kept one chapter, and Vol. 2's Chapter 1 was Vol. 1's.
    (int, double?) parsed(String name) =>
        recognition.rawSeasonAndNumber('Book', name);

    test(
      'a CJK volume numbers like a season, its chapter marker the chapter',
      () {
        expect(parsed('第1卷 第5章 风起'), (1, 5.0));
        expect(parsed('第3巻 第12話'), (3, 12.0));
        expect(parsed('1권 5화'), (1, 5.0));
        expect(parsed('第5話'), (0, 5.0));
      },
    );

    test('every chapter of two volumes survives', () {
      final keys = <String?>{
        for (var c = 1; c <= 10; c++) identity('Book', '第1卷 第$c章'),
        for (var c = 1; c <= 10; c++) identity('Book', '第2卷 第$c章'),
        for (var c = 1; c <= 3; c++) identity('Book', 'Vol.1 Ch.$c'),
        for (var c = 1; c <= 3; c++) identity('Book', 'Vol.2 Ch.$c'),
      };
      expect(keys, hasLength(26));
    });

    test('a revised upload is still its chapter', () {
      expect(identity('Book', 'Chapter 5 v2'), identity('Book', 'Chapter 5'));
    });

    test('a name that is only a volume keeps the volume as its number', () {
      expect(parsed('第2巻'), (0, 2.0));
      expect(parsed('3권'), (0, 3.0));
    });

    test('a number before a CJK chapter marker is the chapter', () {
      // A translation that keeps the original's per-volume marker after its own
      // running number: two volumes' 第5章 are two chapters.
      expect(parsed('Chapter 125 – 第5章'), (0, 125.0));
      expect(
        identity('Book', 'Chapter 125 – 第5章'),
        isNot(identity('Book', 'Chapter 5 – 第5章')),
      );
    });

    test('a volume is a number: Vol.01 is Vol.1', () {
      expect(identity('Book', 'Vol.01 Ch.3'), identity('Book', 'Vol.1 Ch.3'));
    });
  });

  test('the number that names the chapter, in digits or Chinese numerals', () {
    for (final (name, season, number) in [
      ('第一百二十三章 归来', 0, 123.0),
      ('第一章 重生在2008年', 0, 1.0),
      ('第十章 2008年的冬天', 0, 10.0),
      ('第一千零五十章', 0, 1050.0),
      ('第两百章', 0, 200.0),
      ('第一万二千三百四十五章', 0, 12345.0),
      ('第二零章', 0, 20.0),
      ('十二章 风起', 0, 12.0),
      ('第十二章 第一回合', 0, 12.0),
      ('第二卷 第五章 风起', 2, 5.0),
      ('卷二 第五章', 2, 5.0),
      ('第3章 第一部分', 0, 3.0),
      ('第二季 第3集', 2, 3.0),
      ('2부 5화', 2, 5.0),
      ('시즌2 5화', 2, 5.0),
      ('3화 처음부터 2부터', 0, 3.0),
      ('第１２話　始まり', 0, 12.0),
      // Its title counts the episodes of another story.
      ('Chapter 499: Episode 95 - The End', 0, 499.0),
      ('Episode 12 (ch. 40-42)', 0, 12.0),
      ('Book 3 Chapter 5', 0, 5.0),
      ('Tome 2 Chapitre 7', 0, 7.0),
      ('Chapter 10a', 0, 10.1),
      ('Vol.1Ch.3', 0, 3.0),
    ]) {
      expect(recognition.rawSeasonAndNumber('Book', name), (
        season,
        number,
      ), reason: name);
    }
    expect(recognition.rawSeasonAndNumber('Book', '楔子'), (0, null));
  });

  test('a source\'s rows are one chapter only under one name', () {
    String? same(String name, [String? scanlator]) =>
        recognition.sameChapterKey('Book', name, scanlator);
    expect(same('Side Story 1'), isNot(same('Chapter 1: Prologue')));
    expect(same('Chapter 39 (1)'), isNot(same('Chapter 39 (2)')));
    expect(same('Chapter 1.5'), isNot(same('Chapter 15')));
    expect(same('Chapter 5 - The End'), same('chapter 5: the end!'));
    expect(same('Chapter 5', 'A'), isNot(same('Chapter 5', 'B')));
    expect(same('Prologue'), isNull);
  });

  group('Spanish season and episode names', () {
    // Cuevana names episodes "T1 - Episodio 3". Neither word was recognised,
    // so the first bare number, the season, became the episode: every
    // episode of a season was episode 1 and all but one were dropped. Loki
    // showed two episodes, one per season.
    (int, double?) parsed(String name) =>
        recognition.rawSeasonAndNumber('Loki', name);

    test('"T" is a season and "Episodio" an episode', () {
      expect(parsed('T1 - Episodio 3'), (1, 3.0));
      expect(parsed('T2 - Episodio 6'), (2, 6.0));
    });

    test('two seasons of Loki keep all their episodes', () {
      final keys = <String?>{
        for (var e = 1; e <= 6; e++) identity('Loki', 'T1 - Episodio $e'),
        for (var e = 1; e <= 6; e++) identity('Loki', 'T2 - Episodio $e'),
      };
      expect(keys, hasLength(12));
    });

    test('words merely containing a "t" are not seasons', () {
      expect(parsed('Part 2'), (0, 2.0));
      expect(parsed('Chapter 12'), (0, 12.0));
    });
  });

  group('what the key refuses to answer', () {
    test('a name with no number is not an identity', () {
      // Otherwise every Special is the same chapter as every other one, which
      // is the same bug in a different shape.
      expect(identity('Code Geass', 'Special'), isNull);
      expect(identity('Code Geass', 'Prologue'), isNull);
    });

    test('decimal chapters stay apart', () {
      expect(
        identity('One Piece', 'Chapter 12'),
        isNot(identity('One Piece', 'Chapter 12.5')),
      );
    });

    test('the scanlator separates releases, and is optional', () {
      expect(
        identity('One Piece', 'Chapter 12', 'A'),
        isNot(identity('One Piece', 'Chapter 12', 'B')),
      );
      // Omitted when deciding whether read state carries over: the same
      // episode from another group is still that episode.
      expect(
        identity('One Piece', 'Chapter 12'),
        identity('One Piece', 'Chapter 12'),
      );
    });
  });
}
