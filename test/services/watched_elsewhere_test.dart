import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/manga_merge.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';

import '../support/test_db.dart';
import '../support/test_paths.dart';
import '../support/titles.dart';

class _Told extends TrackerSync {
  static final progress = <(int?, int?)>[];

  @override
  Future<void> advance(Track row, ItemType itemType, {int? to}) async =>
      progress.add((row.mangaId, to));
}

void main() {
  late Isar db;
  late ProviderContainer container;
  var listed = 2;

  setUp(() async {
    useTestFolders();
    db = await openTestDb();
    _Told.progress.clear();
    listed = 2;
    db.writeTxnSync(() {
      db.settings.putSync(Settings());
      db.sources.putSync(
        Source(
          id: 1,
          name: 'Demo',
          lang: 'en',
          isAdded: true,
          itemType: ItemType.anime,
        ),
      );
      db.mangas.putSync(
        testManga(id: 1, itemType: ItemType.anime, sourceId: 1),
      );
      db.trackPreferences.putSync(TrackPreference(syncId: 2));
      db.tracks.putSync(
        Track(
          mangaId: 1,
          syncId: 2,
          itemType: ItemType.anime,
          status: TrackStatus.watching,
        ),
      );
    });
    container = ProviderContainer(
      overrides: [
        trackerSyncProvider.overrideWith(_Told.new),
        getDetailProvider.overrideWith(
          (ref, args) async => MManga(
            name: 'Series',
            link: '/Series',
            chapters: [
              for (var n = listed; n > 0; n--)
                MChapter(name: 'Episode $n', url: '/$n'),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
  });
  tearDown(() => dbWriteQueue.run(() {}));

  Future<void> load() async {
    container.invalidate(updateMangaDetailProvider);
    await container.read(
      updateMangaDetailProvider(
        mangaId: 1,
        isInit: false,
        showToast: false,
      ).future,
    );
  }

  /// Another source's copy, opened for the title, with one episode finished.
  Chapter watched(String name) {
    final other = testManga(
      id: 2,
      itemType: ItemType.anime,
      favorite: false,
      source: 'Other',
    )..standsFor = 1;
    final chapter = Chapter(mangaId: 2, name: name)
      ..isRead = true
      ..manga.value = other;
    db.writeTxnSync(() {
      db.mangas.putSync(other);
      db.chapters.putSync(chapter);
      chapter.manga.saveSync();
    });
    return chapter;
  }

  Map<String?, bool?> own() => {
    for (final c in db.chapters.filter().mangaIdEqualTo(1).findAllSync())
      c.name: c.isRead,
  };

  test('an episode watched elsewhere is marked on the title, whose trackers '
      'hear of it once', () async {
    await load();
    watched('Episode 2').updateTrackChapterRead(container);
    await dbWriteQueue.run(() {});
    expect(own(), {'Episode 1': false, 'Episode 2': true});
    expect(_Told.progress, [(1, 2)]);
  });

  test(
    'a copy goes with its title where that is folded into another',
    () async {
      watched('Episode 2');
      final kept = testManga(id: 3, itemType: ItemType.anime, name: 'Kept');
      db.writeTxnSync(() => db.mangas.putSync(kept));
      await mergeTitles(3, [1]);
      expect(db.mangas.getSync(2)!.standsFor, 3);
    },
  );

  test('one the title does not list yet is told at once, and marked when it '
      'comes; unmarked there it stays so', () async {
    await load();
    watched('Episode 3').updateTrackChapterRead(container);
    expect(_Told.progress, [(1, 3)]);

    listed = 3;
    await load();
    expect(own()['Episode 3'], isTrue);
    expect(db.updates.countSync(), 0);

    final third = db.chapters
        .filter()
        .nameEqualTo('Episode 3')
        .and()
        .mangaIdEqualTo(1)
        .findFirstSync()!;
    db.writeTxnSync(() => db.chapters.putSync(third..isRead = false));
    listed = 4;
    await load();
    expect(own()['Episode 3'], isFalse);
    expect(_Told.progress, hasLength(1));
  });
}
