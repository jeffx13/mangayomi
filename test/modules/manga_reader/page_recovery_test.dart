// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/modules/manga_reader/utils/page_recovery.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/http/page_load_error.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getApplicationCachePath() async => path;
}

const _gone = PageLoadError(PageFailure.notFound, status: 404);
const _busy = PageLoadError(PageFailure.busy, status: 502);
const _broken = PageLoadError(PageFailure.other);

void main() {
  late Directory directory;
  late PathProviderPlatform previousPaths;
  late DateTime now;
  late List<UChapDataPreload> pages;
  late List<int?> asked;
  var host = 'old';

  final first = Chapter(id: 1, mangaId: 1, name: 'Chapter 1', url: '/c1');
  final second = Chapter(id: 2, mangaId: 1, name: 'Chapter 2', url: '/c2');

  GetChapterPagesModel model(Chapter chapter, int count, DateTime listedAt) =>
      GetChapterPagesModel(
        path: null,
        pageUrls: [
          for (var i = 0; i < count; i++)
            PageUrl('https://$host.test/${chapter.id}/$i'),
        ],
        isLocaleList: [],
        uChapDataPreload: [],
        localImagePaths: [],
        listedAt: listedAt,
      );

  List<UChapDataPreload> chapterPages(Chapter chapter, int count) {
    final list = model(chapter, count, now);
    return [
      for (var i = 0; i < count; i++)
        UChapDataPreload(chapter, null, list.pageUrls[i], false, i, list, i),
    ];
  }

  late PageRecovery recovery;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('page-recovery-');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(directory.path);
    now = DateTime(2000);
    host = 'old';
    asked = [];
    pages = [...chapterPages(first, 6), ...chapterPages(second, 2)];
    recovery = PageRecovery(
      pages: () => pages,
      listPages: (chapter) async {
        asked.add(chapter.id);
        host = 'new';
        return model(chapter, chapter == first ? 6 : 2, now);
      },
      onRenewed: () async {},
      now: () => now,
    );
  });

  tearDown(() {
    PathProviderPlatform.instance = previousPaths;
    directory.deleteSync(recursive: true);
  });

  test('a dead link gets its own chapter new ones, asked for once', () async {
    final url = pages[6].pageUrl!.url;

    final again = await Future.wait([
      recovery.recover(pages[6], _gone, url),
      recovery.recover(pages[7], _gone, pages[7].pageUrl!.url),
    ]);

    expect(again, [true, true]);
    expect(asked, [2]);
    expect(pages[7].pageUrl!.url, 'https://new.test/2/1');
    expect(pages[0].pageUrl!.url, 'https://old.test/1/0');

    // The new link is dead too: not asked for over and over.
    expect(
      await recovery.recover(pages[6], _gone, pages[6].pageUrl!.url),
      isFalse,
    );
    expect(asked, [2]);
  });

  test('a busy server gets new links only once the old ones are old', () async {
    final url = pages[0].pageUrl!.url;

    expect(await recovery.recover(pages[0], _busy, url), isFalse);
    expect(asked, isEmpty);

    now = now.add(PageRecovery.linkLifetime * 2);
    expect(await recovery.recover(pages[0], _busy, url), isTrue);
    expect(asked, [1]);
  });

  test('failed pages are tried again as the reader comes near', () {
    for (final i in [1, 3, 4]) {
      pages[i].fail(_busy, now);
    }
    pages[2].fail(_broken, now);

    recovery.approach(0);
    expect(pages[1].failure, isNull, reason: 'one page away: at once');
    expect(pages[1].reload.value, 1);
    expect(pages[3].reload.value, 0, reason: 'further on, left a while');

    now = now.add(PageRecovery.approachWait);
    recovery.approach(0, arrived: false);
    expect(pages[3].reload.value, 1);
    expect(pages[4].reload.value, 0, reason: 'too far to matter yet');
    expect(pages[2].reload.value, 0, reason: 'asking again cannot mend it');
  });

  test('Retry takes the failed pages nearby along', () async {
    pages[0].fail(_gone, now);
    pages[2].fail(_busy, now);
    pages[5].fail(_busy, now);

    await recovery.retry(pages[0], 0);

    expect(asked, [1]);
    expect(pages[0].pageUrl!.url, 'https://new.test/1/0');
    expect(
      [
        for (final i in [0, 2, 5]) pages[i].reload.value,
      ],
      [1, 1, 0],
    );
  });
}
