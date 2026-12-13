import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/mass_migration/models/mass_migration_models.dart';

MassMigrationResolvedItem _item(List<MChapter>? chapters) =>
    MassMigrationResolvedItem(
      sourceItem: Manga(
        source: 's',
        sourceId: null,
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '',
        name: 'Title',
        status: Status.ongoing,
        description: '',
      ),
      searchResult: const MassMigrationSearchResult(
        queries: ['Title'],
        candidates: [],
      ),
      selectedCandidate: MManga(name: 'Title', link: '/t'),
      destinationPreview: MManga(name: 'Title', chapters: chapters),
    );

void main() {
  test('a destination without chapters cannot be migrated to', () {
    expect(_item(null).canMigrate, isFalse);
    expect(_item(const []).canMigrate, isFalse);
    expect(_item([MChapter(name: 'Chapter 1', url: '/1')]).canMigrate, isTrue);
  });
}
