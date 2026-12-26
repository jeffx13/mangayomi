import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/migration/change_source_screen.dart';
import 'package:mangayomi/modules/migration/services/source_matches.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/search.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

void main() {
  test('a list is read for the chapters it has and whether one is there', () {
    final read = readSourceChapters(
      'Show',
      [
        for (final name in [
          'Chapter 1',
          'Chapter 2',
          'Chapter 3',
          'Chapter 7',
          'Chapter 8 (Trailer)',
        ])
          (name: name, badge: '', date: null, number: null),
      ],
      (season: 0, number: 5),
    );
    expect((read.count, read.has), (4, false));
    expect(read.ranges, [(1, 3), (7, 7)]);
  });

  test("a chapter's number from its source counts over its name", () {
    final read = readSourceChapters(
      'Show',
      [(name: 'The End', badge: '', date: null, number: 5)],
      (season: 0, number: 5),
    );
    expect(read.has, isTrue);
    expect(read.ranges, [(5, 5)]);
  });

  late Isar db;
  setUp(() async => db = await openTestDb());

  /// A title read up to chapter 3, and sources by these names.
  Manga seed(List<String> names) {
    final manga = testManga(id: 1, name: 'Some Show');
    db.writeTxnSync(() {
      for (final (i, name) in names.indexed) {
        db.sources.putSync(
          Source(
            id: i + 10,
            name: name,
            lang: 'en',
            isAdded: true,
            itemType: ItemType.manga,
          ),
        );
      }
      db.mangas.putSync(manga);
      for (var n = 1; n <= 3; n++) {
        final chapter = Chapter(
          mangaId: manga.id,
          name: 'Chapter $n',
          isRead: n < 3,
        )..manga.value = manga;
        db.chapters.putSync(chapter);
        chapter.manga.saveSync();
      }
    });
    return manga;
  }

  List<MChapter> upTo(int n) => [
    for (var i = n; i > 0; i--) MChapter(name: 'Chapter $i', url: '/$i'),
  ];

  testWidgets('the sources are listed best first, with what each has', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 900));
    final manga = seed(['Short', 'Long', 'Other', 'Down', 'Empty']);
    var asked = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          searchProvider.overrideWith((ref, args) async {
            final name = args.source.name!;
            if (name == 'Down') {
              asked++;
              throw Exception('HTTP 503');
            }
            return MPages(
              list: [
                if (name != 'Empty')
                  MManga(
                    name: name == 'Other' ? 'Another' : 'Some Show',
                    link: '/$name',
                  ),
              ],
            );
          }),
          getDetailProvider.overrideWith(
            (ref, args) async =>
                MManga(chapters: upTo(args.source.name == 'Long' ? 9 : 2)),
          ),
        ],
        child: testApp(ChangeSourceScreen(manga: manga)),
      ),
    );
    await pumpUntil(
      tester,
      () => find.byType(ShioriLoading).evaluate().isEmpty,
      what: 'every source to have answered',
    );
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ChangeSourceScreen)),
    )!;
    expect(find.text(l10n.change_at_chapter('3')), findsOneWidget);
    expect(find.text(l10n.change_has_chapter('3')), findsOneWidget);
    expect(find.text(l10n.change_only('1–2')), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Long · English')).dy,
      lessThan(tester.getTopLeft(find.text('Short · English')).dy),
    );
    expect(find.text(l10n.change_other_titles(1)), findsOneWidget);
    expect(find.text(l10n.sources_with_no_results(1)), findsOneWidget);
    expect(find.text(l10n.failed_not_answering('Down')), findsOneWidget);

    final before = asked;
    await tester.tap(find.text(l10n.retry));
    await pumpUntil(tester, () => asked > before, what: 'the source again');
    await unmountAndClose(tester, db);
  });

  testWidgets("a source under a tracker's name for it is a sure one", (
    tester,
  ) async {
    useScreen(tester, const Size(400, 900));
    final manga = seed(['Native']);
    db.writeTxnSync(
      () => db.tracks.putSync(
        Track(
          mangaId: manga.id,
          syncId: TrackerProviders.anilist.syncId,
          title: 'Aru Bangumi',
          status: TrackStatus.reading,
        ),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          searchProvider.overrideWith(
            (ref, args) async => MPages(
              list: [MManga(name: 'Aru Bangumi', link: '/native')],
            ),
          ),
          getDetailProvider.overrideWith(
            (ref, args) async => MManga(chapters: upTo(3)),
          ),
        ],
        child: testApp(ChangeSourceScreen(manga: manga)),
      ),
    );
    await pumpUntil(
      tester,
      () => find.byType(ShioriLoading).evaluate().isEmpty,
      what: 'the source to have answered',
    );
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ChangeSourceScreen)),
    )!;
    expect(find.text(l10n.change_has_chapter('3')), findsOneWidget);
    expect(find.text(l10n.change_other_titles(1)), findsNothing);
    await unmountAndClose(tester, db);
  });

  testWidgets('the comparison opens at once, retries, and warns of downloads', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 900));
    final manga = seed(['Demo']);
    // Not among what the new source lists, unlike chapter 1.
    db.writeTxnSync(() {
      for (final name in ['Chapter 1', 'Chapter 3']) {
        db.chapters.putSync(
          db.chapters.filter().nameEqualTo(name).findFirstSync()!
            ..isBookmarked = true,
        );
      }
    });
    db.writeTxnSync(
      () => db.downloads.putSync(
        Download(
          id: db.chapters.where().findFirstSync()!.id,
          succeeded: 1,
          failed: 0,
          total: 1,
          isDownload: true,
          isStartDownload: false,
        ),
      ),
    );
    final replies = <Completer<MManga>>[];
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          searchProvider.overrideWith(
            (ref, args) async => MPages(
              list: [MManga(name: 'Another', link: '/another')],
            ),
          ),
          getDetailProvider.overrideWith((ref, args) {
            final reply = Completer<MManga>();
            replies.add(reply);
            return reply.future;
          }),
        ],
        child: testApp(ChangeSourceScreen(manga: manga)),
      ),
    );
    // No sure match, so what there is stands unfolded.
    await pumpUntil(
      tester,
      () => find.text('Demo · English').evaluate().isNotEmpty,
      what: 'the source',
    );
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ChangeSourceScreen)),
    )!;
    await tester.tap(find.text('Demo · English'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(ShioriDialog), findsOneWidget);
    expect(find.text(l10n.migrate_deletes_downloads(1)), findsOneWidget);
    expect(replies, hasLength(1));

    replies.single.completeError(Exception('source is down'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(ErrorState), findsOneWidget);
    await tester.tap(find.text(l10n.retry));
    await tester.pump();
    await tester.pump();
    expect(replies, hasLength(2));

    replies.last.complete(MManga(chapters: upTo(1)));
    await tester.pump();
    await tester.pump();
    expect(find.text('Chapter 1'), findsOneWidget);
    expect(find.text('1 chapter. Yours: 3, read to 2.'), findsOneWidget);
    expect(find.text(l10n.migrate_loses_marks('1 chapter')), findsOneWidget);

    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    await unmountAndClose(tester, db);
  });
}
