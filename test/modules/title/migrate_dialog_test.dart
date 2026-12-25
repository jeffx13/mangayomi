import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/title/widgets/migrate_result_card.dart';
import 'package:mangayomi/modules/title/widgets/migrate_source_row.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/services/fetch_gate.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/search.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

final _old = Manga(
  source: 'Old',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: null,
  lang: 'en',
  link: '/old',
  name: 'Title',
  status: Status.ongoing,
  description: '',
  sourceId: null,
);

void main() {
  late Isar db;

  setUp(() async => db = await openTestDb());

  Future<void> shows(WidgetTester tester, String text) => pumpUntil(
    tester,
    () => find.text(text).evaluate().isNotEmpty,
    what: text,
  );

  testWidgets('opens at once, then shows the error and retries', (
    tester,
  ) async {
    final source = Source(id: 1, name: 'Demo', lang: 'en');
    final replies = <Completer<MManga>>[];

    await tester.pumpWidget(
      ProviderScope(
        // As in the app, which doesn't retry a failed provider by itself.
        retry: (_, _) => null,
        overrides: [
          getDetailProvider(url: '/title', source: source).overrideWith((ref) {
            final reply = Completer<MManga>();
            replies.add(reply);
            return reply.future;
          }),
        ],
        child: testApp(
          Scaffold(
            body: MigrationResultCard(
              oldManga: _old,
              manga: MManga(name: 'Title', link: '/title'),
              source: source,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Title'));
    await tester.pump();
    await tester.pump();

    // Open while the chapters load, and nothing to confirm yet.
    expect(find.byType(ShioriDialog), findsOneWidget);
    expect(find.byType(ShioriLoading), findsOneWidget);
    expect(replies, hasLength(1));

    replies.single.completeError(Exception('source is down'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(ErrorState), findsOneWidget);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ShioriDialog)),
    )!;
    await tester.tap(find.text(l10n.details));
    await tester.pump();
    expect(find.textContaining('source is down'), findsOneWidget);

    await tester.tap(find.text(l10n.retry));
    await tester.pump();
    await tester.pump();
    expect(replies, hasLength(2));

    replies.last.complete(
      MManga(
        name: 'Title',
        chapters: [MChapter(name: 'Chapter 1')],
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(ErrorState), findsNothing);
    expect(find.text('Chapter 1'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Closes the dialog so its pending timers end with the test.
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    await unmountAndClose(tester, db);
  });

  testWidgets('says that downloads go, only when there are any', (
    tester,
  ) async {
    final source = Source(id: 1, name: 'Demo', lang: 'en');
    final stored = Manga(
      source: 'Old',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: '/stored',
      name: 'Title',
      status: Status.ongoing,
      description: '',
      sourceId: null,
    );
    late int chapterId;
    db.writeTxnSync(() {
      db.mangas.putSync(stored);
      chapterId = db.chapters.putSync(
        Chapter(mangaId: stored.id, name: 'Chapter 1')..manga.value = stored,
      );
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          getDetailProvider(url: '/title', source: source).overrideWith(
            (ref) async => MManga(chapters: [MChapter(name: 'Chapter 1')]),
          ),
        ],
        child: testApp(
          Scaffold(
            body: MigrationResultCard(
              oldManga: stored,
              manga: MManga(name: 'Title', link: '/title'),
              source: source,
            ),
          ),
        ),
      ),
    );
    final l10n = AppLocalizations.of(
      tester.element(find.byType(MigrationResultCard)),
    )!;
    for (final downloaded in [false, true]) {
      if (downloaded) {
        db.writeTxnSync(
          () => db.downloads.putSync(
            Download(
              id: chapterId,
              succeeded: 1,
              failed: 0,
              total: 1,
              isDownload: true,
              isStartDownload: false,
            ),
          ),
        );
      }
      await tester.tap(find.text('Title'));
      await shows(tester, 'Chapter 1');
      expect(
        find.text(l10n.migrate_deletes_downloads(1)),
        downloaded ? findsOneWidget : findsNothing,
      );
      expect(find.text('Chapter 1'), findsOneWidget);
      // How far the new source goes, beside what the reader has.
      expect(find.text('1 chapter. Yours: 1.'), findsOneWidget);
      await tester.tap(find.text(l10n.cancel));
      await tester.pumpAndSettle();
    }
    await unmountAndClose(tester, db);
  });

  testWidgets('a source that finds nothing is asked the next name', (
    tester,
  ) async {
    final source = Source(id: 4, name: 'Other', lang: 'en');
    Override answers(String query, List<MManga> list) => searchProvider(
      source: source,
      query: query,
      page: 1,
      filterList: const [],
    ).overrideWith((ref) async => MPages(list: list));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          answers('Title', []),
          answers('Other name', [MManga(name: 'Found', link: '/found')]),
        ],
        child: testApp(
          Scaffold(
            body: MigrationSourceRow(
              query: 'Title',
              otherNames: const ['Other name'],
              manga: _old,
              source: source,
              fetchGate: FetchGate(3),
            ),
          ),
        ),
      ),
    );
    await shows(tester, 'Found');
    await unmountAndClose(tester, db);
  });

  testWidgets('a source with nothing to show takes one line', (tester) async {
    final down = Source(id: 2, name: 'Down', lang: 'en');
    final empty = Source(id: 3, name: 'Empty', lang: 'en');
    var asked = 0;
    final gate = FetchGate(3);

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          searchProvider(
            source: down,
            query: 'Title',
            page: 1,
            filterList: const [],
          ).overrideWith((ref) async {
            asked++;
            throw Exception('HTTP 503\nat search (line 3)');
          }),
          searchProvider(
            source: empty,
            query: 'Title',
            page: 1,
            filterList: const [],
          ).overrideWith((ref) async => MPages(list: [])),
        ],
        child: testApp(
          Scaffold(
            body: ListView(
              children: [
                for (final source in [down, empty])
                  MigrationSourceRow(
                    query: 'Title',
                    manga: _old,
                    source: source,
                    fetchGate: gate,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await shows(tester, 'English · The site is having trouble');
    await shows(tester, 'English · No result');
    for (final row in find.byType(MigrationSourceRow).evaluate()) {
      expect(row.size!.height, lessThan(72));
    }

    await tester.tap(find.byTooltip('Retry'));
    await pumpUntil(tester, () => asked == 2, what: 'the source to be asked');
    await unmountAndClose(tester, db);
  });
}
