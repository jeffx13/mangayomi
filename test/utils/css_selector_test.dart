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

  test('escapes in classes, ids and values are undone', () {
    expect(texts(r'.md\:flex.w-1\/2 > p'), ['tailwind']);
    expect(texts(r'#x\.y > p'), ['escaped']);
    expect(texts(r'[title="say \"hi\""] > p'), ['escaped']);
    // a hex escape takes the space after it; \0 is U+FFFD
    expect(texts(r'.\6d d\:flex > p'), ['tailwind']);
    expect(texts(r'.\0  > p'), ['replacement']);
  });
}
