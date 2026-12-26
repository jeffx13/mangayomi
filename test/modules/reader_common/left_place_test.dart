import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_controller_mixin.dart';

void main() {
  late Directory directory;

  setUpAll(() => Isar.initializeIsarCore(download: true));

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('left_place');
    isar = await Isar.open(
      [MangaSchema, ChapterSchema, HistorySchema],
      directory: directory.path,
      name: 'left_place_${directory.path.hashCode}',
    );
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  test('a page looked at for a moment, nothing turned, is a glance', () {
    final left = LeftPlace();
    final chapter = Chapter(id: 1, mangaId: 1, name: 'Chapter 1');
    final next = Chapter(id: 2, mangaId: 1, name: 'Chapter 2');
    // Opening it is none.
    expect(left.glanced(chapter, 4, 0), isFalse);
    expect(left.glanced(chapter, 4, 8), isTrue);
    expect(left.glanced(chapter, 4, 30), isFalse);
    expect(left.glanced(chapter, 5, 1), isFalse);
    expect(left.glanced(next, 5, 0), isFalse);
  });

  testWidgets('an older place is not saved over another device\'s', (
    tester,
  ) async {
    final chapter = Chapter(id: 1, mangaId: 1, name: 'Chapter 1');
    final history = History(
      id: 1,
      mangaId: 1,
      chapterId: 1,
      date: '100',
      itemType: ItemType.manga,
    );
    isar.writeTxnSync(() {
      isar.chapters.putSync(chapter);
      isar.historys.putSync(history);
    });
    void elsewhere(String date) =>
        isar.writeTxnSync(() => isar.historys.putSync(history..date = date));
    final left = LeftPlace();
    Future<void> save(AppLifecycleState state, int page) async {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.runAsync(() => left.saved(chapter, page));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    }

    // A save made in front of the reader says nothing about leaving.
    await save(AppLifecycleState.resumed, 4);
    elsewhere('200');
    expect(left.overtaken(chapter, 4), isFalse);

    await save(AppLifecycleState.paused, 4);
    expect(left.overtaken(chapter, 4), isFalse);
    elsewhere('300');
    expect(left.overtaken(chapter, 4), isTrue);
    // A page turned since is this device's own progress, and so is turning
    // back to where it was left.
    expect(left.overtaken(chapter, 5), isFalse);
    expect(left.overtaken(chapter, 4), isFalse);
  });
}
