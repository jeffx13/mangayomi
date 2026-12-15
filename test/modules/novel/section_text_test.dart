// Read aloud's text of a section has to be the reader page's own, character
// for character: the page finds a paragraph by its text and how often it came
// before, and the app finds the page's place by the text around it.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/book_reader/section_text.dart';
import 'package:mangayomi/modules/novel/tts/sentences.dart';

void main() {
  test('paragraphs are cut from one text with its white space collapsed', () {
    final s = SectionText(
      '<body><h1> Chapter\n  One </h1><p>It was&nbsp;late.<br/>Very  late.</p>'
      '<div>“Yes.”</div><table><tr><td>A</td><td>B</td></tr></table>'
      '<script>var x;</script></body>',
    );
    expect(s.text, 'Chapter One It was late. Very late. “Yes.” A B');
    expect(s.paragraphs, [
      'Chapter One',
      'It was late.',
      'Very late.',
      '“Yes.”',
      'A B',
    ]);
  });

  test('notes, page numbers, readings, figures and sidebars are left out', () {
    final s = SectionText(
      '<body><p>Text<a epub:type="noteref" href="#n">1</a>'
      '<sup><a href="#m">2</a></sup><span role="doc-pagebreak">9</span>'
      ' <ruby>漢<rp>(</rp><rt>かん</rt><rp>)</rp></ruby> more.</p>'
      '<figure><img src="a.png"/><figcaption>A map.</figcaption></figure>'
      '<aside><p>By the way.</p></aside>'
      '<section epub:type="bodymatter footnotes"><p>1. A note.</p></section>'
      '</body>',
    );
    expect(s.text, 'Text 漢 more.');
  });

  test('a section without any block is read too', () {
    for (final (body, text) in [
      ('Just <i>text</i>.', 'Just text.'),
      ('<pre>Line one.\nLine two.</pre>', 'Line one. Line two.'),
      ('<section>Hi there.</section>', 'Hi there.'),
      ('<table><tr><td>A</td><td>B</td></tr></table>', 'A B'),
    ]) {
      final s = SectionText('<body>$body</body>');
      expect((s.text, s.paragraphs.join('|')), (text, text));
    }
    expect(SectionText('<body> <img src="a.png"/> </body>').isEmpty, isTrue);
  });

  test("noscript, which the page's parser and this one read apart, is out", () {
    final s = SectionText('<p>x<noscript><img src="a.png"/></noscript>y</p>');
    expect(s.paragraphs, ['xy']);
  });

  test("the text after XHTML's self-closed tags is kept", () {
    // A publisher's chapter: an anchor and page numbers written <x/>.
    final s = SectionText(
      '<html xmlns="http://www.w3.org/1999/xhtml"><head><title/></head><body>'
      '<a id="d1"/><span epub:type="pagebreak" id="p9" title="9"/>'
      '<p>One.<br/></p><p>Two<span epub:type="pagebreak" title="10"/> on.</p>'
      '</body></html>',
    );
    expect(s.paragraphs, ['One.', 'Two on.']);
  });

  test('a repeated paragraph is told by its place and what it follows', () {
    final s = SectionText(
      '<p>Yes.</p><p>No.</p><p>Yes.</p><p>${'x' * 200}</p>'
      '<p>Yes.</p>',
    );
    expect(s.placeIn(0), (0, ''));
    expect(s.placeIn(2), (9, 'Yes. No. '));
    final (start, before) = s.placeIn(4);
    expect(s.text.substring(start), 'Yes.');
    expect(before, '${'x' * 99} ');
  });

  test('a place is found by the text around it', () {
    final s = SectionText(
      '<p>He left. She stayed.</p><p>“Yes.”</p><p>He left. Rain fell.</p>',
    );
    expect(s.placeOf('', 'He left. She stayed.'), (index: 0, offset: 0));
    expect(s.placeOf('left. ', 'She stayed. “Yes.”'), (index: 0, offset: 9));
    expect(s.placeOf('stayed. “Yes.” ', 'He left.'), (index: 2, offset: 0));
    expect(s.placeOf('', 'not there'), (index: 0, offset: 0));
  });

  test("the voice's place is found again by the text around it", () {
    final s = SectionText(
      '<p>${'Yes. ' * 30}</p><p>He left. “Yes.”</p><p>He left. Rain.</p>',
    );
    for (final place in [(0, 0), (0, 145), (1, 3), (1, 9), (2, 3), (2, 9)]) {
      final at = s.around(place.$1, place.$2);
      final found = s.placeOf(at.before, at.after);
      expect((found.index, found.offset), place);
      expect(s.text.startsWith(at.after, at.start), isTrue);
    }
    // At the end of the text there is nothing left to find.
    expect(s.around(2, 14).after, isEmpty);
  });

  test('a place is found where the two texts part after it', () {
    final s = SectionText('<p>${'One. ' * 5}${'Two. ' * 12}</p><p>Three.</p>');
    final at = s.text.indexOf('Two.');
    expect(s.placeOf('One. ', '${s.text.substring(at, at + 50)} and more'), (
      index: 0,
      offset: at,
    ));
  });

  test('a chapter in one block is cut into pieces at its sentences', () {
    final sentence = 'The ${'word ' * 60}end. ';
    final s = SectionText('<div>${sentence * 20}</div>');
    expect(s.paragraphs.length, greaterThan(4));
    expect(s.paragraphs.every((p) => p.length <= 1200), isTrue);
    expect(s.paragraphs.every((p) => p.endsWith('end.')), isTrue);
    expect(s.paragraphs.join(' '), s.text);
    // No end marks at all: cut where it pauses, then anywhere.
    final loose = SectionText('<p>${'一二三四五，' * 300}${'字' * 2000}</p>');
    expect(loose.paragraphs.every((p) => p.length <= 1200), isTrue);
    expect(loose.paragraphs.join(), loose.text);
  });

  group('sentences', () {
    List<String> split(String text) {
      final starts = [...sentenceStarts(text), text.length];
      return [
        for (var i = 0; i + 1 < starts.length; i++)
          text.substring(starts[i], starts[i + 1]).trim(),
      ];
    }

    test('end at Latin marks before a word that can start one', () {
      expect(
        split('Mr. J. R. Smith paid \$3.50. “Why?” he asked. “Who knows…” No.'),
        [
          'Mr. J. R. Smith paid \$3.50.',
          '“Why?” he asked.',
          '“Who knows…”',
          'No.',
        ],
      );
      expect(split('See No. 5 first. No. I won’t!'), [
        'See No. 5 first.',
        'No.',
        'I won’t!',
      ]);
    });

    test('end at full-width marks, with their closing quotes', () {
      expect(split('他说：“走吧！”我……没动。真的？！'), ['他说：“走吧！”', '我……没动。', '真的？！']);
    });

    test('a place inside a word goes back to its start', () {
      const text = 'An international l’étage, 国际 пере';
      expect(
        [0, 1, 3, 8, 12, 21, 25, 27, 30].map((o) => wordStartAt(text, o)),
        [
          0, 0, 3, 3, 3, 17, 25, 27, 29, //
        ],
      );
      expect(wordStartAt(text, text.length), text.length);
    });

    test('the one at a place', () {
      final starts = sentenceStarts('One. Two. Three.');
      expect(starts, [0, 5, 10]);
      expect([0, 4, 5, 15].map((o) => sentenceAt(starts, o)), [0, 0, 1, 2]);
    });
  });

  test('the language of a book that does not say', () {
    expect(guessLanguage('朱元璋出生在濠州钟离的一个农民家庭，原名朱重八。Zhu'), 'zh');
    expect(guessLanguage('It was a bright cold day in April.'), 'en');
    expect(guessLanguage(''), 'en');
  });

  test('reading starts at the first section with text', () async {
    final sections = [
      '<body><img src="cover.jpg"/></body>',
      '<body><div><img src="title.png"/></div></body>',
      null,
      '<body><p>Chapter one.</p></body>',
    ];
    int? next(int i) => i + 1 < sections.length ? i + 1 : null;
    Future<String?> htmlOf(int i) async => sections[i];

    final found = await firstReadable(0, next, htmlOf);
    expect(found?.$1, 3);
    expect(found?.$2.paragraphs, ['Chapter one.']);
    expect(await firstReadable(0, (i) => i < 1 ? i + 1 : null, htmlOf), isNull);
  });
}
