import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

import '../support/pump_until.dart';
import '../support/test_db.dart';
import '../support/titles.dart';

void main() {
  test('a write begins as the one before ends, however that went', () async {
    final queue = DbWriteQueue(), go = Completer<void>(), log = <String>[];
    final first = queue.run(() async {
      log.add('first');
      await go.future;
      throw const FileSystemException('disk full');
    });
    final second = queue.run(() => log.add('second'));
    await pumpEventQueue();
    expect(log, ['first']);

    go.complete();
    await expectLater(first, throwsA(isA<FileSystemException>()));
    await second;
    expect(log, ['first', 'second']);
  });

  // As a page that is opened while a sync writes what another device read.
  test('what is watched from the middle of a write on shows it', () async {
    await openTestDb();
    final begun = Completer<void>(), go = Completer<void>();
    final write = dbWriteQueue.run(
      () => isar.writeTxn(() async {
        await isar.mangas.put(testManga(name: 'New'));
        begun.complete();
        await go.future;
      }),
    );
    await begun.future;
    final shown = <List<String?>>[];
    final watching = isar.mangas.where().live().listen(
      (titles) => shown.add([for (final title in titles) title.name]),
    );
    addTearDown(watching.cancel);
    await waitUntil(() => shown.isNotEmpty, what: 'what was there before');
    expect(shown.single, isEmpty);

    go.complete();
    await write;

    await waitUntil(() => shown.length > 1, what: 'what was written');
    expect(shown.last, ['New']);
  });
}
