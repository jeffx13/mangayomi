import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/services/trackers/tell_after_undo.dart';

class _Told extends TrackerSync {
  static final progress = <int?>[];

  @override
  Future<void> update(Track track, ItemType itemType) async =>
      progress.add(track.lastChapterRead);
}

void main() {
  late final Isar db;
  late final Directory dir;
  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('mangayomi-tell-');
    app.isar = db = await StorageProvider().initDB(dir.path);
  });
  tearDownAll(() async {
    await db.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  testWidgets('trackers hear of a mark once it can not be taken back', (
    tester,
  ) async {
    final manga = Manga(
      id: 1,
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '/series',
      name: 'Series',
      status: Status.ongoing,
      description: '',
      sourceId: null,
      favorite: true,
    );
    final chapter = Chapter(id: 7, mangaId: 1, name: 'Chapter 7')
      ..isRead = true
      ..manga.value = manga;
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      db.chapters.putSync(chapter);
      db.trackPreferences.putSync(TrackPreference(syncId: 2));
      db.tracks.putSync(
        Track(
          mangaId: 1,
          syncId: 2,
          lastChapterRead: 3,
          status: TrackStatus.reading,
        ),
      );
    });
    final container = ProviderContainer(
      overrides: [trackerSyncProvider.overrideWith(_Told.new)],
    );
    addTearDown(container.dispose);

    void Function() mark() {
      _Told.progress.clear();
      return tellTrackersAfterUndo(container, [chapter]);
    }

    mark();
    await tester.pump(const Duration(seconds: 10));
    expect(_Told.progress, isEmpty, reason: 'Undo still shows');
    await tester.pump(const Duration(seconds: 1));
    expect(_Told.progress, [7]);

    mark()();
    await tester.pump(const Duration(minutes: 1));
    expect(_Told.progress, isEmpty, reason: 'taken back');

    mark();
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    expect(_Told.progress, [7], reason: 'iOS may end an app in the back');
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(minutes: 1));
    expect(_Told.progress, [7], reason: 'once is enough');

    mark();
    db.writeTxnSync(() => db.chapters.putSync(chapter..isRead = false));
    await tester.pump(const Duration(minutes: 1));
    expect(_Told.progress, isEmpty, reason: 'marked unread again');
  });
}
