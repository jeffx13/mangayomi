import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/sync/sync_entity_applier.dart';

void main() {
  Chapter chapter(String name, {String url = ''}) =>
      Chapter(mangaId: 1, name: name)..url = url;

  test('a url-less chapter is matched by its name, when only one has it', () {
    final volumes = [chapter('Vol 1'), chapter('Vol 2'), chapter('Vol 2')];
    expect(uniqueChapterNamed(volumes, 'Vol 1', urlless: true), volumes[0]);
    expect(uniqueChapterNamed(volumes, 'Vol 2', urlless: true), isNull);
    expect(uniqueChapterNamed(volumes, 'Vol 3', urlless: true), isNull);
    expect(uniqueChapterNamed(volumes, null, urlless: true), isNull);
  });

  test('a chapter with a url is not taken for a file of the same name', () {
    final web = [chapter('Vol 1', url: '/vol-1')];
    expect(uniqueChapterNamed(web, 'Vol 1', urlless: true), isNull);
    expect(uniqueChapterNamed(web, 'Vol 1'), web.single);
  });
}
