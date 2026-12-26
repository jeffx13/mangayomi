import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';

import '../../support/test_db.dart';
import '../../support/test_paths.dart';

void main() {
  setUp(openTestDb);

  // Chapters 1 to 6, the first [read] read, [bookmarked] bookmarked.
  List<Chapter> chapters({int read = 0, Set<int> bookmarked = const {}}) =>
      List.generate(
        6,
        (i) => Chapter(
          id: i + 1,
          mangaId: 1,
          name: 'Chapter ${i + 1}',
          isRead: i < read,
          isBookmarked: bookmarked.contains(i + 1),
        ),
      );

  test('slot 0 is the chapter just read', () {
    final list = chapters(read: 4);
    expect(
      chapterToDeleteAfterReading(
        list,
        list[3],
        slot: 0,
        deleteBookmarked: false,
      )?.id,
      4,
    );
  });

  test('a later slot keeps the chapters in between', () {
    final list = chapters(read: 4);
    expect(
      chapterToDeleteAfterReading(
        list,
        list[3],
        slot: 2,
        deleteBookmarked: false,
      )?.id,
      2,
    );
  });

  test('a chapter being read again keeps its download', () {
    final list = chapters(read: 4);
    list[1].lastPageRead = '3';
    expect(
      chapterToDeleteAfterReading(
        list,
        list[3],
        slot: 2,
        deleteBookmarked: false,
      ),
      isNull,
    );
  });

  test('nothing before the first chapter, or an unread one', () {
    final list = chapters(read: 2);
    expect(
      chapterToDeleteAfterReading(
        list,
        list[1],
        slot: 3,
        deleteBookmarked: false,
      ),
      isNull,
    );
    final skipped = chapters(read: 1)..[4].isRead = true;
    expect(
      chapterToDeleteAfterReading(
        skipped,
        skipped[4],
        slot: 2,
        deleteBookmarked: false,
      ),
      isNull,
    );
  });

  test('bookmarked chapters stay unless asked', () {
    final list = chapters(read: 4, bookmarked: {4});
    expect(
      chapterToDeleteAfterReading(
        list,
        list[3],
        slot: 0,
        deleteBookmarked: false,
      ),
      isNull,
    );
    expect(
      chapterToDeleteAfterReading(
        list,
        list[3],
        slot: 0,
        deleteBookmarked: true,
      )?.id,
      4,
    );
  });

  test('what waited when the app was ended goes at the next start', () async {
    final list = chapters(read: 4);
    await isar.writeTxn(() => isar.chapters.putAll(list));
    final file = File('${testFolder().path}/pending.json');
    final deleted = <int>[];
    Future<void> restart() async {
      await PendingDownloadDeletions.flush((_) async {});
      PendingDownloadDeletions.load(file);
      await PendingDownloadDeletions.flush((c) async => deleted.add(c.id!));
    }

    PendingDownloadDeletions.load(file);
    PendingDownloadDeletions.add(list[2]);
    PendingDownloadDeletions.add(list[3]);
    final waiting = file.readAsStringSync();
    await restart();
    expect(deleted, isEmpty, reason: 'nothing waits once they are deleted');
    // Ended before that, and chapter 4 marked unread meanwhile.
    file.writeAsStringSync(waiting);
    await isar.writeTxn(() => isar.chapters.put(list[3]..isRead = false));
    await restart();
    expect(deleted, [3]);
  });

  group('PendingDownloadDeletions', () {
    tearDown(() => PendingDownloadDeletions.flush((_) async {}));

    test('one bookmarked since it was finished stays', () async {
      final list = chapters(read: 2);
      await isar.writeTxn(() => isar.chapters.putAll(list));
      PendingDownloadDeletions.add(list[0]);
      PendingDownloadDeletions.add(list[1]);
      await isar.writeTxn(
        () => isar.chapters.put(chapters(read: 2)[0]..isBookmarked = true),
      );
      final deleted = <int>[];
      await PendingDownloadDeletions.flush((c) async => deleted.add(c.id!));
      expect(deleted, [2]);
    });

    test('deletes nothing until flushed, then each chapter once', () async {
      final list = chapters(read: 4);
      final deleted = <int>[];
      PendingDownloadDeletions.add(list[2]);
      PendingDownloadDeletions.add(list[3]);
      PendingDownloadDeletions.add(list[2]);
      expect(deleted, isEmpty);

      await PendingDownloadDeletions.flush((c) async => deleted.add(c.id!));
      expect(deleted, [3, 4]);

      await PendingDownloadDeletions.flush((c) async => deleted.add(c.id!));
      expect(deleted, [3, 4]);
    });

    test('one failed deletion does not keep the others', () async {
      final list = chapters(read: 4);
      final deleted = <int>[];
      PendingDownloadDeletions.add(list[0]);
      PendingDownloadDeletions.add(list[1]);
      await PendingDownloadDeletions.flush((c) async {
        if (c.id == 1) throw const FileSystemException('busy');
        deleted.add(c.id!);
      });
      expect(deleted, [2]);
      expect(PendingDownloadDeletions.chapters, isEmpty);
    });
  });
}
