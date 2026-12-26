import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/notification_actions.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';

import '../../support/test_db.dart';
import '../../support/test_paths.dart';
import '../../support/titles.dart';

void main() {
  late Isar db;
  late ProviderContainer container;

  setUp(() async {
    useTestFolders();
    db = await openTestDb();
    final manga = testManga(id: 1, name: 'Title', source: 'A', link: '/1');
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      for (var id = 1; id <= 3; id++) {
        db.chapters.putSync(
          Chapter(id: id, mangaId: 1, name: 'Chapter $id', url: '/1/$id')
            ..manga.value = manga,
        );
      }
    });
    container = ProviderContainer(retry: (_, _) => null);
    addTearDown(container.dispose);
  });

  Future<void> press(String action) async {
    await runNotificationAction(container, {
      'action': action,
      'chapters': [2, 3],
      'seconds': 0,
    }, stop: Completer<void>().future);
    await dbWriteQueue.run(() {});
  }

  test('marking reads what the notification told of', () async {
    await press('mark');
    expect(
      [for (final c in db.chapters.where().findAllSync()) c.isRead ?? false],
      [false, true, true],
    );
  });

  test('a paused queue does not hold the button for its time', () async {
    downloadsPaused.value = true;
    addTearDown(() => downloadsPaused.value = false);
    await runNotificationAction(container, {
      'action': 'download',
      'chapters': [2],
      'seconds': 3600,
    }, stop: Completer<void>().future).timeout(const Duration(seconds: 10));
  });

  test('downloading queues what the notification told of', () async {
    // Nothing starts: there is no source here to load pages from.
    downloadsPaused.value = true;
    addTearDown(() => downloadsPaused.value = false);
    await press('download');
    expect(
      [
        for (final d in db.downloads.where().findAllSync())
          (d.id, d.isStartDownload),
      ],
      [(2, true), (3, true)],
    );
  });
}
