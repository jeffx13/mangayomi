import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:intl/intl.dart';
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/modules/upcoming/release_days_sheet.dart';
import 'package:mangayomi/modules/upcoming/upcoming_tab.dart';
import 'package:mangayomi/providers/today_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';
import '../../support/titles.dart';

class _Clock extends Today {
  _Clock(this.time);
  final DateTime Function() time;
  @override
  DateTime now() => time();
}

void main() {
  late Isar db;
  setUp(() async => db = await openTestDb());

  final now = DateTime.now();
  final today = dayNumber(now);

  /// A title that had a chapter on each of [ago] days ago, at six.
  void add(int id, String name, List<int> ago, {ReleasePlan? plan}) =>
      db.writeTxnSync(() {
        final manga = testManga(id: id, name: name)
          ..releasePlan = plan?.encode();
        db.mangas.putSync(manga);
        for (final (i, days) in ago.indexed) {
          db.chapters.putSync(
            Chapter(
              mangaId: id,
              name: 'Chapter ${i + 1}',
              dateUpload:
                  '${dateOfDay(today - days, 18 * 60).millisecondsSinceEpoch}',
            )..manga.value = manga,
          );
        }
      });

  Future<void> show(WidgetTester tester, {DateTime Function()? clock}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (clock != null) todayProvider.overrideWith(() => _Clock(clock)),
        ],
        child: testApp(
          const Scaffold(body: UpcomingTab(itemType: ItemType.manga)),
        ),
      ),
    );
    await pumpUntil(
      tester,
      () => find.text('Weekly').evaluate().isNotEmpty,
      what: 'the titles',
    );
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  /// Every seven days, the next one three days from now.
  final weekly = [for (var week = 14; week >= 0; week--) 4 + 7 * week];

  // First: what AniList said is read once a run.
  testWidgets('a double episode is named whole', (tester) async {
    final folder = useTestFolders();
    final tomorrow = dateOfDay(today + 1, 9 * 60).millisecondsSinceEpoch;
    File('${folder.path}/cache/airing_times.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(
        jsonEncode({
          '1': {
            'name': 'Weekly',
            'asked': now.millisecondsSinceEpoch,
            'show': {
              'id': 1,
              'title': 'Weekly',
              'over': false,
              'ahead': [
                [5, tomorrow],
                [6, tomorrow],
              ],
            },
          },
        }),
      );
    db.writeTxnSync(() {
      final manga = testManga(id: 1, name: 'Weekly', itemType: ItemType.anime);
      db.mangas.putSync(manga);
      db.chapters.putSync(
        Chapter(mangaId: 1, name: 'Episode 4')..manga.value = manga,
      );
    });
    await tester.runAsync(airingStore.load);
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const Scaffold(body: UpcomingTab(itemType: ItemType.anime)),
        ),
      ),
    );
    await pumpUntil(
      tester,
      () => find.text('Weekly').evaluate().isNotEmpty,
      what: 'the title',
    );
    expect(find.textContaining('Episodes 5–6'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('each day has its titles, and the undated ones come last', (
    tester,
  ) async {
    add(1, 'Weekly', weekly);
    add(2, 'Set by hand', const [], plan: ReleasePlan({now.weekday}));
    add(3, 'Now and then', const [200, 170, 163, 90, 71, 12]);
    add(4, 'Over', weekly, plan: ReleasePlan.nothingMore);
    await show(tester);

    expect(top(tester, 'TODAY'), lessThan(top(tester, 'Set by hand')));
    expect(top(tester, 'Set by hand'), lessThan(top(tester, 'Weekly')));
    expect(find.textContaining('Chapter 16'), findsOneWidget);
    expect(find.text('Over'), findsNothing);
    expect(find.text('Now and then'), findsNothing);
    await tester.tap(find.text('No fixed day · 1'));
    await tester.pumpAndSettle();
    expect(find.text('Now and then'), findsOneWidget);
    expect(find.textContaining('last on'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('one whose day is over and that is not here heads today', (
    tester,
  ) async {
    add(1, 'Weekly', weekly);
    add(2, 'Daily', const [], plan: ReleasePlan({now.weekday}));
    final yesterday = dateOfDay(today - 1).weekday;
    add(3, 'Late', const [15, 8], plan: ReleasePlan({yesterday}));
    add(4, 'Too late', const [
      20,
    ], plan: ReleasePlan({dateOfDay(today - 4).weekday}));
    await show(tester);

    const waiting = 'Out, not at Demo yet';
    expect(find.text(waiting), findsOneWidget);
    expect(top(tester, 'TODAY'), lessThan(top(tester, waiting)));
    expect(top(tester, waiting), lessThan(top(tester, 'Daily')));
    expect(find.text('Late'), findsNWidgets(2));
    // The one waited for, and after it the next.
    expect(find.text('Chapter 3'), findsOneWidget);
    expect(find.text('Chapter 4'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('what came today heads the list, before tomorrow', (
    tester,
  ) async {
    // Two at once today.
    add(1, 'Weekly', [for (var week = 15; week >= 0; week--) 7 * week, 0]);
    await show(tester);
    expect(top(tester, 'TODAY'), lessThan(top(tester, 'Chapters 16–17')));
    expect(find.text('Weekly'), findsNWidgets(2));
    await unmountAndClose(tester, db);
  });

  testWidgets('one that came today is not listed to come today as well', (
    tester,
  ) async {
    add(1, 'Weekly', [for (var week = 15; week >= 0; week--) 7 * week]);
    // The source names today, on which it has come already.
    final stated = dateOfDay(today, 20 * 60).millisecondsSinceEpoch;
    db.writeTxnSync(
      () => db.mangas.putSync(db.mangas.getSync(1)!..nextUpdate = stated),
    );
    await show(tester);
    expect(find.text('Weekly'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('today chosen keeps the next one beside the one waited for', (
    tester,
  ) async {
    add(1, 'Weekly', weekly);
    add(2, 'Daily', const [], plan: const ReleasePlan({1, 2, 3, 4, 5, 6, 7}));
    await show(tester);
    await tester.tap(find.byIcon(Symbols.expand_more_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('${now.day}').first);
    await tester.pumpAndSettle();
    expect(find.text('Daily'), findsNWidgets(2));
    await unmountAndClose(tester, db);
  });

  testWidgets('the headings move on at midnight', (tester) async {
    add(1, 'Weekly', weekly);
    // Two days before its next one, a minute before midnight.
    var time = dateOfDay(today + 1, 23 * 60 + 59);
    await show(tester, clock: () => time);
    expect(find.text('TOMORROW'), findsNothing);

    time = dateOfDay(today + 2, 1);
    await tester.pump(const Duration(minutes: 2));
    expect(find.text('TOMORROW'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('a day tapped shows its own titles, those that came too', (
    tester,
  ) async {
    add(1, 'Weekly', weekly);
    await show(tester);
    // The month's name opens the month, and the last one came four days ago.
    await tester.tap(find.byIcon(Symbols.expand_more_rounded));
    await tester.pumpAndSettle();
    final came = dateOfDay(today - 4);
    if (came.month != now.month) {
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('${came.day}').first);
    await tester.pumpAndSettle();
    expect(find.text('Chapter 15'), findsOneWidget);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly'), findsNothing);
    expect(find.text('Nothing on this day'), findsOneWidget);
    await tester.tap(find.text('Show all days'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('the sheet says where a day comes from, and what is next', (
    tester,
  ) async {
    // The next two Saturdays at least a day away.
    var first = DateTime(now.year, now.month, now.day + 1, 11);
    while (first.weekday != DateTime.saturday) {
      first = DateTime(first.year, first.month, first.day + 1, 11);
    }
    final second = DateTime(first.year, first.month, first.day + 7, 11);
    Release release(DateTime at, int number) => (
      at: at,
      timed: true,
      number: number,
      by: ReleaseWord.bangumi,
      chance: 1,
    );
    late String words, once, guessed;
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) {
            words = workedOutInWords(
              context,
              ReleaseOutlook(
                ahead: [release(first, 206), release(second, 207)],
              ),
              testManga(itemType: ItemType.anime),
            );
            once = workedOutInWords(
              context,
              ReleaseOutlook(ahead: [release(first, 206)]),
              testManga(itemType: ItemType.anime),
            );
            guessed = workedOutInWords(
              context,
              const ReleaseOutlook(
                pattern: (
                  weekdays: {DateTime.thursday},
                  every: 1,
                  monthDay: null,
                ),
                kept: 10,
                of: 12,
              ),
              testManga(itemType: ItemType.anime),
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final day = DateFormat.MMMMd('en_US');
    expect(
      words.replaceAll('\u00a0', ' '),
      "Saturdays at 11:00 AM, from Bangumi's calendar.\n"
      'Next: 206 on ${day.format(first)}, 207 on ${day.format(second)}',
    );
    // One date tells of no weekday.
    expect(
      once.replaceAll('\u00a0', ' '),
      "From Bangumi's calendar.\n"
      'Next: 206 on ${day.format(first)} at 11:00 AM',
    );
    expect(
      guessed,
      'Thursdays, guessed from its last 12 episodes. '
      '10 of them came on the day',
    );
    await db.close();
  });

  testWidgets('held, a title is given days of its own or none at all', (
    tester,
  ) async {
    add(1, 'Weekly', weekly);
    await show(tester);
    await tester.longPress(find.text('Weekly'));
    await tester.pumpAndSettle();
    expect(find.textContaining('15 of them came on the day'), findsOne);

    ReleasePlan? plan() => mangaRepository.findById(1)!.ownReleases;
    await tester.tap(find.text('On days I choose'));
    await tester.pumpAndSettle();
    await handOverQueue(tester);
    // It starts from what was worked out.
    final came = dateOfDay(today - 4);
    expect(plan()!.days, {came.weekday});
    expect(plan()!.minute, 18 * 60);

    await tester.tap(find.text('Nothing more to come'));
    await tester.pumpAndSettle();
    await handOverQueue(tester);
    expect(plan()!.days, isEmpty);
    await tester.tap(find.text('Done'));
    await pumpUntil(
      tester,
      () => find.text('Weekly').evaluate().isEmpty,
      what: 'the title to leave',
    );
    await unmountAndClose(tester, db);
  });
}
