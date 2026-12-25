import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/local_books/scan_books.dart';

void main() {
  Chapter chapter(String name, {String url = ''}) =>
      Chapter(mangaId: 1, name: name)..url = url;

  test('a file takes the synced row of its name, when only one has it', () {
    final volumes = [chapter('Vol 1'), chapter('Vol 2'), chapter('Vol 2')];
    final rows = UnattachedRows(volumes);
    expect(rows.adopt('Vol 2'), isNull);
    expect(rows.adopt('Vol 3'), isNull);
    expect(rows.adopt('Vol 1'), volumes[0]);
    expect(rows.adopt('Vol 1'), isNull);
  });

  test('a row with a url is not taken for a file of the same name', () {
    final rows = UnattachedRows([chapter('Vol 1', url: '/vol-1')]);
    expect(rows.adopt('Vol 1'), isNull);
  });
}
