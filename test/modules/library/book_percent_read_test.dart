import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';

Chapter _section({bool read = false, String progress = ''}) =>
    Chapter(mangaId: 1, name: 's', isRead: read, lastPageRead: progress);

void main() {
  test('a book with no sections has no percent', () {
    expect(bookPercentRead(const []), isNull);
  });

  test('sections read and the part of one begun make the percent', () {
    expect(
      bookPercentRead([
        _section(read: true),
        _section(progress: '0.5'),
        _section(),
        _section(),
      ]),
      37, // (1 + 0.5) / 4, floored
    );
  });

  test('a read section counts whole, whatever its saved place', () {
    expect(bookPercentRead([_section(read: true, progress: '0.2')]), 100);
  });

  test('a saved page number, as marking writes, counts no more than whole', () {
    expect(bookPercentRead([_section(progress: '7'), _section()]), 50);
  });
}
