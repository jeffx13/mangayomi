import 'dart:io';

import 'package:archive/archive.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:fixnum/fixnum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupAnime.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupAniyomi.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupChapter.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupHistory.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupManga.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupMihon.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupSource.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/tachiyomi_restore_service.dart';
import 'package:mangayomi/services/sourceless_titles.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';

import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

/// The real one subscribes to the app's router, which these tests don't
/// build; restore only asks it to refresh.
class _NoRouterLocation extends RouterCurrentLocationState {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

Future<(BuildContext, WidgetRef)> _pumpShell(WidgetTester tester) async {
  late BuildContext ctx;
  late WidgetRef widgetRef;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routerCurrentLocationStateProvider.overrideWith(_NoRouterLocation.new),
        localScanProvider.overrideWithValue(
          ({bool asked = false}) async => const [],
        ),
      ],
      child: MaterialApp(
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (context, ref, _) {
            ctx = context;
            widgetRef = ref;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return (ctx, widgetRef);
}

BackupHistory _history(String url, int lastRead, int readDuration) =>
    BackupHistory(
      url: url,
      lastRead: Int64(lastRead),
      readDuration: Int64(readDuration),
    );

/// One series with two read chapters whose lastModifiedAt is 0, as Madomi
/// writes them, plus the history entries carrying the real reading time.
BackupMihon _backup() => BackupMihon(
  backupManga: [
    BackupManga(
      source: Int64(7),
      url: '/series',
      title: 'Series',
      favorite: true,
      chapters: [
        BackupChapter(url: '/c1', name: 'Ch 1', read: true),
        BackupChapter(url: '/c2', name: 'Ch 2', read: true),
      ],
      history: [
        _history('/c1', 1700000000000, 3600000),
        _history('/c2', 1710000000000, 1800000),
      ],
    ),
  ],
  backupSources: [BackupSource(sourceId: Int64(7), name: 'Src')],
);

void main() {
  setUp(() async {
    await openTestDb();
    await isar.writeTxn(() async {
      await isar.settings.put(Settings());
    });
  });

  Future<void> restore(
    WidgetTester tester,
    WidgetRef ref,
    BuildContext ctx, {
    required bool merge,
    String name = 'madomi_2026-10-20.tachibk',
    List<int>? bytes,
  }) async {
    await tester.runAsync(() async {
      final path = '${testFolder().path}/$name';
      File(path).writeAsBytesSync(
        GZipEncoder().encodeBytes(bytes ?? _backup().writeToBuffer()),
      );
      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: merge).future,
      );
    });
  }

  History seriesHistory() {
    final manga = mangaRepository.getAll().singleWhere(
      (m) => m.name == 'Series',
    );
    return historyRepository.findFirstByMangaId(manga.id)!;
  }

  test('summarizeBackupHistory sums durations and picks latest lastRead', () {
    expect(
      summarizeBackupHistory([
        _history('/c1', 1700000000000, 3600000),
        _history('/c2', 1710000000000, 1800000),
      ]),
      (seconds: 5400, lastReadMs: 1710000000000),
    );
    expect(summarizeBackupHistory([]), (seconds: 0, lastReadMs: null));
  });

  test('checkBackupType accepts any .tachibk', () {
    expect(
      checkBackupType('/x/madomi_2026-10-20.tachibk', Archive()),
      BackupType.aniyomi,
    );
    expect(
      checkBackupType('/x/xyz.jmir.tachiyomi.mi_2026.tachibk', Archive()),
      BackupType.aniyomi,
    );
    expect(checkBackupType('/x/neko_2026.tachibk', Archive()), BackupType.neko);
    // The folder it lies in says nothing.
    expect(
      checkBackupType('/neko/mihon/madomi.tachibk', Archive()),
      BackupType.aniyomi,
    );
  });

  testWidgets('a title only read stays out of the library, and a chapter read '
      'through opens at its start', (tester) async {
    final backup = _backup();
    backup.backupManga.first.clearFavorite();
    backup.backupManga.first.chapters.first.lastPageRead = Int64(19);
    backup.backupManga.add(
      BackupManga(
        source: Int64(7),
        url: '/other',
        title: 'Other',
        favorite: false,
        chapters: [
          BackupChapter(url: '/o1', name: 'Ch 1', lastPageRead: Int64(4)),
        ],
      ),
    );
    final (ctx, ref) = await _pumpShell(tester);
    await restore(tester, ref, ctx, merge: true, bytes: backup.writeToBuffer());

    final titles = {for (final m in mangaRepository.getAll()) m.name: m};
    expect(titles['Series']!.favorite, isTrue);
    expect(titles['Other']!.favorite, isFalse);
    expect(
      {
        for (final c in isar.chapters.where().findAllSync())
          c.url: c.lastPageRead,
      },
      {'/c1': '1', '/c2': '1', '/o1': '5'},
    );
  });

  // Dated today and marked, an old import undid what was read on another
  // device since. Mihon counts these dates in seconds.
  testWidgets('a chapter nobody opened has no mark, a read one its own date', (
    tester,
  ) async {
    final backup = _backup();
    backup.backupManga.first
      ..chapters.first.lastModifiedAt = Int64(1690000000)
      ..chapters.add(BackupChapter(url: '/c3', name: 'Ch 3'));
    final (ctx, ref) = await _pumpShell(tester);
    await restore(tester, ref, ctx, merge: true, bytes: backup.writeToBuffer());

    expect(
      {
        for (final c in isar.chapters.where().findAllSync())
          c.url: (c.lastPageRead, c.updatedAt),
      },
      {'/c1': ('1', 1690000000000), '/c2': ('1', 0), '/c3': ('', 0)},
    );
    expect(seriesHistory().updatedAt, 1710000000000);
    expect(mangaRepository.getAll().single.lastRead, 1710000000000);
  });

  testWidgets('a backup from an unrecognised fork restores its anime too', (
    tester,
  ) async {
    // Anime forks (Animetail, Kuukiyomi…) name files their own way; the
    // anime must not be dropped silently.
    final backup = BackupAniyomi(
      backupManga: _backup().backupManga,
      backupSources: _backup().backupSources,
      backupAnime: [
        BackupAnime(
          source: Int64(8),
          url: '/show',
          title: 'Show',
          favorite: true,
        ),
      ],
      backupAnimeSources: [BackupSource(sourceId: Int64(8), name: 'AnimeSrc')],
    );
    final (ctx, ref) = await _pumpShell(tester);
    await restore(
      tester,
      ref,
      ctx,
      merge: false,
      name: 'animetail_2026-10-20.tachibk',
      bytes: backup.writeToBuffer(),
    );

    final restored = {for (final m in mangaRepository.getAll()) m.name: m};
    expect(restored['Series']?.itemType, ItemType.manga);
    expect(restored['Show']?.itemType, ItemType.anime);
  });

  testWidgets('replace restore writes reading time and lastRead date', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);
    await restore(tester, ref, ctx, merge: false);

    final history = seriesHistory();
    expect(history.readingTimeSeconds, 5400);
    expect(history.date, '1710000000000');
    expect(history.chapter.value?.url, '/c2');
  });

  testWidgets('merge restore over existing history keeps max and later date', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);
    await restore(tester, ref, ctx, merge: false);
    isar.writeTxnSync(() {
      final history = seriesHistory()
        ..readingTimeSeconds = 1000
        ..date = '1720000000000';
      isar.historys.putSync(history);
    });

    await restore(tester, ref, ctx, merge: true);

    final history = seriesHistory();
    expect(history.readingTimeSeconds, 5400);
    expect(history.date, '1720000000000');
  });

  testWidgets('merge restore twice keeps max', (tester) async {
    final (ctx, ref) = await _pumpShell(tester);
    await restore(tester, ref, ctx, merge: true);
    await restore(tester, ref, ctx, merge: true);

    expect(seriesHistory().readingTimeSeconds, 5400);
    expect(isar.historys.countSync(), 1);
  });

  // Mihon counts pages from 0, and keeps a chapter list of titles never read.
  testWidgets('a restored place is the same page, and an unread title is in no '
      'history', (tester) async {
    final (ctx, ref) = await _pumpShell(tester);
    await restore(
      tester,
      ref,
      ctx,
      merge: false,
      bytes: BackupMihon(
        backupManga: [
          BackupManga(
            source: Int64(7),
            url: '/started',
            title: 'Started',
            chapters: [
              BackupChapter(url: '/c1', name: 'Ch 1', lastPageRead: Int64(4)),
            ],
          ),
          BackupManga(
            source: Int64(7),
            url: '/unread',
            title: 'Unread',
            chapters: [BackupChapter(url: '/u1', name: 'Ch 1')],
          ),
        ],
        backupSources: [BackupSource(sourceId: Int64(7), name: 'Src')],
      ).writeToBuffer(),
    );

    expect(
      isar.chapters.filter().urlEqualTo('/c1').findFirstSync()!.lastPageRead,
      '5',
    );
    final titles = {for (final m in mangaRepository.getAll()) m.id: m.name};
    expect(
      [for (final h in isar.historys.where().findAllSync()) titles[h.mangaId]],
      ['Started'],
    );
  });

  // Sources built on one theme share paths, and one source's languages share
  // them all. The ids are Mihon's for MangaDex in Chinese and English.
  testWidgets('merge keeps apart what only shares a path, in the language the '
      'source id stands for', (tester) async {
    isar.writeTxnSync(() {
      isar.mangas.putSync(
        Manga(
          source: 'MangaDex',
          author: '',
          artist: '',
          genre: const [],
          imageUrl: '',
          lang: 'en',
          link: '/series',
          name: 'English',
          status: Status.unknown,
          description: '',
          sourceId: null,
          favorite: true,
        ),
      );
    });
    final (ctx, ref) = await _pumpShell(tester);
    BackupManga title(int source, String name) =>
        BackupManga(source: Int64(source), url: '/series', title: name);
    await restore(
      tester,
      ref,
      ctx,
      merge: true,
      bytes: BackupMihon(
        backupManga: [title(626797404215291509, 'Chinese'), title(8, 'Other')],
        backupSources: [
          BackupSource(sourceId: Int64(626797404215291509), name: 'MangaDex'),
          BackupSource(sourceId: Int64(8), name: 'Other'),
        ],
      ).writeToBuffer(),
    );

    final restored = {for (final m in mangaRepository.getAll()) m.name: m};
    expect(restored.keys, unorderedEquals(['English', 'Chinese', 'Other']));
    expect(restored['Chinese']!.lang, 'zh');
    expect(
      mihonSourceLang('MangaDex', 2499283573021220255),
      restored['English']!.lang,
    );
    expect(
      {for (final group in sourcelessGroups()) group.source},
      {'MangaDex', 'Other'},
    );

    // The extension installed later opens it.
    isar.writeTxnSync(() {
      isar.sources.putSync(
        Source(id: 5, name: 'MangaDex', lang: 'zh')..isAdded = true,
      );
    });
    expect(sourceRepository.hasSourceOf(restored['Chinese']!), isTrue);
  });

  // Saved as English for want of its extension, a title is told from the
  // English edition by its chapters alone.
  testWidgets('merge finds a title saved as English for want of its language', (
    tester,
  ) async {
    Manga row(int id, String name) => Manga(
      id: id,
      source: 'MangaDex',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '/series',
      name: name,
      status: Status.unknown,
      description: '',
      sourceId: null,
    );
    isar.writeTxnSync(() {
      final titles = [row(1, 'English'), row(2, 'Chinese')];
      isar.mangas.putAllSync(titles);
      isar.chapters.putAllSync([
        Chapter(mangaId: 1, name: 'Ch 1', url: '/en1')..manga.value = titles[0],
        Chapter(mangaId: 2, name: 'Ch 1', url: '/zh1')..manga.value = titles[1],
      ]);
    });
    final (ctx, ref) = await _pumpShell(tester);
    await restore(
      tester,
      ref,
      ctx,
      merge: true,
      bytes: BackupMihon(
        backupManga: [
          BackupManga(
            source: Int64(626797404215291509),
            url: '/series',
            title: 'Chinese',
            dateAdded: Int64(1700000000000),
            chapters: [BackupChapter(url: '/zh1', name: 'Ch 1', read: true)],
          ),
        ],
        backupSources: [
          BackupSource(sourceId: Int64(626797404215291509), name: 'MangaDex'),
        ],
      ).writeToBuffer(),
    );

    final restored = {for (final m in mangaRepository.getAll()) m.id: m};
    expect(restored.keys, [1, 2]);
    expect((restored[1]!.lang, restored[1]!.favorite), ('en', false));
    expect(
      (restored[2]!.lang, restored[2]!.favorite, restored[2]!.dateAdded),
      ('zh', true, 1700000000000),
    );
    expect(
      isar.chapters.filter().urlEqualTo('/zh1').findFirstSync()!.isRead,
      isTrue,
    );
  });

  // A merge skipped every chapter already here, so none of the backup's
  // reading progress came over.
  testWidgets('merge restore brings read marks onto chapters already here', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);
    await restore(tester, ref, ctx, merge: false);
    isar.writeTxnSync(() {
      isar.chapters.putAllSync([
        for (final c in isar.chapters.where().findAllSync()) c..isRead = false,
      ]);
    });

    await restore(tester, ref, ctx, merge: true);

    expect(
      isar.chapters.where().findAllSync().map((c) => c.isRead),
      everyElement(isTrue),
    );
  });
}
