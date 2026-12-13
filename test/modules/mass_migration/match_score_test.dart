import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/mass_migration/services/mass_migration_service.dart';

double _score(String title, String candidate) => scoreMassMigrationCandidate(
  manga: Manga(
    source: 's',
    sourceId: null,
    author: '',
    artist: '',
    genre: const [],
    imageUrl: '',
    lang: 'ja',
    link: '',
    name: title,
    status: Status.ongoing,
    description: '',
  ),
  queries: [title],
  candidate: MManga(name: candidate),
);

void main() {
  test('the same title in any script is a full match, ticked', () {
    expect(_score('進撃の巨人', '進撃の巨人'), 100);
    expect(_score('나 혼자만 레벨업', '나 혼자만 레벨업!'), 100);
    expect(
      _score('The Apothecary Diaries', 'Apothecary Diaries'),
      greaterThanOrEqualTo(massMigrationPreselectScore),
    );
  });

  test('another title is offered but not ticked', () {
    expect(_score('進撃の巨人', 'ワンピース'), lessThan(massMigrationPreselectScore));
    expect(
      _score('Solo Leveling', 'Solo Leveling: Ragnarok'),
      lessThan(massMigrationPreselectScore),
    );
  });

  test(
    'old chapters sharing a number keep the read, bookmark and furthest page',
    () {
      Chapter old({bool read = false, bool mark = false, String page = ''}) =>
          Chapter(
            mangaId: 1,
            name: 'Chapter 5',
            isRead: read,
            isBookmarked: mark,
            lastPageRead: page,
          );
      final merged = Chapter(mangaId: 1, name: 'Chapter 5');
      mergeChapterProgress(merged, [
        old(read: true, mark: true, page: '12'),
        old(page: '3'),
      ]);
      expect(merged.isRead, isTrue);
      expect(merged.isBookmarked, isTrue);
      expect(merged.lastPageRead, '12');
    },
  );
}
