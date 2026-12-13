import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';

Chapter _section({
  String? file,
  bool read = false,
  String progress = '',
  String? position,
  int updatedAt = 0,
}) =>
    Chapter(
        mangaId: 1,
        name: 's',
        isRead: read,
        lastPageRead: progress,
        updatedAt: updatedAt,
      )
      ..position = position
      ..archivePath = file;

void main() {
  test('a book with no sections has no percent', () {
    expect(bookPercentRead(const []), isNull);
  });

  test('the book reader\'s last saved place gives the share of the book', () {
    expect(
      bookPercentRead([
        _section(read: true),
        _section(position: '{"cfi":"x","f":0.42}', updatedAt: 9),
        _section(position: '{"cfi":"y","f":0.10}', updatedAt: 5),
        _section(progress: '0.9'),
      ]),
      42,
    );
  });

  test('every chapter read is the whole book', () {
    expect(
      bookPercentRead([
        _section(read: true, position: '{"f":0.97}'),
        _section(read: true),
      ]),
      100,
    );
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

  test('a section marked unread starts over, counting nothing', () {
    // Marking unread writes "1", which doesn't mean a section was read.
    expect(bookPercentRead([_section(progress: '1'), _section()]), 0);
  });

  test('a saved page number, as marking writes, counts no more than whole', () {
    expect(bookPercentRead([_section(progress: '7'), _section()]), 50);
  });

  test('every volume of a series counts the same', () {
    expect(
      bookPercentRead([
        _section(file: 'one.epub', read: true),
        _section(file: 'one.epub', read: true),
        _section(file: 'two.epub', position: '{"f":0.30}'),
        _section(file: 'two.epub'),
        _section(file: 'three.epub'),
      ]),
      43, // (1 + 0.3 + 0) / 3, floored
    );
  });
}
