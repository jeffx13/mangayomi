import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/services/library_updater.dart';

Manga _manga(
  int id,
  String name, {
  String source = 'a',
  bool local = false,
  List<String>? genre,
  String author = '',
}) {
  return Manga(
    id: id,
    name: name,
    source: source,
    lang: 'en',
    author: author,
    artist: '',
    imageUrl: '',
    link: '',
    status: Status.ongoing,
    description: '',
    sourceId: 1,
    isLocalArchive: local,
    genre: genre,
  );
}

ProviderContainer _container() {
  final container = ProviderContainer(
    overrides: [
      downloadedChapterIdsProvider.overrideWith((ref) => Stream.value(<int>{})),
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
}) {
  return (container ?? _container())
      .read(
        filteredLibraryMangaProvider(
          data: data,
          downloadFilterType: 0,
          unreadFilterType: 0,
          startedFilterType: 0,
          bookmarkedFilterType: 0,
          completedFilterType: 0,
          trackingFilterType: 0,
          sortType: sortType,
          reverse: reverse,
          downloadedOnly: downloadedOnly,
          searchQuery: search,
          ignoreFiltersOnSearch: ignoreFiltersOnSearch,
          sourceIds: sourceIds,
          settings: Settings(),
        ),
      )
      .map((m) => m.name!)
      .toList();
}

void main() {
  final books = [
    _manga(1, 'Beta'),
    _manga(2, 'alpha', source: 'b', genre: ['Action']),
    _manga(3, 'Gamma', local: true, author: 'Someone'),
  ];

  test('sorts by name ignoring case, and keeps ties in order', () {
    expect(_run(books), ['alpha', 'Beta', 'Gamma']);
    final tied = [
      for (var i = 0; i < 100; i++) _manga(i, i.isEven ? 'a' : 'A'),
    ];
    expect(_run(tied), [for (var i = 0; i < 100; i++) i.isEven ? 'a' : 'A']);
  });

  testWidgets('keeps its order while an update runs, and settles once after', (
    tester,
  ) async {
    final container = _container();
    List<String> newestFirst(List<(int, int)> updated) => _run(
      [for (final (id, at) in updated) _manga(id, '$id')..lastUpdate = at],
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

  test('the newest chapter counts, wherever it is in the list', () {
    Chapter at(String? date) => Chapter(mangaId: 1, name: '', dateUpload: date);
    expect(newestUpload([at('20'), at('100'), at(null), at('')]), 100);
    expect(newestUpload([]), 0);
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
}
