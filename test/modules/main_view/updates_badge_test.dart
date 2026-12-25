import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/main_view/widgets/nav_badges.dart';
import 'package:mangayomi/providers/show_updates_badge_state_provider.dart';
import 'package:mangayomi/modules/updates/providers/updates_last_seen_provider.dart';
import 'package:mangayomi/modules/activity/activity_part.dart';
import 'package:mangayomi/modules/activity/activity_screen.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/router/router.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

/// Stands in for the router: tests move between tabs by setting the location.
class _Location extends RouterCurrentLocationState {
  @override
  String? build() => '/MangaLibrary';

  void go(String location) => state = location;
}

void main() {
  group('countNewUpdates', () {
    Update at(String? date) => Update(mangaId: 1, chapterName: 'c', date: date);

    test('counts only chapters found after the last visit', () {
      final updates = [at('100'), at('200'), at('300')];
      expect(countNewUpdates(updates, 0), 3);
      expect(countNewUpdates(updates, 200), 1);
      expect(countNewUpdates(updates, 300), 0);
    });

    test('an update with no readable date is not new', () {
      expect(countNewUpdates([at(null), at(''), at('soon')], 0), 0);
    });
  });

  test('Updates is recognised whatever the query', () {
    expect(isUpdatesLocation('/updates'), isTrue);
    expect(isUpdatesLocation('/updates?tab=1'), isTrue);
    expect(isUpdatesLocation('/history'), isFalse);
    expect(isUpdatesLocation(null), isFalse);
  });

  group('the Updates badge', () {
    late Isar db;
    late Manga manga;

    setUp(() async {
      db = await openTestDb();
      manga = Manga(
        source: 'Demo',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: null,
        lang: 'en',
        link: '/series',
        name: 'Series',
        status: Status.ongoing,
        description: '',
        sourceId: null,
        favorite: true,
      );
      await db.writeTxn(() => db.mangas.put(manga));
    });

    Future<void> addUpdates(int count, int date) async {
      await db.writeTxn(() async {
        for (var i = 0; i < count; i++) {
          final chapter = Chapter(mangaId: manga.id, name: 'Chapter $date-$i');
          await db.chapters.put(chapter);
          chapter.manga.value = manga;
          await chapter.manga.save();
          final update = Update(
            mangaId: manga.id,
            chapterName: chapter.name,
            date: '$date',
          );
          await db.updates.put(update);
          update.chapter.value = chapter;
          await update.chapter.save();
        }
      });
    }

    // A chapter found after any visit so far.
    Future<void> addNewUpdate(WidgetTester tester) => tester.runAsync(
      () => addUpdates(
        1,
        DateTime.now().add(const Duration(minutes: 1)).millisecondsSinceEpoch,
      ),
    );

    String? badge(WidgetTester tester) {
      final badges = tester.widgetList<Badge>(find.byType(Badge));
      if (badges.isEmpty) return null;
      return (badges.single.label! as Text).data;
    }

    Future<void> shows(WidgetTester tester, Object? count) => pumpUntil(
      tester,
      () => wrapMatcher(count).matches(badge(tester), {}),
      what: 'a badge that is $count, not ${badge(tester)}',
    );

    // The nav icon, above the Updates screen when [withUpdates]: the shell
    // keeps every visited tab mounted.
    Future<ProviderContainer> pumpApp(
      WidgetTester tester, {
      bool withUpdates = false,
    }) async {
      useScreen(tester, const Size(400, 860));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            routerCurrentLocationStateProvider.overrideWith(_Location.new),
          ],
          child: testRouterApp(
            GoRouter(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => Scaffold(
                    body: withUpdates
                        ? const ActivityScreen(part: ActivityPart.updates)
                        : const SizedBox.shrink(),
                    bottomNavigationBar: const UpdatesBadgeWidget(
                      icon: Icon(Icons.new_releases),
                    ),
                  ),
                ),
              ],
            ),
            theme: testTheme(brightness: Brightness.dark),
          ),
        ),
      );
      return ProviderScope.containerOf(
        tester.element(find.byType(UpdatesBadgeWidget)),
      );
    }

    // A write queued from a test's fake-async zone is stranded once that test
    // ends.
    Future<void> act(WidgetTester tester, void Function() change) async {
      await whilePumping(tester, () {
        change();
        return settingsRepository.transaction(() {});
      });
      await tester.pump();
    }

    void go(ProviderContainer container, String location) => (container.read(
      routerCurrentLocationStateProvider.notifier,
    ) as _Location).go(location);

    test('one row a chapter, none of a hidden group', () async {
      final title = Manga.fromJson(manga.toJson()..remove('id'))
        ..id = 2
        ..name = 'Two groups';
      final chapters = [
        for (final (i, (name, group)) in const [
          ('Chapter 1', 'A'),
          ('Chapter 1', 'B'),
          ('Chapter 2', 'B'),
        ].indexed)
          Chapter(id: 1000 + i, mangaId: 2, name: name, scanlator: group)
            ..manga.value = title,
      ];
      db.writeTxnSync(() {
        db.mangas.putSync(title);
        db.chapters.putAllSync(chapters);
        for (final chapter in chapters) {
          db.updates.putSync(
            Update(mangaId: 2, chapterName: chapter.name, date: '1')
              ..chapter.value = chapter,
          );
        }
      });
      List<int?> listed() => [
        for (final update in listedUpdates(
          db.updates.filter().mangaIdEqualTo(2).findAllSync(),
        ))
          (update.chapter..loadSync()).value!.id,
      ];
      Future<void> set(void Function(Settings s) change) =>
          settingsRepository.update(change);

      expect(listed(), [1000, 1002]);
      await set(
        (s) => s.filterScanlatorList = [
          FilterScanlator(mangaId: 2, scanlators: ['A']),
        ],
      );
      expect(listed(), [1001, 1002]);
      await set((s) => s.filterScanlatorList = []);
      await set((s) => s.skipDuplicateChapters = false);
      expect(listed(), [1000, 1001, 1002]);
      await set((s) => s.skipDuplicateChapters = true);
      // A load can rename a chapter without adding one.
      db.writeTxnSync(() {
        db.chapters.putSync(
          chapters[2]
            ..name = 'Chapter 1'
            ..scanlator = 'C',
        );
        db.mangas.putSync(title..lastUpdate = 2);
      });
      expect(listed(), [1000]);
    });

    testWidgets('clears after visiting Updates, then counts new chapters', (
      tester,
    ) async {
      final yesterday = DateTime.now()
          .subtract(const Duration(days: 1))
          .millisecondsSinceEpoch;
      await tester.runAsync(() => addUpdates(3, yesterday));
      final container = await pumpApp(tester, withUpdates: true);
      await shows(tester, '3');

      final settingsStampBefore = settingsRepository.current.updatedAt;
      await act(tester, () => go(container, '/updates'));
      await shows(tester, isNull);

      final arrived = settingsRepository.current.updatesLastSeenAt!;
      await act(tester, () => go(container, '/MangaLibrary'));
      await pumpUntil(
        tester,
        () => settingsRepository.current.updatesLastSeenAt! > arrived,
        what: 'the visit to end',
      );
      expect(badge(tester), isNull);
      // A visit is not a settings change: it must not win a sync.
      expect(settingsRepository.current.updatedAt, settingsStampBefore);

      final later = DateTime.now()
          .add(const Duration(seconds: 5))
          .millisecondsSinceEpoch;
      await whilePumping(tester, () => addUpdates(2, later));
      await shows(tester, '2');

      // The same after a restart: the last visit is stored.
      final restarted = ProviderContainer();
      expect(
        restarted.read(updatesLastSeenStateProvider),
        settingsRepository.current.updatesLastSeenAt,
      );
      restarted.dispose();
      await unmountAndClose(tester, db);
    });

    testWidgets('the switch hides the badge', (tester) async {
      await addNewUpdate(tester);
      final container = await pumpApp(tester);
      await shows(tester, isNotNull);

      final badgeSetting = container.read(
        showUpdatesBadgeStateProvider.notifier,
      );
      await act(tester, () => badgeSetting.set(false));
      await shows(tester, isNull);
      expect(settingsRepository.current.showUpdatesBadge, isFalse);

      await act(tester, () => badgeSetting.set(true));
      await shows(tester, isNotNull);
      await unmountAndClose(tester, db);
    });

    testWidgets('hidden item types are not counted', (tester) async {
      await addNewUpdate(tester);
      final container = await pumpApp(tester);
      await shows(tester, isNotNull);

      final hideItems = container.read(hideItemsStateProvider.notifier);
      await act(tester, () => hideItems.set(['/MangaLibrary']));
      await shows(tester, isNull);

      await act(tester, () => hideItems.set([]));
      await shows(tester, isNotNull);
      await unmountAndClose(tester, db);
    });
  });
}
