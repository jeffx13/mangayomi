import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/modules/book_reader/book_place.dart';

Map<String, dynamic> place({
  Map<String, dynamic>? at,
  String? pendingCfi,
  int index = 2,
  String section = 'ch2.xhtml',
  bool web = false,
  Map<String, dynamic>? saved,
  String? lastPageRead,
  bool fresh = false,
}) => openingPlace(
  at: at,
  pendingCfi: pendingCfi,
  index: index,
  section: section,
  web: web,
  saved: saved,
  lastPageRead: lastPageRead,
  fresh: fresh,
);

void main() {
  test('highlights are in the order of the book as it is now', () {
    BookAnnotation at(String section, String cfi) => BookAnnotation(
      id: cfi,
      cfi: cfi,
      sectionId: section,
      created: 0,
      updated: 0,
    );
    // Made before a section was put in front of its own, and after.
    final old = at('end', 'epubcfi(/6/4!/4/2)');
    final put = at('new', 'epubcfi(/6/4!/4/8)');
    expect(compareInBook(old, put, const ['start', 'new', 'end']), isPositive);
    // A web chapter's place has no section step.
    expect(
      compareInBook(at('0', '/4/2'), at('1', '/4/8'), const ['1', '0']),
      isNegative,
    );
  });

  test('the page\'s own position wins after a reload', () {
    expect(
      place(
        at: {'stored': 'a', 'cfi': 'b', 'index': 4},
        pendingCfi: 'p',
        saved: {'cfi': 's'},
      ),
      {'cfi': 'a', 'index': 4},
    );
  });

  test('the place in a chapter that did not load is its saved one', () {
    expect(
      place(
        at: {'stored': 'a', 'index': 2, 'failed': true},
        saved: {'cfi': 's'},
      ),
      {'cfi': 's', 'index': 2},
    );
  });

  test('a place set for the chapter beats the saved position', () {
    expect(place(pendingCfi: 'p', saved: {'cfi': 's'}), {
      'cfi': 'p',
      'index': 2,
    });
  });

  test('the saved spot beats an older section fraction', () {
    expect(
      place(saved: {'cfi': 's', 'section': 'x', 'at': 0.5}, lastPageRead: '.3'),
      {'cfi': 's', 'index': 2, 'section': 'x'},
    );
    expect(place(saved: {'section': 'x', 'at': 0.5}), {
      'section': 'x',
      'fraction': 0.5,
    });
  });

  test('a web novel ignores a section from an older index', () {
    expect(place(web: true, saved: {'section': 'x'}), {'section': '2'});
  });

  test("the voice's place opens at its words, in a web novel too", () {
    const words = {'start': 40, 'before': 'was ', 'after': 'late.'};
    expect(
      place(
        saved: {'section': 'x', 'at': 0.5, 'f': .2, ...words},
        lastPageRead: '.3',
      ),
      {'section': 'x', 'fraction': 0.5, ...words},
    );
    // By the chapter's row, wherever the list has it now.
    expect(place(web: true, saved: {'section': '', 'at': 0.5, ...words}), {
      'section': '2',
      'fraction': 0.5,
      ...words,
    });
  });

  test('the stored fraction opens inside the chapter', () {
    expect(place(lastPageRead: '0.4'), {
      'section': 'ch2.xhtml',
      'fraction': 0.4,
    });
    expect(place(lastPageRead: '1'), {'section': 'ch2.xhtml'});
  });

  test(
    'a fresh book opens at the start of its text, a later chapter at its own',
    () {
      expect(place(fresh: true, index: 0), isEmpty);
      expect(place(fresh: true, index: 3), {'section': 'ch2.xhtml'});
      expect(place(web: true, index: 0, section: ''), isEmpty);
      expect(place(web: true, index: 3), {'section': '3'});
    },
  );

  group('Next and Previous chapter', () {
    const ticks = <BookTick>[
      (f: .1, depth: 0, label: 'Part', href: 'a.xhtml'),
      (f: .1, depth: 1, label: 'One', href: 'a.xhtml#one'),
      (f: .4, depth: 1, label: 'Two', href: 'a.xhtml#two'),
      (f: .7, depth: 1, label: 'Three', href: 'c.xhtml'),
    ];
    Map<String, dynamic> page(String? href, double start, [double? end]) => {
      'start': start,
      'fraction': end ?? start + .05,
      if (href != null) 'toc': {'href': href},
    };
    (Object?, Object?) beside(Map<String, dynamic>? at) =>
        (chapterBeside(ticks, at, -1), chapterBeside(ticks, at, 1));

    test('the chapters around the one the page is in', () {
      expect(beside(page('a.xhtml#two', .4)), ('a.xhtml#one', 'c.xhtml'));
      // Its last page ends where the next one starts.
      expect(beside(page('a.xhtml#two', .65, .7)), ('a.xhtml#two', 'c.xhtml'));
      expect(beside(page('c.xhtml', .7)), ('a.xhtml#two', null));
      // A part and its first chapter start at the same place.
      expect(beside(page('a.xhtml', .1)), (0, 'a.xhtml#two'));
    });

    test('the page knows its chapter better than its place tells', () {
      expect(beside(page('a.xhtml#two', .39)), ('a.xhtml#one', 'c.xhtml'));
      expect(beside(page('a.xhtml#one', .41)), ('a.xhtml#one', 'a.xhtml#two'));
      // Below the levels that are marked, the place has to do.
      expect(beside(page('b.xhtml#deep', .5)), ('a.xhtml#two', 'c.xhtml'));
    });

    test('before the first chapter, and without a page or contents', () {
      expect(beside(page(null, .05)), (0, 'a.xhtml'));
      expect(beside(page(null, 0)), (null, 'a.xhtml'));
      expect(beside(null), (null, null));
      expect(chapterBeside(const [], page(null, .5), 1), isNull);
    });

    test('the marks are taken in the order of their places', () {
      Map<String, Object> tick(double f, String label) => {
        'f': f,
        'label': label,
      };
      final marks = ticksIn({
        'ticks': [tick(.5, 'Notes'), tick(.1, 'Part'), tick(.1, 'One')],
      });
      expect([for (final t in marks) t.label], ['Part', 'One', 'Notes']);
    });

    test('each of a long web novel', () {
      final novel = [
        for (var i = 0; i < 3000; i++)
          (f: i / 3000, depth: 0, label: '$i', href: '$i'),
      ];
      final at = page('1500', 1500.75 / 3000, 1501 / 3000);
      expect(chapterBeside(novel, at, 1), '1501');
      expect(chapterBeside(novel, at, -1), '1500');
    });
  });
}
