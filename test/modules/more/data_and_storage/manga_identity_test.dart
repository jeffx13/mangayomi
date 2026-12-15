import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/delete_source.dart';

void main() {
  Manga title({
    String? source,
    String? link,
    String? lang,
    String name = 'Solo',
  }) => Manga(
    source: source,
    author: null,
    artist: null,
    genre: null,
    imageUrl: null,
    lang: lang,
    link: link,
    name: name,
    status: Status.unknown,
    description: null,
    sourceId: null,
  );

  test('the same path under two sources is two titles', () {
    expect(
      mangaIdentity(title(source: 'A', link: '/manga/solo', lang: 'en')),
      isNot(mangaIdentity(title(source: 'B', link: '/manga/solo', lang: 'en'))),
    );
    expect(
      mangaIdentity(title(source: 'A', link: '/manga/solo', lang: 'en')),
      isNot(mangaIdentity(title(source: 'A', link: '/manga/solo', lang: 'ja'))),
    );
  });

  test('duplicates are told by the whole title, in any script', () {
    final found = findDuplicateMangaClusters([
      for (final name in const [
        '斗破苍穹',
        '斗破苍穹！',
        '斗罗大陆 2',
        '武动乾坤 2',
        'One-Piece',
        'one piece',
      ])
        title(name: name),
    ]);
    expect(
      [
        for (final c in found) [for (final m in c.mangaList) m.name],
      ],
      [
        ['斗破苍穹', '斗破苍穹！'],
        ['One-Piece', 'one piece'],
      ],
    );
  });

  test('a title without a link matches nothing', () {
    expect(mangaIdentity(title(source: 'A')), isNull);
    expect(mangaIdentity(title(source: 'A', link: '')), isNull);
  });

  test('a local title is found by its path inside the folder', () {
    Manga book(String link) =>
        title(source: 'local', link: link, lang: '')..isLocalArchive = true;
    final here = book('Novels/Series');
    final index = ExistingMangaIndex.of([here]);

    expect(index.find(book('Books/Series')), same(here));
    expect(index.find(book('Books/Other')), isNull);
    expect(
      ExistingMangaIndex.of([here, book('Docs/Series')])
          .find(book('Books/Series')),
      isNull,
    );
  });
}
