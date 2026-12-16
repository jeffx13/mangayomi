import 'dart:io';

import 'package:archive/archive.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:fixnum/fixnum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/backup_password_fallback.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/tracker_library_cache.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupAnime.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupAniyomi.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupChapter.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupManga.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupMihon.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupSource.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';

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

Manga _title(String name, ItemType type, {bool local = false, int? category}) =>
    Manga(
      source: local ? 'local' : 'src',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '/$name',
      name: name,
      status: Status.unknown,
      description: '',
      sourceId: 1,
      favorite: !local,
      itemType: type,
      isLocalArchive: local,
      categories: [?category],
    );

/// What a title keeps: its chapter, history, update, tracker link and
/// download record.
class _Kept {
  _Kept(this.mangaId, this.chapterId);
  final int mangaId;
  final int chapterId;

  bool get complete =>
      isar.chapters.getSync(chapterId) != null &&
      isar.historys.where().mangaIdEqualTo(mangaId).countSync() == 1 &&
      isar.updates.where().mangaIdEqualTo(mangaId).countSync() == 1 &&
      isar.tracks.where().mangaIdEqualToAnyItemType(mangaId).countSync() == 1 &&
      isar.downloads.getSync(chapterId) != null;

  bool get gone =>
      isar.chapters.getSync(chapterId) == null &&
      isar.historys.where().mangaIdEqualTo(mangaId).countSync() == 0 &&
      isar.updates.where().mangaIdEqualTo(mangaId).countSync() == 0 &&
      isar.tracks.where().mangaIdEqualToAnyItemType(mangaId).countSync() == 0 &&
      isar.downloads.getSync(chapterId) == null;
}

_Kept _fill(Manga manga) {
  late final int chapterId;
  isar.writeTxnSync(() {
    final id = isar.mangas.putSync(manga);
    final chapter = Chapter(mangaId: id, name: 'Ch', url: '/ch');
    chapterId = isar.chapters.putSync(chapter);
    isar.historys.putSync(
      History(
        mangaId: id,
        date: '1',
        itemType: manga.itemType,
        chapterId: chapterId,
      ),
    );
    isar.updates.putSync(Update(mangaId: id, chapterName: 'Ch', date: '1'));
    isar.tracks.putSync(
      Track(mangaId: id, itemType: manga.itemType, status: TrackStatus.reading),
    );
    isar.downloads.putSync(
      Download(
        id: chapterId,
        succeeded: 1,
        failed: 0,
        total: 1,
        isDownload: true,
        isStartDownload: false,
      ),
    );
  });
  return _Kept(manga.id!, chapterId);
}

BackupManga _backupManga(String name) => BackupManga(
  source: Int64(7),
  url: '/new-$name',
  title: name,
  favorite: true,
  chapters: [BackupChapter(url: '/c1', name: 'Ch 1')],
);

Set<String?> _names(ItemType type, {bool local = false}) => {
  for (final m in mangaRepository.getByItemType(type))
    if ((m.isLocalArchive ?? false) == local) m.name,
};

void main() {
  late Directory directory;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      await Isar.initializeIsarCore(download: true);
    } finally {
      HttpOverrides.global = overrides;
    }
  });

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('tachi_replace_kinds');
    isar = await Isar.open(
      [
        MangaSchema,
        ChangedPartSchema,
        ChapterSchema,
        CategorySchema,
        CustomButtonSchema,
        UpdateSchema,
        HistorySchema,
        DownloadSchema,
        SourceSchema,
        SettingsSchema,
        TrackPreferenceSchema,
        TrackSchema,
        SyncPreferenceSchema,
        SourcePreferenceSchema,
        SourcePreferenceStringValueSchema,
        BackupPasswordFallbackSchema,
        TrackerLibraryCacheSchema,
      ],
      directory: directory.path,
      name: 'tachi_replace_kinds_${directory.path.hashCode}',
    );
    await isar.writeTxn(() async {
      await isar.settings.put(Settings());
    });
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  Future<void> restore(
    WidgetTester tester,
    WidgetRef ref,
    BuildContext ctx, {
    required bool merge,
    String name = 'madomi_2026-10-20.tachibk',
    required List<int> bytes,
  }) async {
    await tester.runAsync(() async {
      final path = '${directory.path}/$name';
      File(path).writeAsBytesSync(GZipEncoder().encodeBytes(bytes));
      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: merge).future,
      );
    });
  }

  late Category mangaCategory, animeCategory, novelCategory, localCategory;
  late _Kept oldManga, oldAnime, novel, localBook;

  // A library of every kind, each title with all that belongs to it.
  void seed() {
    isar.writeTxnSync(() {
      mangaCategory = Category(name: 'M', forItemType: ItemType.manga);
      animeCategory = Category(name: 'A', forItemType: ItemType.anime);
      novelCategory = Category(name: 'N', forItemType: ItemType.novel);
      localCategory = Category(name: 'L', forItemType: ItemType.manga);
      for (final c in [
        mangaCategory,
        animeCategory,
        novelCategory,
        localCategory,
      ]) {
        isar.categorys.putSync(c);
      }
    });
    oldManga = _fill(
      _title('Old manga', ItemType.manga, category: mangaCategory.id),
    );
    oldAnime = _fill(
      _title('Old anime', ItemType.anime, category: animeCategory.id),
    );
    novel = _fill(_title('Novel', ItemType.novel, category: novelCategory.id));
    localBook = _fill(
      _title(
        'Local book',
        ItemType.manga,
        local: true,
        category: localCategory.id,
      ),
    );
  }

  testWidgets('a Mihon replace takes the manga and leaves the rest', (
    tester,
  ) async {
    seed();
    final (ctx, ref) = await _pumpShell(tester);
    await restore(
      tester,
      ref,
      ctx,
      merge: false,
      name: 'mihon_2026.tachibk',
      bytes: BackupMihon(
        backupManga: [_backupManga('Series')],
        backupSources: [BackupSource(sourceId: Int64(7), name: 'Src')],
      ).writeToBuffer(),
    );

    expect(_names(ItemType.manga), {'Series'});
    expect(oldManga.gone, isTrue);
    expect(isar.categorys.getSync(mangaCategory.id!), isNull);
    // Anime, novels and local books keep everything, categories included.
    expect(_names(ItemType.anime), {'Old anime'});
    expect(_names(ItemType.novel), {'Novel'});
    expect(_names(ItemType.manga, local: true), {'Local book'});
    for (final kept in [oldAnime, novel, localBook]) {
      expect(kept.complete, isTrue);
    }
    expect(isar.categorys.getSync(animeCategory.id!), isNotNull);
    expect(isar.categorys.getSync(novelCategory.id!), isNotNull);
    expect(mangaRepository.getByItemType(ItemType.anime).single.categories, [
      animeCategory.id,
    ]);
    // The category of manga is gone, so the local book no longer lists it.
    expect(isar.categorys.getSync(localCategory.id!), isNull);
    expect(mangaRepository.getLocalArchive().single.categories, isEmpty);
  });

  testWidgets('an Aniyomi replace takes the manga and anime it holds', (
    tester,
  ) async {
    seed();
    final (ctx, ref) = await _pumpShell(tester);
    await restore(
      tester,
      ref,
      ctx,
      merge: false,
      name: 'aniyomi_2026.tachibk',
      bytes: BackupAniyomi(
        backupManga: [_backupManga('Series')],
        backupSources: [BackupSource(sourceId: Int64(7), name: 'Src')],
        backupAnime: [
          BackupAnime(
            source: Int64(8),
            url: '/show',
            title: 'Show',
            favorite: true,
          ),
        ],
        backupAnimeSources: [BackupSource(sourceId: Int64(8), name: 'A')],
      ).writeToBuffer(),
    );

    expect(_names(ItemType.manga), {'Series'});
    expect(_names(ItemType.anime), {'Show'});
    expect(oldManga.gone, isTrue);
    expect(oldAnime.gone, isTrue);
    expect(_names(ItemType.novel), {'Novel'});
    expect(novel.complete, isTrue);
    expect(localBook.complete, isTrue);
  });

  testWidgets('a backup without anime leaves the anime alone', (tester) async {
    seed();
    final (ctx, ref) = await _pumpShell(tester);
    await restore(
      tester,
      ref,
      ctx,
      merge: false,
      name: 'aniyomi_2026.tachibk',
      bytes: BackupAniyomi(
        backupManga: [_backupManga('Series')],
        backupSources: [BackupSource(sourceId: Int64(7), name: 'Src')],
      ).writeToBuffer(),
    );

    expect(_names(ItemType.manga), {'Series'});
    expect(oldAnime.complete, isTrue);
    expect(isar.categorys.getSync(animeCategory.id!), isNotNull);
  });

  test('a library is empty without favorites and local titles', () {
    expect(mangaRepository.isLibraryEmpty(), isTrue);
    final local = _fill(_title('Local', ItemType.manga, local: true));
    expect(mangaRepository.isLibraryEmpty(), isFalse);
    isar.writeTxnSync(() => isar.mangas.deleteSync(local.mangaId));
    expect(mangaRepository.isLibraryEmpty(), isTrue);
    _fill(_title('Mine', ItemType.novel));
    expect(mangaRepository.isLibraryEmpty(), isFalse);
  });
}
