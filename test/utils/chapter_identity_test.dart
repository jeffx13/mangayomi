import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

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
      expect(
        identity('Clevatess', 'Staffel 1 Folge 3'),
        identity('Clevatess', 'Staffel 1 Folge 3'),
      );
    });
  });

  group('a volume is part of a chapter identity', () {
    // Web novels number chapters again in each volume: "第1卷 第5章" is chapter 5,
    // and Vol. 2's Chapter 1 is not Vol. 1's.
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
      ('第2期 第5話', 2, 5.0),
      ('第二期 第12話 決戦', 2, 12.0),
      ('2기 5화', 2, 5.0),
      ('第11期', 0, 11.0),
      ('第3期下', 0, 3.0),
    ]) {
      expect(recognition.rawSeasonAndNumber('Book', name), (
        season,
        number,
      ), reason: name);
    }
    expect(recognition.rawSeasonAndNumber('Book', '楔子'), (0, null));
  });

  test('two in one count to the last, a part stays its chapter\'s', () {
    for (final (name, season, number) in [
      ('第179-180集', 0, 180.0),
      ('第01-02集', 0, 2.0),
      ('第二季 第12~13集', 2, 13.0),
      ('EP12-13', 0, 13.0),
      ('S01E01-E02', 1, 2.0),
      ('Episode 1-2', 0, 2.0),
      ('Chapter 40-41', 0, 41.0),
      ('第1-2話', 0, 1.2),
      ('Chapter 5-8', 0, 5.8),
      ('Chapter 12-5', 0, 12.5),
      ('2026-10-11', 0, null),
    ]) {
      expect(recognition.rawSeasonAndNumber('Book', name), (
        season,
        number,
      ), reason: name);
    }
  });

  test('a day, a video\'s height and an extra\'s count are no numbers', () {
    for (final (name, number) in [
      ('2024年3月20日道歉信', null),
      ('回顾特辑 · 9月21日', null),
      ('0730期', null),
      ('2024.03.20 直播', null),
      ('576P', null),
      ('4K', null),
      ('SP2', null),
      ('第1111期', 1111.0),
      ('第0730期', 730.0),
      ('第11期', 11.0),
      ('720P 第5集', 5.0),
      ('SP2 第3话', 3.0),
      ('Chapter 2024', 2024.0),
      ('1080', 1080.0),
    ]) {
      expect(
        recognition.rawSeasonAndNumber('Book', name).$2,
        number,
        reason: name,
      );
    }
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
    // Cuevana names episodes "T1 - Episodio 3": the first bare number is the
    // season.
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
      // Otherwise every Special is the same chapter as every other.
      expect(identity('Code Geass', 'Special'), isNull);
      expect(identity('Code Geass', 'Prologue'), isNull);
    });

    test('decimal chapters stay apart, though they sort together', () {
      final names = ['Chapter 12', 'Chapter 12.1', 'Chapter 12.5'];
      expect({for (final n in names) identity('One Piece', n)}, hasLength(3));
      expect({
        for (final n in names) recognition.parseChapterNumber('One Piece', n),
      }, hasLength(1));
    });

    test('an air date identifies nothing', () {
      // A variety show's main episode and that day's extras share the date.
      expect(identity('Show', '20261029(第3期下)'), isNull);
      expect(identity('Show', '20261029(第3期下纯享)'), isNull);
      expect(identity('Show', '第3期下'), isNotNull);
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
