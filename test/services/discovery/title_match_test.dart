import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/discovery/title_match.dart';

/// Sources and databases disagree about punctuation, romanization and how much
/// of a subtitle to keep: the first hit may be another series.
void main() {
  group('normalising', () {
    test('case and punctuation do not count', () {
      expect(normalizeTitle('Chainsaw Man!'), 'chainsaw man');
      expect(normalizeTitle('Re:Zero'), 're zero');
      expect(normalizeTitle('  Spy x  Family  '), 'spy x family');
    });

    test('a script without spaces survives as one token', () {
      // Erasing it would score every Japanese title as empty.
      expect(normalizeTitle('チェンソーマン'), 'チェンソーマン');
    });
  });

  group('folding', () {
    test(
      'full-width forms, accents and curly quotes match their plain form',
      () {
        for (final (a, b) in [
          ('Pokémon', 'Pokemon'),
          ('ONE PIECE！', 'ONE PIECE'),
          ('Re：Zero', 'Re:Zero'),
          ('Fate／stay night', 'Fate/stay night'),
          ('ＯＮＥ　ＰＩＥＣＥ', 'ONE PIECE'),
          ('Frieren Beyond Journey’s End', "Frieren: Beyond Journey's End"),
        ]) {
          expect(titleSimilarity(a, b), 1, reason: '$a / $b');
        }
      },
    );
  });

  group('the show a title names', () {
    test('its season and part count, however they are written', () {
      for (final (a, b) in [
        ('进击的巨人第3季', '进击的巨人 第三季'),
        ('SPY x FAMILY Season 2', 'Spy x Family 2nd Season'),
        ('Spy x Family S2', 'SPY x FAMILY Season 2'),
        ('SAKAMOTO DAYS 第2クール', 'Sakamoto Days Part 2'),
        ('葬送的芙莉莲（国语）', '葬送的芙莉莲'),
      ]) {
        expect(showKey(a), showKey(b), reason: '$a / $b');
      }
      for (final (a, b) in [
        ('进击的巨人', '进击的巨人 第二季'),
        ('Sakamoto Days', 'Sakamoto Days Part 2'),
        ('Spy x Family Part 2', 'Spy x Family Season 2'),
      ]) {
        expect(showKey(a), isNot(showKey(b)), reason: '$a / $b');
      }
    });

    test('the language of a dub is no part of its name', () {
      expect(withoutDub('Frieren (Dub)'), 'Frieren');
      expect(withoutDub('斗破苍穹 中配版'), '斗破苍穹');
      expect(withoutDub('国语'), '国语', reason: 'nothing else is left');
    });
  });

  test('an English name is told from a romanised one', () {
    for (final (names, english) in [
      (
        ['Fanren Xiu Xian Chuan 4th Season', "A Mortal's Journey Season 4"],
        "A Mortal's Journey Season 4",
      ),
      (
        ['喜羊羊', 'Quanzhi Gaoshou: Tebie Pian', 'Perfect World'],
        'Perfect World',
      ),
      (['Isekai demo Bunan ni Ikitai Shoukougun', 'Hitori no Shita'], null),
      (['Murime Tteoreojin Hyeondaein', 'Le Cirque de Karakuri'], null),
      (['คัมภีร์วิถีเซียน', 'Phàm Nhân Tu Tiên'], null),
      (['Movie 2', ''], null),
    ]) {
      expect(englishNameIn(names), english, reason: '$names');
    }
  });

  group('similarity', () {
    test('the same title, differently punctuated, is the same title', () {
      expect(titleSimilarity('Chainsaw Man', 'chainsaw-man'), 1);
      expect(titleSimilarity('Re:Zero', 'Re Zero'), 1);
    });

    test('a subtitled entry scores below the title itself', () {
      // The whole point: both share every word of the shorter one.
      final exact = titleSimilarity('Chainsaw Man', 'Chainsaw Man');
      final subtitled = titleSimilarity(
        'Chainsaw Man',
        'Chainsaw Man: Buddy Stories',
      );
      expect(subtitled, lessThan(exact));
      expect(subtitled, greaterThan(0));
    });

    test('unrelated titles score nothing', () {
      expect(titleSimilarity('Chainsaw Man', 'Just Listen to the Song'), 0);
    });

    test('an empty side scores nothing rather than throwing', () {
      expect(titleSimilarity('', 'Chainsaw Man'), 0);
      expect(titleSimilarity('!!!', 'Chainsaw Man'), 0);
    });
  });

  group('picking a candidate', () {
    test('the exact title wins over one that merely contains it', () {
      // Kitsu returns the subtitled entries alongside the series itself.
      final best = bestTitleMatch('Chainsaw Man', [
        ['Chainsaw Man: Buddy Stories'],
        ['Chainsaw Man', 'チェンソーマン'],
      ]);
      expect(best, 1);
    });

    test('a match on any of an entry alternate names counts', () {
      // A library holding the Japanese title still finds the entry whose
      // English title is different but which lists both.
      final best = bestTitleMatch('Ore dake Level Up na Ken', [
        ['Some other series'],
        ['Solo Leveling', 'Ore dake Level Up na Ken'],
      ]);
      expect(best, 1);
    });

    test('nothing close enough is null, not the first hit', () {
      // The reason this exists. Relations of the wrong series look exactly as
      // confident as relations of the right one.
      final best = bestTitleMatch('A Series Nobody Has', [
        ['Chainsaw Man'],
        ['Solo Leveling'],
      ]);
      expect(best, isNull);
    });

    test('an earlier candidate wins a tie', () {
      // The search comes back in the database's relevance order, which is a
      // better tiebreak than position in a loop.
      final best = bestTitleMatch('Chainsaw Man', [
        ['Chainsaw Man'],
        ['Chainsaw Man'],
      ]);
      expect(best, 0);
    });

    test('no candidates is null', () {
      expect(bestTitleMatch('anything', const []), isNull);
    });

    test('the floor can be relaxed by a caller that wants a guess', () {
      const candidates = [
        ['Chainsaw Man: Buddy Stories: Extra Long Subtitle Here'],
      ];
      expect(bestTitleMatch('Chainsaw Man', candidates), isNull);
      expect(bestTitleMatch('Chainsaw Man', candidates, floor: 0.1), 0);
    });
  });
}
