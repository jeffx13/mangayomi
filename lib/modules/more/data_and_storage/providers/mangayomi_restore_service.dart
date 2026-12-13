import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore_invalidation.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/custom_button_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/restore_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';

/// Service responsible for restoring Mangayomi native JSON backups.
class MangayomiRestoreService {
  const MangayomiRestoreService._();

  static Future<void> restore(
    Ref ref,
    Map<String, dynamic> backup, {
    bool full = true,
    bool merge = false,
    Map<String, bool> categoryDecisions = const {},
    Map<String, int> sourceDecisions = const {},
  }) async {
    final version = backup['version'];
    if (!["1", "2"].any((e) => e == version)) {
      throw "Failed to restore the backup";
    }

    final manga = (backup["manga"] as List?)
        ?.map((e) => Manga.fromJson(e)..itemType = convertToItemType(e))
        .toList();
    final chapters = (backup["chapters"] as List?)
        ?.map((e) => Chapter.fromJson(e))
        .toList();
    final categories = (backup["categories"] as List?)
        ?.map(
          (e) =>
              Category.fromJson(e)..forItemType = convertToItemTypeCategory(e),
        )
        .toList();
    final track = (backup["tracks"] as List?)
        ?.map((e) => Track.fromJson(e)..itemType = convertToItemType(e))
        .toList();
    final trackPreferences = (backup["trackPreferences"] as List?)
        ?.map((e) => TrackPreference.fromJson(e))
        .toList();
    final history = (backup["history"] as List?)
        ?.map((e) => History.fromJson(e)..itemType = convertToItemType(e))
        .toList();
    final downloads = (backup["downloads"] as List?)
        ?.map((e) => Download.fromJson(e))
        .toList();
    final settings = (backup["settings"] as List?)
        ?.map((e) => Settings.fromJson(e))
        .toList();
    final extensions = (backup["extensions"] as List?)
        ?.map((e) => Source.fromJson(e)..itemType = convertToItemType(e))
        .toList();
    final sourcesPrefs = (backup["extensions_preferences"] as List?)
        ?.map((e) => SourcePreference.fromJson(e))
        .toList();
    final updates = (backup["updates"] as List?)
        ?.map((e) => Update.fromJson(e))
        .toList();
    final customButtons = (backup["customButtons"] as List?)
        ?.map((e) => CustomButton.fromJson(e))
        .toList();

    final words = (backup["words"] as List?)
        ?.map((e) => VocabularyWord.fromJson(e))
        .toList();

    final currentSettings = settingsRepository.currentOrNull;
    await restoreRepository.run(() {
      // Never replaced: a word saved since the backup stays.
      if (words != null) _mergeWords(words);
      if (merge) {
        _mergeMangayomiBackup(
          manga: manga,
          chapters: chapters,
          categories: categories,
          history: history,
          updates: updates,
          tracks: track,
          categoryDecisions: categoryDecisions,
          sourceDecisions: sourceDecisions,
        );
        return;
      }
      // Only replace what the backup contains; anything it lacks stays as is.
      // A backup made with the library unticked wiped it, and one without the
      // chapters wiped every read mark, history and download record. What it
      // lacks is checked against the restored rows afterwards.
      final previousTitles = {
        for (final m in mangaRepository.getAll()) m.id!: _titleKey(m),
      };
      if (categories != null) {
        categoryRepository.clearSync();
        categoryRepository.putAllSync(categories);
      }
      if (manga != null) {
        for (final m in manga) {
          final bound = _decidedSource(m, sourceDecisions);
          if (bound == null) continue;
          m
            ..sourceId = bound.id
            ..source = bound.name;
        }
        mangaRepository.clearSync();
        mangaRepository.putAllSync(manga);
      }
      if (chapters != null) {
        chapterRepository.clearSync();
        final mangaMap = {for (var m in mangaRepository.getAll()) m.id!: m};
        final chaptersToPut = <Chapter>[];
        for (var chapter in chapters) {
          final manga = mangaMap[chapter.mangaId];
          if (manga != null) {
            chapter.manga.value = manga;
            chaptersToPut.add(chapter);
          }
        }
        chapterRepository.putAllSync(chaptersToPut);
        for (var chapter in chaptersToPut) {
          chapter.manga.saveSync();
        }
      }

      final chapterMap = {for (var c in chapterRepository.getAll()) c.id!: c};

      if (full && downloads != null) {
        downloadRepository.clearSync();
        final downloadsToPut = <Download>[];
        for (var download in downloads) {
          final chapter = chapterMap[download.id];
          if (chapter != null) {
            download.chapter.value = chapter;
            downloadsToPut.add(download);
          }
        }
        downloadRepository.putAllSync(downloadsToPut);
        for (var download in downloadsToPut) {
          download.chapter.saveSync();
        }
      }

      if (history != null) {
        historyRepository.clearSync();
        final historyToPut = <History>[];
        for (var element in history) {
          final chapter = chapterMap[element.chapterId];
          if (chapter != null &&
              (element.mangaId == null || chapter.mangaId == element.mangaId)) {
            element.chapter.value = chapter;
            historyToPut.add(element);
          }
        }
        historyRepository.putAllSync(historyToPut);
        for (var element in historyToPut) {
          element.chapter.saveSync();
        }
      }

      if (updates != null) {
        updateRepository.clearSync();
        final chapterMapByKey = {
          for (var c in chapterMap.values) "${c.mangaId}_${c.name}": c,
        };
        final updatesToPut = <Update>[];
        for (var update in updates) {
          final matchingChapter =
              chapterMapByKey["${update.mangaId}_${update.chapterName}"];
          if (matchingChapter != null) {
            update.chapter.value = matchingChapter;
            updatesToPut.add(update);
          }
        }
        updateRepository.putAllSync(updatesToPut);
        for (var update in updatesToPut) {
          update.chapter.saveSync();
        }
      }

      if (track != null) {
        trackRepository.clearSync();
        final mangaIds = {for (final m in mangaRepository.getAll()) m.id};
        trackRepository.putAllSync([
          for (final t in track)
            if (mangaIds.contains(t.mangaId)) t,
        ]);
      }

      // Rows the backup lacks stay only where they still point at the same
      // title, chapter and name they did.
      if (manga != null || chapters != null) {
        final sameTitles = manga == null
            ? null
            : {
                for (final m in manga)
                  if (previousTitles[m.id] == _titleKey(m)) m.id,
              };
        if (sameTitles != null && chapters == null) {
          for (final c in chapterRepository.getAll()) {
            if (!sameTitles.contains(c.mangaId)) {
              chapterRepository.deleteSync(c.id!);
            }
          }
        }
        if (sameTitles != null && track == null) {
          for (final t in trackRepository.getAll()) {
            if (!sameTitles.contains(t.mangaId)) {
              trackRepository.deleteSync(t.id!);
            }
          }
        }
        if (history == null) {
          for (final h in historyRepository.getAll()) {
            final chapter = chapterRepository.findByIdSync(h.chapterId ?? -1);
            if (chapter == null ||
                (h.mangaId != null && chapter.mangaId != h.mangaId)) {
              historyRepository.deleteSync(h.id!);
            }
          }
        }
        if (updates == null) {
          for (final u in updateRepository.getAll()) {
            final chapter = chapterRepository.findByMangaIdAndName(
              u.mangaId,
              u.chapterName,
            );
            if (chapter == null) updateRepository.deleteSync(u.id!);
          }
        }
      }

      if (full) {
        if (trackPreferences != null) {
          trackRepository.clearPreferencesSync();
          trackRepository.putAllPreferencesSync(trackPreferences);
        }
        if (extensions != null) {
          sourceRepository.clearSync();
          sourceRepository.putAllSync(extensions);
        }
        if (sourcesPrefs != null) {
          sourcePreferenceRepository.clearSync();
          sourcePreferenceRepository.putAllSync(sourcesPrefs);
        }
        if (settings != null) {
          settingsRepository.clearSync();
          settingsRepository.putAllSync(
            settings
                .map(
                  (settings) => currentSettings == null
                      ? settings
                      : _preserveDeviceLocalSettings(settings, currentSettings),
                )
                .toList(),
          );
        }
        if (customButtons != null) {
          customButtonRepository.clearSync();
          customButtonRepository.putAllSync(customButtons);
        }
      }
    });
    // A download mark without its files here (a backup from another device)
    // showed a downloaded chapter that couldn't be opened.
    if (full &&
        !merge &&
        (downloads != null || manga != null || chapters != null)) {
      final missing = <int>[];
      for (final download in downloadRepository.getAll()) {
        if (!(download.isDownload ?? false)) continue;
        final chapter = download.chapter.value;
        // A local archive is its own file, kept where it was added from.
        if (chapter?.manga.value?.isLocalArchive ?? false) continue;
        if (chapter == null || !await chapter.hasDownloadedFiles()) {
          missing.add(download.id!);
        }
      }
      if (missing.isNotEmpty) await downloadRepository.deleteAll(missing);
    }
    if (full) {
      invalidateCommonRestoreState(ref, clearPendingChanges: !merge);
    }
  }

  static void _mergeWords(List<VocabularyWord> words) {
    for (final word in words) {
      final existing =
          (word.clientId == null
              ? null
              : vocabularyRepository.getByClientId(word.clientId!)) ??
          vocabularyRepository.find(word.word, word.sentence);
      if (existing != null) {
        if ((existing.updatedAt ?? 0) >= (word.updatedAt ?? 0)) continue;
        word
          ..id = existing.id
          ..clientId = existing.clientId ?? word.clientId;
      }
      vocabularyRepository.putSync(word);
    }
  }

  static void _mergeMangayomiBackup({
    required List<Manga>? manga,
    required List<Chapter>? chapters,
    required List<Category>? categories,
    required List<History>? history,
    required List<Update>? updates,
    required List<Track>? tracks,
    required Map<String, bool> categoryDecisions,
    required Map<String, int> sourceDecisions,
  }) {
    // Every row the merge adds or changes is stamped, so the incremental
    // sync after it sends exactly those and nothing else.
    final now = DateTime.now().millisecondsSinceEpoch;
    final oldToNewCategoryId = <int, int>{};
    if (categories != null) {
      final existingCategories = categoryRepository.getAll();
      for (final category in categories) {
        final oldId = category.id;
        final existing = existingCategories.firstWhereOrNull(
          (c) =>
              c.name == category.name && c.forItemType == category.forItemType,
        );
        if (categoryDecisions[category.name] == false) continue;
        if (existing != null) {
          if (oldId != null) oldToNewCategoryId[oldId] = existing.id!;
          continue;
        }
        category.id = null;
        category.updatedAt = now;
        categoryRepository.putSync(category);
        if (oldId != null) oldToNewCategoryId[oldId] = category.id!;
      }
    }

    final oldToNewMangaId = <int, int>{};
    if (manga != null) {
      final existingMangaByKey = {
        for (final m in mangaRepository.getAll())
          if (m.link != null) '${m.itemType.index}|${m.link}': m,
      };
      for (final tempManga in manga) {
        final oldId = tempManga.id;
        final key = '${tempManga.itemType.index}|${tempManga.link}';
        final existing = tempManga.link != null
            ? existingMangaByKey[key]
            : null;
        final remappedCategories = (tempManga.categories ?? [])
            .map((id) => oldToNewCategoryId[id])
            .whereType<int>()
            .toList();
        if (existing != null) {
          final becomesFavorite =
              (tempManga.favorite ?? false) && existing.favorite != true;
          final categories = {
            ...?existing.categories,
            ...remappedCategories,
          }.toList();
          if (becomesFavorite ||
              categories.length != (existing.categories?.length ?? 0)) {
            existing.updatedAt = now;
          }
          if (becomesFavorite) existing.favorite = true;
          existing.categories = categories;
          mangaRepository.putSync(existing);
          if (oldId != null) oldToNewMangaId[oldId] = existing.id!;
          continue;
        }
        final originalSourceName = tempManga.source ?? "Unknown";
        final boundSource =
            _decidedSource(tempManga, sourceDecisions) ??
            installedSourcesFor(tempManga.itemType).firstWhereOrNull(
              (s) => s.name?.toLowerCase() == originalSourceName.toLowerCase(),
            );
        tempManga.id = null;
        tempManga.updatedAt = now;
        tempManga.categories = remappedCategories;
        if (boundSource != null) {
          tempManga.sourceId = boundSource.id;
          tempManga.source = boundSource.name;
        } else {
          tempManga.sourceId = null;
        }
        mangaRepository.putSync(tempManga);
        if (oldId != null) oldToNewMangaId[oldId] = tempManga.id!;
      }
    }

    final oldToNewChapterId = <int, int>{};
    if (chapters != null) {
      final chapterIndexByMangaId = <int, _MangaChapterIndex>{};
      for (final tempChapter in chapters) {
        final newMangaId = tempChapter.mangaId != null
            ? oldToNewMangaId[tempChapter.mangaId]
            : null;
        if (newMangaId == null) continue;
        final index = chapterIndexByMangaId.putIfAbsent(
          newMangaId,
          () => _MangaChapterIndex.fromChapters(
            chapterRepository.getAllByMangaId(newMangaId),
          ),
        );
        final existingChapter = index.findMatch(tempChapter);
        if (existingChapter != null) {
          if (_reconcileChapterReadingState(existingChapter, tempChapter)) {
            chapterRepository.putSync(existingChapter..updatedAt = now);
          }
          if (tempChapter.id != null && existingChapter.id != null) {
            oldToNewChapterId[tempChapter.id!] = existingChapter.id!;
          }
          continue;
        }
        final mangaRef = mangaRepository.findById(newMangaId);
        if (mangaRef == null) continue;
        final oldId = tempChapter.id;
        tempChapter.id = null;
        tempChapter.updatedAt = now;
        tempChapter.mangaId = newMangaId;
        chapterRepository.putSync(tempChapter..manga.value = mangaRef);
        tempChapter.manga.saveSync();
        index.add(tempChapter);
        if (oldId != null) oldToNewChapterId[oldId] = tempChapter.id!;
      }
    }

    if (history != null) {
      final historyByMangaId = <int, List<History>>{};
      for (final tempHistory in history) {
        final newChapterId = tempHistory.chapterId != null
            ? oldToNewChapterId[tempHistory.chapterId]
            : null;
        final newMangaId = tempHistory.mangaId != null
            ? oldToNewMangaId[tempHistory.mangaId]
            : null;
        if (newChapterId == null || newMangaId == null) continue;
        final chapterRef = chapterRepository.findByIdSync(newChapterId);
        if (chapterRef == null) continue;

        final existingList = historyByMangaId.putIfAbsent(
          newMangaId,
          () => historyRepository.getAllByMangaId(newMangaId).toList(),
        );
        final existing = _pickHistoryToMerge(existingList, newChapterId);
        if (existing != null) {
          final existingTime = existing.readingTimeSeconds ?? 0;
          final incomingTime = tempHistory.readingTimeSeconds ?? 0;
          final mergedTime = incomingTime > existingTime
              ? incomingTime
              : existingTime;
          final incomingIsNewer = _isIncomingNewer(
            existingUpdatedAt: existing.updatedAt,
            existingDate: existing.date,
            incomingUpdatedAt: tempHistory.updatedAt,
            incomingDate: tempHistory.date,
          );
          if (incomingIsNewer) {
            existing
              ..mangaId = newMangaId
              ..chapterId = newChapterId
              ..chapter.value = chapterRef
              ..date = tempHistory.date ?? existing.date
              ..updatedAt = now
              ..readingTimeSeconds = mergedTime;
            historyRepository.putSync(existing);
            existing.chapter.saveSync();
          } else if (mergedTime > existingTime) {
            // Not stamped: the row's position is still the older one.
            existing.readingTimeSeconds = mergedTime;
            historyRepository.putSync(existing);
          }
          continue;
        }

        tempHistory.id = null;
        tempHistory.updatedAt = now;
        tempHistory.mangaId = newMangaId;
        tempHistory.chapterId = newChapterId;
        historyRepository.putSync(tempHistory..chapter.value = chapterRef);
        tempHistory.chapter.saveSync();
        existingList.add(tempHistory);
      }
    }

    if (updates != null) {
      final updatesByMangaAndName = <int, Map<String, Update>>{};
      for (final tempUpdate in updates) {
        final newMangaId = tempUpdate.mangaId != null
            ? oldToNewMangaId[tempUpdate.mangaId]
            : null;
        final chapterName = tempUpdate.chapterName;
        if (newMangaId == null || chapterName == null) continue;
        final chapter = chapterRepository.findByMangaIdAndName(
          newMangaId,
          chapterName,
        );
        if (chapter == null) continue;

        final existingByName = updatesByMangaAndName.putIfAbsent(
          newMangaId,
          () => {
            for (final u in updateRepository.getAllByMangaId(newMangaId))
              if (u.chapterName != null) u.chapterName!: u,
          },
        );
        final existing = existingByName[chapterName];
        if (existing != null) {
          if (_isIncomingNewer(
            existingUpdatedAt: existing.updatedAt,
            existingDate: existing.date,
            incomingUpdatedAt: tempUpdate.updatedAt,
            incomingDate: tempUpdate.date,
          )) {
            existing
              ..date = tempUpdate.date ?? existing.date
              ..updatedAt = now
              ..chapter.value = chapter;
            updateRepository.putSync(existing);
            existing.chapter.saveSync();
          }
          continue;
        }

        tempUpdate.id = null;
        tempUpdate.updatedAt = now;
        tempUpdate.mangaId = newMangaId;
        updateRepository.putSync(tempUpdate..chapter.value = chapter);
        tempUpdate.chapter.saveSync();
        existingByName[chapterName] = tempUpdate;
      }
    }

    if (tracks != null) {
      for (final tempTrack in tracks) {
        final newMangaId = tempTrack.mangaId != null
            ? oldToNewMangaId[tempTrack.mangaId]
            : null;
        if (newMangaId == null) continue;
        final existing = trackRepository.findBySyncIdAndMangaId(
          tempTrack.syncId,
          newMangaId,
        );
        // A title already tracked keeps the link it has.
        if (existing != null) continue;
        tempTrack
          ..id = null
          ..updatedAt = now
          ..mangaId = newMangaId;
        trackRepository.putSync(tempTrack);
      }
    }
  }

  static String _titleKey(Manga manga) =>
      '${manga.itemType.index}|${manga.link}';

  static Source? _decidedSource(Manga manga, Map<String, int> decisions) {
    final id = decisions[manga.source ?? "Unknown"];
    return id == null ? null : sourceRepository.getById(id);
  }

  /// Takes what [incoming] adds to [existing]: reading state from the newer
  /// row, and every highlight of either.
  static bool _reconcileChapterReadingState(
    Chapter existing,
    Chapter incoming,
  ) {
    var changed = _reconcileProgress(existing, incoming);
    final notes = mergeAnnotations(existing.annotations, incoming.annotations);
    if (!identical(notes, existing.annotations)) {
      existing
        ..annotations = notes
        ..updatedAt = DateTime.now().millisecondsSinceEpoch;
      changed = true;
    }
    return changed;
  }

  static bool _reconcileProgress(Chapter existing, Chapter incoming) {
    final existingUpdatedAt = existing.updatedAt ?? 0;
    final incomingUpdatedAt = incoming.updatedAt ?? 0;
    if (existingUpdatedAt > incomingUpdatedAt) return false;

    var changed = false;
    if (incomingUpdatedAt > existingUpdatedAt) {
      if (incoming.isRead != null && existing.isRead != incoming.isRead) {
        existing.isRead = incoming.isRead;
        changed = true;
      }
      if (incoming.isBookmarked != null &&
          existing.isBookmarked != incoming.isBookmarked) {
        existing.isBookmarked = incoming.isBookmarked;
        changed = true;
      }
      if ((incoming.lastPageRead ?? '').isNotEmpty &&
          existing.lastPageRead != incoming.lastPageRead) {
        existing.lastPageRead = incoming.lastPageRead;
        changed = true;
      }
      if ((incoming.position ?? '').isNotEmpty &&
          existing.position != incoming.position) {
        existing.position = incoming.position;
        changed = true;
      }
      if (existing.updatedAt != incoming.updatedAt) {
        existing.updatedAt = incoming.updatedAt;
        changed = true;
      }
      return changed;
    }

    // Equal timestamps (including both 0): merge reading progress additively.
    if (incoming.isRead == true && existing.isRead != true) {
      existing.isRead = true;
      changed = true;
    }
    if (incoming.isBookmarked == true && existing.isBookmarked != true) {
      existing.isBookmarked = true;
      changed = true;
    }
    if ((existing.lastPageRead ?? '').isEmpty &&
        (incoming.lastPageRead ?? '').isNotEmpty) {
      existing.lastPageRead = incoming.lastPageRead;
      changed = true;
    }
    if ((existing.position ?? '').isEmpty &&
        (incoming.position ?? '').isNotEmpty) {
      existing.position = incoming.position;
      changed = true;
    }
    return changed;
  }

  static History? _pickHistoryToMerge(List<History> entries, int chapterId) {
    if (entries.isEmpty) return null;
    final byChapter = entries.firstWhereOrNull((h) => h.chapterId == chapterId);
    if (byChapter != null) return byChapter;
    return entries.reduce(
      (best, current) =>
          _isIncomingNewer(
            existingUpdatedAt: best.updatedAt,
            existingDate: best.date,
            incomingUpdatedAt: current.updatedAt,
            incomingDate: current.date,
          )
          ? current
          : best,
    );
  }

  static bool _isIncomingNewer({
    required int? existingUpdatedAt,
    required String? existingDate,
    required int? incomingUpdatedAt,
    required String? incomingDate,
  }) {
    final existingTs = existingUpdatedAt ?? 0;
    final incomingTs = incomingUpdatedAt ?? 0;
    if (existingTs > 0 && incomingTs > 0 && existingTs != incomingTs) {
      return incomingTs > existingTs;
    }
    final existingEffective = existingTs > 0
        ? existingTs
        : (int.tryParse(existingDate ?? '') ?? 0);
    final incomingEffective = incomingTs > 0
        ? incomingTs
        : (int.tryParse(incomingDate ?? '') ?? 0);
    if (incomingEffective != existingEffective) {
      return incomingEffective > existingEffective;
    }
    return (int.tryParse(incomingDate ?? '') ?? 0) >
        (int.tryParse(existingDate ?? '') ?? 0);
  }

  static Settings _preserveDeviceLocalSettings(
    Settings incoming,
    Settings current,
  ) {
    return incoming
      ..id = current.id
      ..localFolders = current.localFolders
      ..namedLocalFolders = current.namedLocalFolders
      ..downloadLocalFolderName = current.downloadLocalFolderName
      ..downloadLocation = current.downloadLocation
      ..askDownloadDestination = current.askDownloadDestination
      ..androidProxyServer = current.androidProxyServer
      ..jrePath = current.jrePath
      ..extensionServerPath = current.extensionServerPath
      ..cookiesList = (incoming.cookiesList ?? []).isEmpty
          ? current.cookiesList
          : incoming.cookiesList;
  }
}

/// Per-manga chapter index used during merge restore to resolve existing
/// chapters by non-empty URL first, then by name/scanlator or archive path.
class _MangaChapterIndex {
  _MangaChapterIndex();

  final Map<String, Chapter> _byUrl = {};
  final Map<(String, String), Chapter> _byNameAndScanlator = {};
  final Map<String, Chapter> _byName = {};
  final Map<String, Chapter> _byArchivePath = {};

  factory _MangaChapterIndex.fromChapters(List<Chapter> chapters) {
    final index = _MangaChapterIndex();
    for (final chapter in chapters) {
      index.add(chapter);
    }
    return index;
  }

  void add(Chapter chapter) {
    final url = chapter.url;
    if (url != null && url.isNotEmpty) {
      _byUrl.putIfAbsent(url, () => chapter);
    }
    final name = chapter.name;
    if (name != null && name.isNotEmpty) {
      final scanlator = (chapter.scanlator ?? '').trim();
      _byNameAndScanlator.putIfAbsent((name, scanlator), () => chapter);
      _byName.putIfAbsent(name, () => chapter);
    }
    final archivePath = chapter.archivePath;
    if (archivePath != null && archivePath.isNotEmpty) {
      _byArchivePath.putIfAbsent(archivePath, () => chapter);
    }
  }

  Chapter? findMatch(Chapter incoming) {
    final url = incoming.url;
    if (url != null && url.isNotEmpty) {
      return _byUrl[url];
    }
    final name = incoming.name;
    if (name != null && name.isNotEmpty) {
      final scanlator = (incoming.scanlator ?? '').trim();
      final exact = _byNameAndScanlator[(name, scanlator)];
      if (exact != null) return exact;
      if (scanlator.isEmpty) {
        return _byName[name];
      }
      final unscoped = _byNameAndScanlator[(name, '')];
      if (unscoped != null) return unscoped;
    }
    final archivePath = incoming.archivePath;
    if (archivePath != null && archivePath.isNotEmpty) {
      return _byArchivePath[archivePath];
    }
    return null;
  }
}
