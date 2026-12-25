import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';

import '../../support/test_db.dart';

void main() {
  final l10n = AppLocalizationsEn();
  Manga series(ItemType type) => Manga(
    name: 'Solo Leveling',
    author: null,
    artist: null,
    genre: const [],
    imageUrl: '',
    link: '',
    source: 'x',
    lang: 'en',
    status: Status.ongoing,
    description: null,
    itemType: type,
    sourceId: 1,
  );
  Chapter named(String name) => Chapter(mangaId: 1, name: name);

  test('keeps the source title unless asked for numbers', () {
    expect(
      chapterDisplayName(
        named('Vol.2 Ch.12 - The Return'),
        series(ItemType.manga),
        l10n,
        byNumber: false,
      ),
      'Vol.2 Ch.12 - The Return',
    );
  });

  test('names a chapter by its number', () {
    expect(
      chapterDisplayName(
        named('Vol.2 Ch.12 - The Return'),
        series(ItemType.manga),
        l10n,
        byNumber: true,
      ),
      'Chapter 12',
    );
  });

  test('keeps decimals and says episode for anime', () {
    expect(
      chapterDisplayName(
        named('Episode 7.5'),
        series(ItemType.anime),
        l10n,
        byNumber: true,
      ),
      'Episode 7.5',
    );
  });

  test('puts a word before a number that stands alone', () {
    String shown(String name, ItemType type, {bool local = false}) =>
        nameOfChapter(named(name), series(type)..isLocalArchive = local, l10n);
    expect(shown('202', ItemType.anime), 'Episode 202');
    expect(shown('0083', ItemType.manga), 'Chapter 83');
    expect(shown('7.5', ItemType.novel), 'Chapter 7.5');
    // A day, and one's own file.
    expect(shown('20261029', ItemType.anime), '20261029');
    expect(shown('0083', ItemType.manga, local: true), '0083');
  });

  test("calls a film's only row by the film's name", () async {
    final db = await openTestDb();
    final film = series(ItemType.anime)..id = 1;
    Chapter add(String name) {
      final row = named(name)..manga.value = film;
      db.writeTxnSync(() {
        db.mangas.putSync(film);
        db.chapters.putSync(row);
        row.manga.saveSync();
      });
      return row;
    }

    final row = add('1080P');
    expect(nameOfChapter(row, film, l10n), 'Solo Leveling');
    expect(nameOfChapter(named('Episode 1'), film, l10n), 'Episode 1');
    add('720P');
    expect(nameOfChapter(row, film, l10n), '1080P');
  });

  test('falls back to the title when there is no number', () {
    expect(
      chapterDisplayName(
        named('Prologue'),
        series(ItemType.manga),
        l10n,
        byNumber: true,
      ),
      'Prologue',
    );
  });
}
