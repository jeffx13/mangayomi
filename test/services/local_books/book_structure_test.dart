import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/services/local_books/book_chapters.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';

/// An EPUB made of [files] (path: text), zipped as a reader finds it.
Uint8List _epub(Map<String, String> files) {
  final archive = Archive()
    ..add(ArchiveFile.string('mimetype', 'application/epub+zip'))
    ..add(
      ArchiveFile.string(
        'META-INF/container.xml',
        '<?xml version="1.0"?><container version="1.0" '
            'xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
            '<rootfiles><rootfile full-path="OEBPS/content.opf" '
            'media-type="application/oebps-package+xml"/></rootfiles>'
            '</container>',
      ),
    );
  for (final MapEntry(:key, :value) in files.entries) {
    archive.add(ArchiveFile.string(key, value));
  }
  archive.add(ArchiveFile.bytes('OEBPS/images/cover.jpg', [1, 2, 3]));
  return ZipEncoder().encodeBytes(archive);
}

String _page(String title, [String body = '']) =>
    '<html xmlns="http://www.w3.org/1999/xhtml"><head><title>$title</title>'
    '</head><body>$body</body></html>';

const _opf3 = '''<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0">
  <metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
    <dc:title>A Small Book</dc:title>
    <dc:creator>Ann Author</dc:creator>
    <dc:creator>Bo Second</dc:creator>
    <dc:language>en</dc:language>
    <dc:description>&lt;p&gt;First part.&lt;/p&gt;&lt;p&gt;Second&lt;br/&gt;line.&lt;/p&gt;</dc:description>
  </metadata>
  <manifest>
    <item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>
    <item id="cover-img" href="images/cover.jpg" media-type="image/jpeg" properties="cover-image"/>
    <item id="coverpage" href="text/cover.xhtml" media-type="application/xhtml+xml"/>
    <item id="intro" href="text/intro.xhtml" media-type="application/xhtml+xml"/>
    <item id="part1" href="text/part%201.xhtml" media-type="application/xhtml+xml"/>
    <item id="ch1" href="text/ch1.xhtml" media-type="application/xhtml+xml"/>
    <item id="ch1b" href="text/ch1b.xhtml" media-type="application/xhtml+xml"/>
    <item id="fn1" href="text/fn1.xhtml" media-type="application/xhtml+xml"/>
    <item id="ch2" href="text/ch2.xhtml" media-type="application/xhtml+xml"/>
  </manifest>
  <spine>
    <itemref idref="coverpage"/>
    <itemref idref="intro"/>
    <itemref idref="part1"/>
    <itemref idref="ch1"/>
    <itemref idref="ch1b"/>
    <itemref idref="fn1" linear="no"/>
    <itemref idref="ch2"/>
  </spine>
</package>''';

const _nav = '''<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops">
<body>
  <nav epub:type="toc"><ol>
    <li><a href="text/intro.xhtml">Introduction</a></li>
    <li><a href="text/part%201.xhtml">Part One</a>
      <ol>
        <li><a href="text/ch1.xhtml">1:   The   Start</a></li>
        <li><a href="text/ch1.xhtml#later">A heading inside chapter 1</a></li>
        <li><a href="text/fn1.xhtml">Footnote</a></li>
        <li><a href="text/ch2.xhtml">2: The End</a></li>
      </ol>
    </li>
  </ol></nav>
  <nav epub:type="landmarks"><ol>
    <li><a epub:type="cover" href="text/cover.xhtml">Cover</a></li>
    <li><a epub:type="bodymatter" href="text/intro.xhtml">Start</a></li>
  </ol></nav>
</body></html>''';

Map<String, String> get _book3 => {
  'OEBPS/content.opf': _opf3,
  'OEBPS/nav.xhtml': _nav,
  'OEBPS/text/cover.xhtml': _page('Cover'),
  'OEBPS/text/intro.xhtml': _page('Intro'),
  'OEBPS/text/part 1.xhtml': _page('Part'),
  'OEBPS/text/ch1.xhtml': _page('One'),
  'OEBPS/text/ch1b.xhtml': _page('One, continued'),
  'OEBPS/text/fn1.xhtml': _page('Footnote, A Small Book'),
  'OEBPS/text/ch2.xhtml': _page('Two'),
};

void main() {
  group('EPUB structure', () {
    final book = readEpubStructureFromBytes(_epub(_book3));

    test('reads the metadata, all the authors and the cover', () {
      expect(book.title, 'A Small Book');
      expect(book.authors, ['Ann Author', 'Bo Second']);
      expect(book.language, 'en');
      expect(book.description, 'First part.\n\nSecond\nline.');
      expect(book.cover, [1, 2, 3]);
    });

    test('keeps the spine order and marks footnotes out of the flow', () {
      expect(book.spine.map((s) => s.id), [
        'coverpage',
        'intro',
        'part1',
        'ch1',
        'ch1b',
        'fn1',
        'ch2',
      ]);
      expect(book.spine.where((s) => !s.linear).map((s) => s.id), ['fn1']);
      expect(book.spine[2].path, 'OEBPS/text/part 1.xhtml');
    });

    test('chapters are the sections the contents name, nested, in order', () {
      expect(
        [for (final r in book.chapterRows) '${r.depth} ${r.id} ${r.name}'],
        [
          '0 intro Introduction',
          '0 part1 Part One',
          '1 ch1 1: The Start',
          '1 ch2 2: The End',
        ],
      );
    });

    test('a book with only an NCX is read from it, and from its guide', () {
      final opf = _opf3
          .replaceFirst('version="3.0"', 'version="2.0"')
          .replaceFirst(
            '<item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>',
            '<item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/>',
          )
          .replaceFirst(' properties="cover-image"', '')
          .replaceFirst(
            '<dc:language>en</dc:language>',
            '<dc:language>en</dc:language><meta name="cover" content="cover-img"/>',
          )
          .replaceFirst('<spine>', '<spine toc="ncx">')
          .replaceFirst(
            '</spine>',
            '</spine><guide><reference type="text" href="text/ch1.xhtml"/></guide>',
          );
      const ncx = '''<?xml version="1.0"?>
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1"><navMap>
  <navPoint id="a"><navLabel><text>Intro</text></navLabel><content src="text/intro.xhtml"/></navPoint>
  <navPoint id="b"><navLabel><text>Part</text></navLabel><content src="text/part%201.xhtml"/>
    <navPoint id="c"><navLabel><text>One</text></navLabel><content src="text/ch1.xhtml"/></navPoint>
  </navPoint>
</navMap></ncx>''';
      final ncxBook = readEpubStructureFromBytes(
        _epub(
          {..._book3, 'OEBPS/content.opf': opf, 'OEBPS/toc.ncx': ncx}
            ..remove('OEBPS/nav.xhtml'),
        ),
      );
      expect(
        [for (final r in ncxBook.chapterRows) '${r.depth} ${r.id} ${r.name}'],
        ['0 intro Intro', '0 part1 Part', '1 ch1 One'],
      );
      expect(ncxBook.cover, [1, 2, 3]);
    });

    test('without usable contents, every linear section by its heading', () {
      final bare = readEpubStructureFromBytes(
        _epub({
          ..._book3,
          'OEBPS/nav.xhtml': _nav.replaceAll(RegExp(r'<li>.*?</li>'), ''),
          'OEBPS/text/ch1.xhtml': _page('One', '<h2>3</h2><h1>Three</h1>'),
          'OEBPS/text/ch2.xhtml': _page('A Small Book: the end'),
        }),
      );
      expect(
        [for (final r in bare.chapterRows) r.name],
        [
          'Cover',
          'Intro',
          'Part One', // the one entry left still names its section
          '3 Three',
          'One, continued',
          'One, continued · 2',
        ],
      );
    });
  });

  group('book rows', () {
    final book = readEpubStructureFromBytes(_epub(_book3));

    test('existing rows keep their ids; the rest go, each to its cover', () {
      final plan = planBookRows(book, [
        (id: 10, url: 'coverpage'),
        (id: 11, url: 'intro'),
        (id: 12, url: 'ch1'),
        (id: 13, url: 'ch1b'),
        (id: 14, url: 'fn1'),
        (id: 15, url: 'ch1'),
        (id: 16, url: ''),
      ]);
      expect(
        [for (final r in plan.rows) '${r.number} ${r.chapter.id} ${r.id}'],
        ['1 intro 11', '2 part1 null', '3 ch1 12', '4 ch2 null'],
      );
      expect(plan.removed, {
        10: 'intro', // before the first chapter: the first
        13: 'ch1', // an unlisted page: the chapter it continues
        14: 'ch1', // a footnote: the chapter before it in the spine
        15: 'ch1', // a second row of one chapter
        16: 'intro', // the whole book as one row
      });
    });

    test('several book files number as one, in natural name order', () {
      expect(
        renumberAcrossFiles([
          (id: 1, file: 'Series/Book 10.epub', number: 1),
          (id: 2, file: 'Series/Book 2.epub', number: 2),
          (id: 3, file: 'Series/Book 2.epub', number: 1),
          (id: 4, file: 'Series/Book 10.epub', number: 2),
        ]),
        {1: 3.0, 4: 4.0}, // Book 2's rows are already 1 and 2
      );
      expect(renumberAcrossFiles([(id: 1, file: 'a.epub', number: 5)]), {});
      // The second volume added on the title's page is kept elsewhere.
      expect(
        renumberAcrossFiles([
          (id: 1, file: 'local/Book 1.epub', number: 1),
          (id: 2, file: '/docs/imports/7/Book 2.epub', number: 1),
        ]),
        {2: 2.0},
      );
    });
  });

  group('annotations', () {
    test('sort by where they are in the book, not by when they were made', () {
      final cfis = [
        'epubcfi(/6/4!/4/10/3:5)',
        'epubcfi(/6/4[c1]!/4[body]/2,/1:40,/1:52)',
        'epubcfi(/6/4!/4/2/1:7)',
        'epubcfi(/6/12!/4/2/1:0)',
        'epubcfi(/6/4!/4/10/3:12)',
      ]..sort(compareCfi);
      expect(cfis, [
        'epubcfi(/6/4!/4/2/1:7)',
        'epubcfi(/6/4[c1]!/4[body]/2,/1:40,/1:52)',
        'epubcfi(/6/4!/4/10/3:5)',
        'epubcfi(/6/4!/4/10/3:12)',
        'epubcfi(/6/12!/4/2/1:0)',
      ]);
      // A web chapter's own CFIs, without the book's steps.
      expect(compareCfi('/4/2/1:30', '/4/10/1:2'), lessThan(0));
    });

    String list(List<BookAnnotation> a) => encodeAnnotations(a)!;
    BookAnnotation note(String id, int updated, {bool deleted = false}) =>
        BookAnnotation(
          id: id,
          cfi: 'epubcfi(/6/4!/4/2)',
          created: 1,
          updated: updated,
          deleted: deleted,
        );

    test('both sides keep what either made, the later edit winning', () {
      final merged = decodeAnnotations(
        mergeAnnotations(
          list([note('a', 5), note('b', 5)]),
          list([note('b', 9, deleted: true), note('c', 2), note('a', 1)]),
        ),
      );
      expect(
        {for (final a in merged) a.id: a.updated},
        {'a': 5, 'b': 9, 'c': 2},
      );
      expect(merged.firstWhere((a) => a.id == 'b').deleted, isTrue);
    });

    test('a deleted highlight is stored without its text or note', () {
      final gone = BookAnnotation(
        id: 'a',
        cfi: 'epubcfi(/6/4!/4/2)',
        text: 'private words',
        note: 'private note',
        created: 1,
        updated: 2,
        deleted: true,
      );
      final stored = decodeAnnotations(list([gone])).single;
      expect(stored.deleted, isTrue);
      expect(stored.text, isEmpty);
      expect(stored.note, isEmpty);
    });

    test('nothing new from the other side gives back the same list', () {
      final mine = list([note('a', 5)]);
      expect(
        identical(mergeAnnotations(mine, list([note('a', 3)])), mine),
        true,
      );
      expect(identical(mergeAnnotations(mine, null), mine), true);
      expect(mergeAnnotations(null, null), isNull);
    });

    test('a stored list survives a round trip', () {
      final a = BookAnnotation(
        id: 'a1b2',
        cfi: 'epubcfi(/6/8!/4/2,/1:0,/1:9)',
        text: 'some words',
        color: 'green',
        underline: true,
        note: 'mine',
        created: 3,
        updated: 4,
      );
      final back = decodeAnnotations(list([a])).single;
      expect(jsonEncode(back.toJson()), jsonEncode(a.toJson()));
    });

    test('what cannot be read is left out, never thrown', () {
      expect(decodeAnnotations('{"id": "x"}'), isEmpty);
      expect(decodeAnnotations('not json'), isEmpty);
      final kept = decodeAnnotations(
        '[{"id": "a", "cfi": 7}, {"id": "b", "cfi": "epubcfi(/6/2)"}, 3]',
      );
      expect(kept.map((a) => a.id), ['b']);
      expect(mergeAnnotations('[{"id": 1}]', null), '[{"id": 1}]');
    });
  });

  test('a chapter runs to the next one the contents name', () {
    const spine = ['a', 'a2', 'a3', 'b', 'b2'];
    const named = {'a', 'b'};
    expect(chapterSections(spine, 'a', named), ['a', 'a2', 'a3']);
    expect(chapterSections(spine, 'b', named), ['b', 'b2']);
    expect(chapterSections(spine, 'x', named), ['x']);
  });
}
