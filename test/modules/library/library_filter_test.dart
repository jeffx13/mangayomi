import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/providers/tri_state_filter.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/utils/item_type_filters.dart';

import '../../support/test_db.dart';
import '../../support/titles.dart';

ProviderContainer _container({Set<int> downloaded = const {}}) {
  final container = ProviderContainer(
    overrides: [
      downloadedChapterIdsProvider.overrideWith(
        (ref) => Stream.value(downloaded),
      ),
      trackedMangaIdsProvider.overrideWith((ref) => Stream.value(<int>{})),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

List<String> _run(
  List<Manga> data, {
  ProviderContainer? container,
  int sortType = 0,
  bool reverse = false,
  bool downloadedOnly = false,
  String search = '',
  bool ignoreFiltersOnSearch = false,
  List<String> sourceIds = const [],
  Map<LibraryFilter, int> filters = const {},
  Settings? settings,
}) {
  return (container ?? _container())
      .read(
        filteredLibraryMangaProvider(
          data: data,
          downloadFilterType: filters[LibraryFilter.downloaded] ?? 0,
          unreadFilterType: filters[LibraryFilter.unread] ?? 0,
          startedFilterType: filters[LibraryFilter.started] ?? 0,
          bookmarkedFilterType: filters[LibraryFilter.bookmarked] ?? 0,
          completedFilterType: filters[LibraryFilter.completed] ?? 0,
          trackingFilterType: filters[LibraryFilter.tracking] ?? 0,
          sortType: sortType,
          reverse: reverse,
          downloadedOnly: downloadedOnly,
          searchQuery: search,
          ignoreFiltersOnSearch: ignoreFiltersOnSearch,
          sourceIds: sourceIds,
          settings: settings ?? Settings(),
        ),
      )
      .map((m) => m.name!)
      .toList();
}

void main() {
  final books = [
    testManga(id: 1, name: 'Beta', source: 'a'),
    testManga(id: 2, name: 'alpha', source: 'b', genre: ['Action']),
    testManga(
      id: 3,
      name: 'Gamma',
      source: 'a',
      isLocalArchive: true,
      author: 'Someone',
    ),
  ];

  test('sorts by name ignoring case, and keeps ties in order', () {
    expect(_run(books), ['alpha', 'Beta', 'Gamma']);
    final tied = [
      for (var i = 0; i < 100; i++)
        testManga(id: i, name: i.isEven ? 'a' : 'A'),
    ];
    expect(_run(tied), [for (var i = 0; i < 100; i++) i.isEven ? 'a' : 'A']);
  });

  testWidgets('keeps its order while an update runs, and settles once after', (
    tester,
  ) async {
    final container = _container();
    List<String> newestFirst(List<(int, int)> updated) => _run(
      [
        for (final (id, at) in updated)
          testManga(id: id, name: '$id')..lastUpdate = at,
      ],
      container: container,
      sortType: 2,
      reverse: true,
    );
    expect(newestFirst([(1, 10), (2, 20), (3, 30)]), ['3', '2', '1']);

    final update = container.read(libraryUpdateProvider.notifier)..begin();
    // The first title checked, and one new to the library meanwhile.
    expect(newestFirst([(1, 40), (2, 20), (3, 30), (4, 25)]), [
      '3',
      '4',
      '2',
      '1',
    ]);
    update.end();
    // The last titles come in a moment after the end.
    expect(newestFirst([(1, 40), (2, 20), (3, 30), (4, 50)]), [
      '3',
      '4',
      '2',
      '1',
    ]);
    await tester.pump(libraryListDelay * 2);
    expect(newestFirst([(1, 40), (2, 20), (3, 30), (4, 50)]), [
      '4',
      '1',
      '3',
      '2',
    ]);
  });

  test('sorts by unread both ways, what is read through last, ties in '
      'order', () {
    // Longer than the lists Dart's own sort keeps in order.
    final ids = List.generate(200, (i) => i);
    int unreadOf(int id) => id % 3;
    for (final (descending, counts) in [
      (false, [1, 2, 0]),
      (true, [2, 1, 0]),
    ]) {
      expect(
        sortByUnreadCount(ids, unreadCountOf: unreadOf, descending: descending),
        [for (final count in counts) ...ids.where((i) => unreadOf(i) == count)],
      );
    }
  });

  test('a time sort newly chosen starts with the newest, others keep the '
      'direction', () {
    for (final time in [1, 2, 5, 6]) {
      expect(reverseWhenChoosing(0, false, time), isTrue, reason: '$time');
      expect(reverseWhenChoosing(3, true, time), isTrue, reason: '$time');
    }
    for (final (current, reversed, chosen) in [
      // The one already shown is flipped by the sort itself.
      (6, true, 6),
      (6, false, 6),
      (6, false, 0),
      (6, true, 3),
      (6, false, 4),
    ]) {
      expect(reverseWhenChoosing(current, reversed, chosen), reversed);
    }
  });

  test('titles only in hidden categories are left out', () {
    Category category(int id, {bool hide = false}) =>
        Category(id: id, name: 'c$id', hide: hide, forItemType: ItemType.manga);
    final titles = [
      for (final (id, categories) in [
        (1, null),
        (2, <int>[]),
        (3, [10]),
        (4, [10, 11]),
        (5, [11]),
      ])
        testManga(id: id, categories: categories),
    ];
    final shown = shownInLibrary(titles, [
      category(10, hide: true),
      category(11),
    ]);
    expect(shown.map((m) => m.id), [1, 2, 4, 5]);
    // With none hidden the very list, so nothing is filtered again.
    expect(shownInLibrary(titles, [category(10)]), same(titles));
  });

  test('sorts the numbers in names as numbers', () {
    final volumes = [
      testManga(id: 1, name: 'Title 10'),
      testManga(id: 2, name: 'title 2'),
    ];
    expect(_run(volumes), ['title 2', 'Title 10']);
  });

  test('the source filter keeps only the chosen sources', () {
    expect(_run(books, sourceIds: ['b']), ['alpha']);
  });

  test('downloaded only keeps downloaded and local titles', () {
    expect(_run(books, downloadedOnly: true), ['Gamma']);
  });

  test('search takes several keywords: name, author, source and genre', () {
    expect(_run(books, search: 'beta, action'), ['alpha', 'Beta']);
    expect(_run(books, search: 'b'), ['alpha', 'Beta']);
    expect(_run(books, search: 'someone'), ['Gamma']);
  });

  test('searching can ignore the filters', () {
    expect(_run(books, sourceIds: ['b'], search: 'gamma'), isEmpty);
    expect(
      _run(
        books,
        sourceIds: ['b'],
        search: 'gamma',
        ignoreFiltersOnSearch: true,
      ),
      ['Gamma'],
    );
  });

  test('filters and sorts by the chapters of each title', () async {
    final db = await openTestDb();
    final titles = [
      testManga(id: 1, name: 'Begun'),
      testManga(id: 2, name: 'Finished'),
      testManga(id: 3, name: 'Untouched'),
      testManga(id: 4, name: 'Kept place'),
      testManga(id: 5, name: 'Other group'),
      testManga(
        id: 6,
        name: 'Book',
        itemType: ItemType.novel,
        isLocalArchive: true,
      ),
      testManga(id: 7, name: 'Without chapters'),
    ];
    Chapter chapter(
      int mangaId, {
      bool? read = false,
      String place = '',
      String? date,
      String group = 'A',
      bool marked = false,
      String? file,
    }) => Chapter(
      mangaId: mangaId,
      name: '',
      isRead: read,
      lastPageRead: place,
      dateUpload: date,
      scanlator: group,
      isBookmarked: marked,
      archivePath: file,
    )..manga.value = titles[mangaId - 1];
    db.writeTxnSync(() {
      db.mangas.putAllSync(titles);
      db.chapters.putAllSync([
        chapter(1, read: true, date: '20'),
        chapter(1, date: '100'),
        chapter(1, date: ''),
        // Marked unread after it was read.
        chapter(2, read: true, place: '1', date: '30'),
        // Unopened, marked unread, and at the very top.
        for (final place in ['', '1', '0']) chapter(3, place: place),
        chapter(3, read: null),
        chapter(4, place: '0.4', marked: true, date: '50'),
        for (final group in ['B', 'B', 'B', 'B', 'B']) chapter(5, group: group),
        chapter(6, read: true, file: 'one.epub'),
        chapter(6, read: true, file: 'one.epub'),
        chapter(6, file: 'two.epub'),
      ]);
    });
    final settings = Settings()
      ..filterScanlatorList = [
        FilterScanlator()
          ..mangaId = 5
          ..scanlators = ['B'],
      ];
    final container = _container(
      downloaded: {db.chapters.where().findAllSync()[3].id!},
    );
    container.listen(downloadedChapterIdsProvider, (_, _) {});
    await container.read(downloadedChapterIdsProvider.future);
    List<String> run({
      Map<LibraryFilter, int> filters = const {},
      int sortType = 0,
      bool reverse = false,
    }) => _run(
      db.mangas.where().findAllSync(),
      container: container,
      filters: filters,
      sortType: sortType,
      reverse: reverse,
      settings: settings,
    );

    for (final (filter, kept) in [
      (LibraryFilter.unread, {'Begun', 'Untouched', 'Kept place', 'Book'}),
      (LibraryFilter.started, {'Begun', 'Finished', 'Kept place', 'Book'}),
      (LibraryFilter.bookmarked, {'Kept place'}),
      (LibraryFilter.downloaded, {'Finished', 'Book'}),
    ]) {
      final all = {for (final title in titles) title.name!};
      expect(run(filters: {filter: 1}).toSet(), kept, reason: filter.name);
      expect(
        run(filters: {filter: 2}).toSet(),
        all.difference(kept),
        reason: 'not ${filter.name}',
      );
    }
    // The book has half of it left to read; what is finished comes last.
    expect(run(sortType: 3, reverse: true).take(4), [
      'Book',
      'Untouched',
      'Begun',
      'Kept place',
    ]);
    // Of the book its two volumes count, not their sections.
    expect(run(sortType: 4), [
      'Without chapters',
      'Finished',
      'Kept place',
      'Book',
      'Begun',
      'Untouched',
      'Other group',
    ]);
    expect(run(sortType: 5, reverse: true).take(3), [
      'Begun',
      'Kept place',
      'Finished',
    ]);
  });
}
