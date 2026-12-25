import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;

/// The disk cache of chapters' page lists and web chapters' text.
class ChapterCache {
  static final ChapterCache _instance = ChapterCache._internal();
  ChapterCache._internal();
  factory ChapterCache() => _instance;

  static const String cacheFolderName = 'chapter_disk_cache';

  /// How long a cached page list is trusted: sources may sign image URLs
  /// that stop working after a while.
  static const Duration maxAge = Duration(hours: 12);

  @visibleForTesting
  DateTime Function() now = DateTime.now;

  static bool _isLoopbackProxyUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    return (uri.host == '127.0.0.1' ||
            uri.host == 'localhost' ||
            uri.host == '::1') &&
        uri.path.startsWith('/image/');
  }

  @visibleForTesting
  Directory? customCacheDir;

  Future<Directory> _getCacheDirectory() async {
    if (customCacheDir != null) {
      if (!await customCacheDir!.exists()) {
        await customCacheDir!.create(recursive: true);
      }
      return customCacheDir!;
    }
    final dir = await StorageProvider().getCacheDirectory(cacheFolderName);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String getKey(Chapter chapter) {
    return '${chapter.mangaId}_${chapter.url}';
  }

  Future<File> _getCacheFile(Chapter chapter) async {
    final dir = await _getCacheDirectory();
    final hash = keyToMd5(getKey(chapter));
    return File('${dir.path}/$hash.json');
  }

  /// Null when missing, corrupt or, unless [stale] will do, older than [maxAge].
  Future<List<PageUrl>?> getPageListFromCache(
    Chapter chapter, {
    bool stale = false,
  }) async {
    try {
      final file = await _getCacheFile(chapter);
      if (!await file.exists()) {
        return null;
      }

      final content = await file.readAsString();
      if (content.isEmpty) return null;

      final dynamic decoded = jsonDecode(content);
      if (decoded is! Map<String, dynamic>) return null;

      final stamp = decoded['timestamp'];
      if (stamp is! int ||
          (!stale &&
              now().millisecondsSinceEpoch - stamp > maxAge.inMilliseconds)) {
        return null;
      }

      final pagesRaw = decoded['pages'] as List?;
      if (pagesRaw == null || pagesRaw.isEmpty) return null;

      final pageUrls = <PageUrl>[];
      for (final item in pagesRaw) {
        if (item is Map<String, dynamic>) {
          final url = item['url'] as String? ?? '';
          final headers = (item['headers'] as Map?)?.cast<String, String>();
          pageUrls.add(PageUrl(url, headers: headers));
        } else if (item is String) {
          pageUrls.add(PageUrl(item));
        }
      }

      if (pageUrls.any((p) => _isLoopbackProxyUrl(p.url))) {
        try {
          await file.delete();
        } catch (error, stackTrace) {
          recordError(error, stack: stackTrace, source: 'chapter_cache');
        }
        return null;
      }

      return pageUrls.isNotEmpty ? pageUrls : null;
    } catch (error, stackTrace) {
      // The pages are asked of the source again instead.
      recordError(
        error,
        stack: stackTrace,
        source: 'chapter_cache',
        level: LogLevel.warning,
      );
      return null;
    }
  }

  /// When the cached list of [chapter]'s pages was asked of the source.
  Future<DateTime?> listedAt(Chapter chapter) async {
    try {
      final file = await _getCacheFile(chapter);
      if (!await file.exists()) return null;
      final stamp = (jsonDecode(await file.readAsString()) as Map)['timestamp'];
      return stamp is int ? DateTime.fromMillisecondsSinceEpoch(stamp) : null;
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'chapter_cache');
      return null;
    }
  }

  Future<void> putPageListToCache(Chapter chapter, List<PageUrl> pages) async {
    try {
      // Do not cache empty, placeholder, or transient loopback proxy page lists
      if (pages.isEmpty ||
          pages.every((p) => p.url.isEmpty) ||
          pages.any((p) => _isLoopbackProxyUrl(p.url))) {
        return;
      }

      final file = await _getCacheFile(chapter);
      final data = {
        'timestamp': now().millisecondsSinceEpoch,
        'chapterUrl': chapter.url,
        'pages': pages
            .map(
              (p) => {
                'url': p.url,
                if (p.headers != null) 'headers': p.headers,
              },
            )
            .toList(),
      };

      await file.writeAsString(jsonEncode(data), flush: true);
      // Not awaited: the chapter being opened waits on this write.
      unawaited(trimCache());
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'chapter_cache');
    }
  }

  static const int maxCacheSizeBytes = 100 * 1024 * 1024;

  /// Has the source asked for [chapter]'s pages at its next opening. The list
  /// stays, for when the source does not answer.
  Future<void> expire(Chapter chapter) async {
    try {
      final file = await _getCacheFile(chapter);
      if (!await file.exists()) return;
      final list = jsonDecode(await file.readAsString()) as Map;
      await file.writeAsString(
        jsonEncode({...list, 'timestamp': 0}),
        flush: true,
      );
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'chapter_cache');
    }
  }

  Future<void> remove(Chapter chapter) async {
    try {
      final file = await _getCacheFile(chapter);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'chapter_cache');
    }
    await removeText(chapter);
  }

  /// How many web chapters' text a title keeps.
  static const int textsPerTitle = 5;

  Future<File> _getTextFile(Chapter chapter) async {
    final dir = await _getCacheDirectory();
    final hash = keyToMd5(getKey(chapter));
    return File('${dir.path}/text-${chapter.mangaId}-$hash.json');
  }

  /// The text of the web chapter [chapter], if kept.
  Future<String?> getText(Chapter chapter) async {
    try {
      final file = await _getTextFile(chapter);
      if (!await file.exists()) return null;
      return (jsonDecode(await file.readAsString()) as Map)['text'] as String?;
    } catch (error, stackTrace) {
      recordError(
        error,
        stack: stackTrace,
        source: 'chapter_cache',
        level: LogLevel.warning,
      );
      return null;
    }
  }

  /// A kept copy is only marked used unless [text] is [fresh]; a title's least
  /// recently used go.
  Future<void> keepText(
    Chapter chapter,
    String text, {
    bool fresh = false,
  }) async {
    try {
      final file = await _getTextFile(chapter);
      if (!fresh && await file.exists()) {
        await file.setLastModified(now());
        return;
      }
      await file.writeAsString(jsonEncode({'text': text}), flush: true);
      await file.setLastModified(now());
      final mine = 'text-${chapter.mangaId}-';
      final kept = [
        for (final entry in await (await _getCacheDirectory()).list().toList())
          if (entry is File && p.basename(entry.path).startsWith(mine)) entry,
      ];
      if (kept.length <= textsPerTitle) return;
      final used = {for (final f in kept) f: await f.lastModified()};
      kept.sort((a, b) => used[b]!.compareTo(used[a]!));
      for (final old in kept.skip(textsPerTitle)) {
        await old.delete();
      }
      unawaited(trimCache());
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'chapter_cache');
    }
  }

  Future<void> removeText(Chapter chapter) async {
    try {
      final file = await _getTextFile(chapter);
      if (await file.exists()) await file.delete();
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'chapter_cache');
    }
  }

  /// Trims the cache directory oldest-written first
  /// until the total size is below [maxBytes].
  Future<void> trimCache({int maxBytes = maxCacheSizeBytes}) async {
    try {
      final dir = await _getCacheDirectory();
      if (!await dir.exists()) return;

      // Asynchronously: this runs each time a chapter's pages are cached, on
      // the thread that also draws the app, over every chapter cached so far.
      final files = await dir
          .list()
          .where((entity) => entity is File && entity.path.endsWith('.json'))
          .cast<File>()
          .toList();

      int currentSize = 0;
      final fileStats = <({File file, int size, DateTime modified})>[];

      for (final file in files) {
        try {
          final stat = await file.stat();
          currentSize += stat.size;
          fileStats.add((file: file, size: stat.size, modified: stat.modified));
        } catch (error, stackTrace) {
          recordError(error, stack: stackTrace, source: 'chapter_cache');
        }
      }

      if (currentSize <= maxBytes) return;

      fileStats.sort((a, b) => a.modified.compareTo(b.modified));

      for (final item in fileStats) {
        if (currentSize <= maxBytes) break;
        try {
          await item.file.delete();
          currentSize -= item.size;
        } catch (error, stackTrace) {
          recordError(error, stack: stackTrace, source: 'chapter_cache');
        }
      }
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'chapter_cache');
    }
  }

  /// Clears all that is cached of chapters.
  Future<int> clear() async {
    int deletedCount = 0;
    try {
      final dir = await _getCacheDirectory();
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          if (entity is File && entity.path.endsWith('.json')) {
            try {
              await entity.delete();
              deletedCount++;
            } catch (error, stackTrace) {
              recordError(error, stack: stackTrace, source: 'chapter_cache');
            }
          }
        }
      }
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'chapter_cache');
    }
    return deletedCount;
  }
}
