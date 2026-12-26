import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/chapter_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ChapterCache Tests', () {
    late ChapterCache cache;
    late Directory tempDir;

    setUp(() async {
      cache = ChapterCache();
      tempDir = await Directory.systemTemp.createTemp('chapter_cache_test_');
      cache.customCacheDir = tempDir;
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test(
      'putPageListToCache and getPageListFromCache round-trip works',
      () async {
        final chapter = Chapter(name: 'Ch 1', mangaId: 10, url: '/c1');
        final pages = [
          PageUrl(
            'https://example.com/1.jpg',
            headers: {'Referer': 'https://example.com'},
          ),
          PageUrl('https://example.com/2.jpg'),
        ];

        // Initially cache is empty
        final initial = await cache.getPageListFromCache(chapter);
        expect(initial, isNull);

        // Save to cache
        await cache.putPageListToCache(chapter, pages);

        // Read back from cache
        final cached = await cache.getPageListFromCache(chapter);
        expect(cached, isNotNull);
        expect(cached!.length, equals(2));
        expect(cached[0].url, equals('https://example.com/1.jpg'));
        expect(cached[0].headers?['Referer'], equals('https://example.com'));
        expect(cached[1].url, equals('https://example.com/2.jpg'));
      },
    );

    test('cache misses when chapter URL changes', () async {
      final oldChapter = Chapter(name: 'Ch 1', mangaId: 10, url: '/old-url');
      final newChapter = Chapter(name: 'Ch 1', mangaId: 10, url: '/new-url');
      final pages = [PageUrl('https://example.com/1.jpg')];

      await cache.putPageListToCache(oldChapter, pages);

      // Cache hit for old chapter
      expect(await cache.getPageListFromCache(oldChapter), isNotNull);

      // Cache miss for new chapter because URL changed
      expect(await cache.getPageListFromCache(newChapter), isNull);
      // and for another title's chapter at the same address
      final other = Chapter(name: 'Ch 1', mangaId: 11, url: '/old-url');
      expect(await cache.getPageListFromCache(other), isNull);
    });

    test('a cached page list expires after maxAge', () async {
      final chapter = Chapter(name: 'Ch 1', mangaId: 10, url: '/c1');
      final pages = [PageUrl('https://example.com/1.jpg')];
      final start = DateTime(2030);
      cache.now = () => start;
      addTearDown(() => cache.now = DateTime.now);

      await cache.putPageListToCache(chapter, pages);

      cache.now = () => start.add(ChapterCache.maxAge);
      expect(await cache.getPageListFromCache(chapter), isNotNull);
      cache.now = () =>
          start.add(ChapterCache.maxAge + const Duration(seconds: 1));
      expect(await cache.getPageListFromCache(chapter), isNull);
    });

    test('an expired list is kept for a source that does not answer', () async {
      final chapter = Chapter(name: 'Ch 1', mangaId: 10, url: '/c1');
      await cache.expire(chapter);
      await cache.putPageListToCache(chapter, [
        PageUrl('https://example.com/1.jpg', headers: {'Referer': 'x'}),
      ]);

      await cache.expire(chapter);

      expect(await cache.getPageListFromCache(chapter), isNull);
      final kept = await cache.getPageListFromCache(chapter, stale: true);
      expect(kept!.single.url, 'https://example.com/1.jpg');
      expect(kept.single.headers, {'Referer': 'x'});
    });

    test('remove and clear methods work properly', () async {
      final chapter1 = Chapter(name: 'Ch 1', mangaId: 10, url: '/c1');
      final chapter2 = Chapter(name: 'Ch 2', mangaId: 10, url: '/c2');
      final pages = [PageUrl('https://example.com/1.jpg')];

      await cache.putPageListToCache(chapter1, pages);
      await cache.putPageListToCache(chapter2, pages);

      expect(await cache.getPageListFromCache(chapter1), isNotNull);
      expect(await cache.getPageListFromCache(chapter2), isNotNull);

      // Remove chapter 1
      await cache.remove(chapter1);
      expect(await cache.getPageListFromCache(chapter1), isNull);
      expect(await cache.getPageListFromCache(chapter2), isNotNull);

      // Clear all
      final deleted = await cache.clear();
      expect(deleted, equals(1));
      expect(await cache.getPageListFromCache(chapter2), isNull);
    });

    test('trimCache evicts oldest entries when exceeding maxBytes', () async {
      final chapter1 = Chapter(name: 'Ch 1', mangaId: 1, url: '/c1');
      final chapter2 = Chapter(name: 'Ch 2', mangaId: 2, url: '/c2');
      final pages = [PageUrl('https://example.com/1.jpg')];

      await cache.putPageListToCache(chapter1, pages);
      for (final file in tempDir.listSync().whereType<File>()) {
        file.setLastModifiedSync(
          DateTime.now().subtract(const Duration(hours: 1)),
        );
      }
      await cache.putPageListToCache(chapter2, pages);

      expect(await cache.getPageListFromCache(chapter1), isNotNull);
      expect(await cache.getPageListFromCache(chapter2), isNotNull);

      // Force trim down to 1 byte — should evict oldest (chapter1) first
      await cache.trimCache(maxBytes: 1);

      // After trimming to 1 byte, both or at least chapter1 was evicted
      expect(await cache.getPageListFromCache(chapter1), isNull);
    });

    test("a title's web chapters keep their text, the least used go", () async {
      var time = DateTime(2026);
      cache.now = () => time = time.add(const Duration(minutes: 1));
      addTearDown(() => cache.now = DateTime.now);
      Chapter chapter(int i, {int title = 7}) =>
          Chapter(mangaId: title, name: '$i', url: '/$i');
      for (var i = 1; i <= ChapterCache.textsPerTitle; i++) {
        await cache.keepText(chapter(i), 'text $i');
      }
      await cache.keepText(chapter(1, title: 8), 'another title');
      // Read again, it is kept as it is; only the source replaces it.
      await cache.keepText(chapter(1), 'older');
      expect(await cache.getText(chapter(1)), 'text 1');
      await cache.keepText(chapter(2), 'anew', fresh: true);
      await cache.keepText(chapter(9), 'text 9');
      expect(
        [
          for (final i in [1, 2, 3, 9]) await cache.getText(chapter(i)),
        ],
        ['text 1', 'anew', null, 'text 9'],
      );
      expect(await cache.getText(chapter(1, title: 8)), 'another title');
      await cache.remove(chapter(9));
      expect(await cache.getText(chapter(9)), isNull);
    });
  });
}
