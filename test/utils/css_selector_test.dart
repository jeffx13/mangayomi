import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart';
import 'package:mangayomi/utils/extensions/dom_extensions.dart';

/// The extensions' selectors match as CSS defines them (packages/pseudom).
void main() {
  final doc = parse("""
<div class="col-info-desc"><p>hyphenated</p></div>
<div class="book info"><p>info</p></div>
<div class="axb"><p>axb</p></div>
<div class="a.b"><p>a.b</p></div>
<div class="md:flex w-1/2"><p>tailwind</p></div>
<div id="x.y" title='say "hi"'><p>escaped</p></div>
<div class="&#xFFFD;"><p>replacement</p></div>
<span lang="en-US">en-US</span><span lang="fr-en">fr-en</span><span lang="en">en</span>
""");
  List<String> texts(String selector) => [
    for (final e in doc.select(selector)!) e.text,
  ];

  test('a class matches a whole word of the class attribute', () {
    expect(texts('div.info > p'), ['info']);
    expect(texts("[class~='a.b'] > p"), ['a.b']);
    expect(texts('[class~=""] > p'), isEmpty);
    expect(texts('[class^=""] > p'), isEmpty);
  });

  test('|= matches the value alone or before a hyphen', () {
    expect(texts('[lang|=en]'), ['en-US', 'en']);
  });

  test('a value flagged i matches in any case, s as written', () {
    expect(texts('[lang="EN-us" i]'), ['en-US']);
    expect(texts('[lang|=EN i]'), ['en-US', 'en']);
    expect(texts('[lang="EN-us" s]'), isEmpty);
  });

  test('a selector a browser refuses selects nothing', () {
    for (final selector in [
      '',
      'p,',
      'div > > p',
      ':not(',
      'div )',
      '[href=/a]',
      '[lang="en" x]',
      'div \$',
      '#1a',
      'svg|svg',
      'p:nth-child(2n 1)',
      'p:nth-child',
      'p:empty()',
      'p:not(> p)',
      'div::foo',
      ':foo',
    ]) {
      expect(doc.select(selector), isNull, reason: selector);
    }
    expect(texts(' div.info  >  p /* the text */ '), ['info']);
  });

  test('what a browser forgives or closes reads as it reads it', () {
    expect(texts(':is(p, :foo, )'), texts('p'));
    expect(doc.select(':is()'), isEmpty);
    expect(texts('[lang|=en'), ['en-US', 'en']);
    expect(texts('div.info > p /* the text'), ['info']);
    expect(doc.select('div::before'), isEmpty);
    expect(doc.select('p:hover'), isEmpty);
  });

  test("a value in HTML's case-blind attributes matches in any case", () {
    expect(texts('[lang=EN]'), ['en']);
    expect(texts('[lang=EN s]'), isEmpty);
  });

  test('escapes in classes, ids and values are undone', () {
    expect(texts(r'.md\:flex.w-1\/2 > p'), ['tailwind']);
    expect(texts(r'#x\.y > p'), ['escaped']);
    expect(texts(r'[title="say \"hi\""] > p'), ['escaped']);
    // a hex escape takes the space after it; \0 is U+FFFD
    expect(texts(r'.\6d d\:flex > p'), ['tailwind']);
    expect(texts(r'.\0  > p'), ['replacement']);
  });

  final tree = parse("""
<div id="a"><div id="b"><div id="c"></div></div></div>
<ul id="u"><li id="l1">x<ul id="u2"><li id="l2">y</li></ul></li></ul>
<h2 id="h"></h2><p id="p1" class="x"></p><p id="p2"></p><span id="s"></span><p id="p3" class="x"></p>
<ol><li id="o1"></li><li id="o2"></li><li id="o3"></li><li id="o4"></li><li id="o5"></li></ol>
<svg><clipPath id="clip"></clipPath></svg>
<i id="e1"></i><i id="e2"> </i><i id="e3"><!-- note --></i>
""");
  List<String> ids(String selector, [String? below]) => [
    for (final e
        in below == null
            ? tree.select(selector)!
            : tree.getElementById(below)!.select(selector)!)
      e.id,
  ];

  test('a match inside another match is found too', () {
    expect(ids('div'), ['a', 'b', 'c']);
    expect(ids('ul li'), ['l1', 'l2']);
    expect(ids('div', 'a'), ['b', 'c']);
  });

  test('siblings, and lists in document order', () {
    expect(ids('h2 ~ p'), ['p1', 'p2', 'p3']);
    expect(ids('h2 + p, p + p'), ['p1', 'p2']);
    expect(ids('p, h2'), ['h', 'p1', 'p2', 'p3']);
  });

  test('tag, attribute and pseudo-class names match in any case', () {
    expect(ids('DIV'), ['a', 'b', 'c']);
    expect(ids('[ID=u]'), ['u']);
    // An SVG element's too, as in a browser.
    expect(ids('clippath'), ['clip']);
    expect(ids('*|clipPath'), ['clip']);
    expect(tree.select('|div'), isEmpty);
    expect(ids('OL > LI:NTH-CHILD(ODD)'), ['o1', 'o3', 'o5']);
    expect(ids('#a#b'), isEmpty);
  });

  test('a document is searched whole, an element below itself', () {
    expect(tree.select('html')!.single.localName, 'html');
    expect(tree.selectFirst(':root')!.localName, 'html');
    expect(ids('html > body > div'), ['a']);
    expect(ids('div div', 'a'), ['c']);
    expect(ids('> div', 'a'), ['b']);
  });

  test(':scope is the element searched, or the root', () {
    expect(tree.select(':scope')!.single.localName, 'html');
    expect(ids(':scope > div', 'a'), ['b']);
    expect(ids(':scope', 'a'), isEmpty);
    expect(ids('body :scope div', 'a'), ['b', 'c']);
  });

  test(':not, :is and :where take lists and complex selectors', () {
    expect(ids('p:not(.x)'), ['p2']);
    expect(ids('p:not(.x, #p2)'), isEmpty);
    expect(ids('ul li:not(ul ul li)'), ['l1']);
    expect(ids('p:is(.x, #p2)'), ['p1', 'p2', 'p3']);
    expect(ids(':where(h2, span)'), ['h', 's']);
  });

  test(':has looks below, or after with + and ~, never at itself', () {
    expect(ids('p:has(.x)'), isEmpty);
    expect(ids('div:has(> div > div)'), ['a']);
    expect(ids('ul:has(li li)'), ['u']);
    expect(ids('h2:has(+ p.x)'), ['h']);
    expect(ids('h2:has(~ span)'), ['h']);
    expect(ids('h2:has(+ span)'), isEmpty);
  });

  test(':nth-child takes a negative step, :empty only comments', () {
    expect(ids('ol > li:nth-child(-n+3)'), ['o1', 'o2', 'o3']);
    expect(ids('ol > li:nth-last-child(-n + 2)'), ['o4', 'o5']);
    expect(ids('ol > li:nth-child(2n + 1)'), ['o1', 'o3', 'o5']);
    expect(ids('i:empty'), ['e1', 'e3']);
  });

  test(':nth-child counts those of a list, and the root as a child', () {
    expect(ids('ol > li:nth-child(2 of :not(#o1))'), ['o3']);
    expect(ids('ol > li:nth-last-child(odd of :not(#o5))'), ['o2', 'o4']);
    expect(tree.select('html:nth-child(1)')!.single.localName, 'html');
    expect(tree.select('html:first-of-type'), hasLength(1));
  });

  test(':lang takes the nearest lang, its subtags too', () {
    expect(texts('span:lang(en)'), ['en-US', 'en']);
    expect(texts('span:lang("fr", en-us)'), ['en-US', 'fr-en']);
  });
}
