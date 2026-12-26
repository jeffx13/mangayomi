import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';

Chapter _section({bool read = true, String? position, int at = 0}) =>
    Chapter(mangaId: 1, name: 'c', isRead: read, updatedAt: at)
      ..position = position;

void main() {
  test('a book is finished until it is read again', () {
    expect(isBookFinished([_section(), _section()]), isTrue);
    expect(isBookFinished([_section(), _section(read: false)]), isFalse);
    expect(isBookFinished(const []), isFalse);

    // Opened again from the start: it goes by where one is now.
    final again = [_section(position: '{"f":0.02}', at: 2), _section()];
    expect(isBookFinished(again), isFalse);
    expect(bookPercentRead(again), 2);
  });
}
