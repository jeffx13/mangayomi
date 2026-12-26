import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/download_manager/next_downloads.dart';

void main() {
  List<Chapter> episodes({int watched = 0}) => List.generate(
    25,
    (index) => Chapter(
      id: index + 1,
      mangaId: 1,
      name: 'Episode ${index + 1}',
      isRead: index < watched,
    ),
  );

  Download queued(int id, {bool completed = false, bool failed = false}) =>
      Download(
        id: id,
        succeeded: 0,
        failed: failed ? 1 : 0,
        total: 100,
        isDownload: completed,
        isStartDownload: !failed,
      );

  test('next downloads skip watched entries wherever they appear', () {
    final chapters = List.generate(20, (index) {
      final number = 316 + index;
      return Chapter(
        id: number,
        mangaId: 1,
        name: 'Episode $number',
        isRead: number <= 320 || (number >= 326 && number <= 331),
      );
    });
    expect(
      selectNextDownloads(chapters, count: 10, downloads: []).map((c) => c.id),
      [321, 322, 323, 324, 325, 332, 333, 334, 335],
    );
  });

  test('repeated batches advance past queued and completed entries', () {
    expect(
      selectNextDownloads(
        episodes(watched: 5),
        count: 5,
        downloads: [
          for (var id = 6; id <= 10; id++) queued(id),
          queued(11, completed: true),
        ],
      ).map((chapter) => chapter.id),
      [12, 13, 14, 15, 16],
    );
  });

  test('failed entries can be retried and the series end is bounded', () {
    expect(
      selectNextDownloads(
        episodes(watched: 23),
        count: 25,
        downloads: [queued(24, failed: true)],
      ).map((chapter) => chapter.id),
      [24, 25],
    );
  });

  test('next downloads count from the chapter the title would open', () {
    List<int?> from(int watched, int opening, {List<Download>? downloads}) {
      final chapters = episodes(watched: watched);
      return selectNextDownloadsFrom(
        chapters,
        chapters[opening - 1],
        count: 3,
        downloads: downloads ?? const [],
      ).map((chapter) => chapter.id).toList();
    }

    // Begun at episode 11 with nothing before it marked as watched.
    expect(from(0, 11), [11, 12, 13]);
    expect(from(0, 11, downloads: [queued(12, completed: true)]), [11, 13, 14]);
    // One that waits by itself is among those asked for.
    expect(from(0, 11, downloads: [queued(11)..byItself = true]), [11, 12, 13]);
    expect(from(0, 24), [24, 25]);
    // Downloaded to the end: the skipped ones are not taken instead.
    expect(
      from(0, 24, downloads: [queued(24), queued(25, completed: true)]),
      isEmpty,
    );
    // Opened again after it was watched: nothing follows, so the first unread.
    final skipped = episodes()..[24].isRead = true;
    expect(
      selectNextDownloadsFrom(
        skipped,
        skipped[24],
        count: 2,
        downloads: const [],
      ).map((chapter) => chapter.id),
      [1, 2],
    );
  });

  group('selectDownloadAhead', () {
    test('the next unread chapters after a downloaded one', () {
      final chapters = episodes(watched: 3);
      expect(
        selectDownloadAhead(
          chapters,
          chapters[3],
          count: 3,
          downloads: [queued(4, completed: true), queued(6)],
        ).map((chapter) => chapter.id),
        [5, 7, 8],
      );
    });

    test('nothing while reading a chapter that is not downloaded', () {
      final chapters = episodes();
      expect(
        selectDownloadAhead(chapters, chapters[0], count: 3, downloads: []),
        isEmpty,
      );
      expect(
        selectDownloadAhead(
          chapters,
          chapters[0],
          count: 3,
          downloads: [queued(1)],
        ),
        isEmpty,
      );
    });

    test('nothing past the last chapter', () {
      final chapters = episodes();
      expect(
        selectDownloadAhead(
          chapters,
          chapters.last,
          count: 3,
          downloads: [queued(25, completed: true)],
        ),
        isEmpty,
      );
    });
  });

  test('only a finished or started download is not queued again', () {
    expect(needsDownload(null), isTrue);
    expect(needsDownload(queued(1, failed: true)), isTrue);
    expect(needsDownload(queued(1)), isFalse);
    expect(needsDownload(queued(1, completed: true)), isFalse);
  });
}
