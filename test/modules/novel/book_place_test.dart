import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/book_reader/book_place.dart';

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

  test('a place set for the chapter beats the saved position', () {
    expect(place(pendingCfi: 'p', saved: {'cfi': 's'}), {
      'cfi': 'p',
      'index': 2,
    });
  });

  test('the saved spot beats an older section fraction', () {
    expect(
      place(saved: {'cfi': 's', 'section': 'x', 'at': 0.5}, lastPageRead: '.3'),
      {'cfi': 's', 'index': 2},
    );
    expect(place(saved: {'section': 'x', 'at': 0.5}), {
      'section': 'x',
      'fraction': 0.5,
    });
  });

  test('a web novel ignores a section from an older index', () {
    expect(place(web: true, saved: {'section': 'x'}), {'section': '2'});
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
}
