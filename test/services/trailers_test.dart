import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

import '../support/test_db.dart';
import '../support/test_paths.dart';

const _trailer = '第206话 (预告) 慕兰之战30';

MChapter _row(String name, {String? url, String badge = ''}) =>
    MChapter(name: name, url: url ?? '/$name', scanlator: badge);

void main() {
  test('a trailer is told by its name or its badge', () {
    bool told(String name, [String badge = '']) =>
        ChapterRecognition.namesTrailer('预告犯', name, badge);
    for (final name in [
      _trailer,
      '预告',
      '终极预告',
      '第12集预告',
      '第十二集 预告片',
      '第12話 予告',
      '第二季预告',
      '12话预告',
      'PV 2',
      'Official Trailer 2',
      'Trailer: The Return',
      'Season 2 Trailer',
      'Episode 12 [Trailer]',
    ]) {
      expect(told(name), isTrue, reason: name);
    }
    expect(told('第3话', '预告'), isTrue);
    for (final name in [
      '第206话 慕兰之战30',
      '第12集 死亡预告',
      '第5话 预告函',
      '预告犯 第3话',
      'Episode 5 - Trailer Park',
      'Ep 5 - The Trailer',
      'Episode 3 - PVE',
      '花絮合集 · 10月29日',
    ]) {
      expect(told(name), isFalse, reason: name);
    }
    expect(ChapterRecognition.withoutTrailerMark(_trailer), '第206话 慕兰之战30');
  });

  group('a refresh', () {
    late Isar db;
    var listed = <MChapter>[];
    late ProviderContainer container;

    setUp(() async {
      useTestFolders();
      db = await openTestDb();
      db.writeTxnSync(() {
        db.settings.putSync(Settings());
        db.sources.putSync(
          Source(
            id: 1,
            name: 'Fixture',
            lang: 'zh',
            isAdded: true,
            itemType: ItemType.anime,
          ),
        );
        db.mangas.putSync(
          Manga(
            id: 1,
            name: '凡人修仙传',
            sourceId: 1,
            source: 'Fixture',
            lang: 'zh',
            link: '/show',
            author: '',
            artist: '',
            genre: [],
            imageUrl: '',
            status: Status.ongoing,
            description: '',
            itemType: ItemType.anime,
            favorite: true,
          ),
        );
      });
      container = ProviderContainer(
        overrides: [
          getDetailProvider.overrideWith(
            (ref, args) async =>
                MManga(name: '凡人修仙传', link: '/show', chapters: listed),
          ),
        ],
      );
      addTearDown(container.dispose);
    });
    tearDown(() => dbWriteQueue.run(() {}));

    Future<void> refresh(List<MChapter> rows) async {
      listed = rows;
      container.invalidate(updateMangaDetailProvider);
      await container.read(
        updateMangaDetailProvider(
          mangaId: 1,
          isInit: false,
          showToast: false,
        ).future,
      );
    }

    Manga show() => db.mangas.getSync(1)!..chapters.loadSync();
    Chapter named(String name) =>
        db.chapters.where().findAllSync().singleWhere((c) => c.name == name);
    List<String?> names(Iterable<Chapter> chapters) => [
      for (final c in chapters) c.name,
    ];

    test('lists a trailer, and counts it nowhere', () async {
      await refresh([
        _row(_trailer, badge: '预告'),
        _row('第205话'),
        _row('第204话'),
      ]);
      expect(names(show().getSortedFilteredChapters()), [
        '第204话',
        '第205话',
        _trailer,
      ]);
      expect(names(show().getChapterListForReading()), ['第204话', '第205话']);
      expect(chapterRepository.unreadOf(1), 2);
      expect(chapterRepository.startedTitles(), isEmpty);
      // Marked unread with the rest, it still counts nowhere.
      db.writeTxnSync(
        () => db.chapters.putSync(named(_trailer)..isRead = false),
      );
      expect(chapterRepository.unreadOf(1), 2);
      expect(chapterRepository.unreadByTitle(), {1: 2});
      expect(chapterRepository.countsByTitle(), {1: 2});
      expect(chapterRepository.countedByMangaId(1), 2);
      expect(show().missingChapterRanges(), isEmpty);
      expect(
        await chapterRepository.countReadByFavoriteItemType(ItemType.anime),
        0,
      );
    });

    test('lets it go once the episode is there', () async {
      db.writeTxnSync(
        () => db.syncPreferences.putSync(
          SyncPreference(syncId: 1, server: SyncPreference.thisDeviceHost),
        ),
      );
      await refresh([_row(_trailer, badge: '预告'), _row('第205话')]);
      final before = chapterRepository.countedIdsOf(1);
      final gone = named(_trailer).id;
      await refresh([
        _row('第207话 (预告)', badge: '预告'),
        _row('第206话 慕兰之战30', badge: '会员'),
        _row('第205话'),
      ]);
      expect(names(show().getSortedFilteredChapters()), [
        '第205话',
        '第206话 慕兰之战30',
        '第207话 (预告)',
      ]);
      expect(named('第206话 慕兰之战30').isRead, isFalse);
      expect(names(newChaptersSince(show(), before)), ['第206话 慕兰之战30']);
      expect(db.updates.where().findAllSync().map((u) => u.chapterName), [
        '第206话 慕兰之战30',
      ]);
      final told = db.changedParts.where().findAllSync().single;
      expect((told.actionType, told.isarId), (ActionType.removeChapter, gone));
    });

    test('takes the episode at the trailer\'s address for new', () async {
      await refresh([_row('预告', url: '/6'), _row('第5集', url: '/5')]);
      final id = named('预告').id;
      final before = chapterRepository.countedIdsOf(1);
      await refresh([_row('第6集', url: '/6'), _row('第5集', url: '/5')]);
      final episode = named('第6集');
      expect(
        (episode.id, episode.isRead, episode.isTrailer, episode.isExtra),
        (id, false, false, false),
      );
      expect(names(newChaptersSince(show(), before)), ['第6集']);
      expect(db.updates.countSync(), 1);
    });

    test('keeps the length the player measured', () async {
      await refresh([_row('第5集')]);
      await chapterRepository.save(named('第5集')..duration = '1320000');
      await refresh([_row('第5集')]);
      expect(named('第5集').duration, '1320000');
    });
  });
}
