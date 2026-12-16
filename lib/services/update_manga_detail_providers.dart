import 'package:collection/collection.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/fetch_interval.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
part 'update_manga_detail_providers.g.dart';

@riverpod
Future<dynamic> updateMangaDetail(
  Ref ref, {
  required int? mangaId,
  required bool isInit,
  bool showToast = true,
}) async {
  // Taken before the first await: this provider may be disposed by the end.
  final updateErrors = ref.read(updateErrorsProvider.notifier);
  try {
    final initialManga = mangaRepository.findById(mangaId!);
    if (initialManga == null) return;
    var manga = initialManga;

    manga.chapters.loadSync();

    if ((manga.isLocalArchive ?? false) ||
        (manga.chapters.isNotEmpty && isInit)) {
      return;
    }
    final source = getSource(
      manga.lang!,
      manga.source!,
      manga.sourceId,
      installedOnly: true,
    );
    if (source == null) return;
    final requestedLink = manga.link;
    final requestedSourceId = manga.sourceId;
    final requestedSource = manga.source;
    final requestedLang = manga.lang;
    final requestedItemType = manga.itemType;

    final getManga = await ref.read(
      getDetailProvider(url: manga.link!, source: source).future,
    );

    final genre =
        getManga.genre
            ?.map((e) => e.toString().trim())
            .toList()
            .toSet()
            .toList() ??
        [];

    final imgUrl = getManga.imageUrl.trimmedOrDefault(manga.imageUrl);
    final now = DateTime.now().millisecondsSinceEpoch;

    manga
      ..imageUrl = imgUrl == null
          ? null
          : imgUrl.startsWith('http')
          ? imgUrl
          : '${source.baseUrl ?? ''}/${imgUrl.getUrlWithoutDomain}'
      ..name = getManga.name.trimmedOrDefault(manga.name)
      ..genre = (genre.isEmpty ? null : genre) ?? manga.genre ?? []
      ..author = getManga.author.trimmedOrDefault(manga.author) ?? ""
      ..artist = getManga.artist.trimmedOrDefault(manga.artist) ?? ""
      ..status = getManga.status == Status.unknown
          ? manga.status
          : getManga.status ?? Status.unknown
      ..description =
          getManga.description.trimmedOrDefault(manga.description) ?? ""
      ..link = getManga.link.trimmedOrDefault(manga.link)
      ..source = manga.source
      ..lang = manga.lang
      ..itemType = source.itemType
      ..lastUpdate = now
      ..updatedAt = now;

    final chaps = getManga.chapters;

    final metadata = manga;
    final aliases = <int, Chapter>{};
    final dropped = <int, int?>{};
    void announce() => chapterRepository.afterConsolidation(aliases, dropped);
    await mangaRepository.writeTransactionAsync(() async {
      // Reading, another refresh, or source migration may have changed the
      // stored objects while the network request was in flight.
      final current = await mangaRepository.findByIdAsync(mangaId);
      if (current == null ||
          current.link != requestedLink ||
          current.sourceId != requestedSourceId ||
          current.source != requestedSource ||
          current.lang != requestedLang ||
          current.itemType != requestedItemType) {
        return;
      }
      final originalChapters = await chapterRepository.getAllByMangaIds([
        mangaId,
      ]);
      final consolidated = await chapterRepository.consolidateDuplicatesAsync(
        originalChapters,
        mangaName: current.name ?? '',
        now: now,
        isScheduled: isDownloadScheduled,
        resolveDirectories: downloadedMangaDirectories,
      );
      aliases.addAll(consolidated.canonicalById);
      dropped.addAll(consolidated.removedClientIds);
      final syncedBefore = _synced(current);
      current
        ..imageUrl = metadata.imageUrl
        // Storage paths include the work/chapter labels. Metadata changes must
        // not strand completed archives or partial download folders.
        ..name = consolidated.storageIds.isNotEmpty
            ? current.name
            : metadata.name
        ..genre = metadata.genre
        ..author = metadata.author
        ..artist = metadata.artist
        ..status = metadata.status
        ..description = metadata.description
        ..link = metadata.link
        ..itemType = metadata.itemType
        ..lastUpdate = now;
      if (_synced(current) != syncedBefore) current.updatedAt = now;
      manga = current;
      final savedMangaId = await mangaRepository.putAsync(manga);

      if (chaps == null || chaps.isEmpty) return;

      final existingChapters = consolidated.chapters;
      final title = manga.name ?? '';

      final existingByUrl = <String, Chapter>{};
      for (final c in originalChapters) {
        final key = _urlKey(c.url);
        if (key == null) continue;
        final prior = existingByUrl[key];
        if (prior != null &&
            ((prior.isRead ?? false) ||
                (prior.lastPageRead ?? '').isNotEmpty)) {
          continue;
        }
        existingByUrl[key] = consolidated.canonicalById[c.id] ?? c;
      }

      final listed = _withoutRepeats(title, chaps);
      final stored = _storedRows(
        title,
        listed,
        existingByUrl,
        existingChapters,
      );
      final alreadyRead = _readElsewhere(title, existingChapters);

      final rows = <Chapter>[];
      final newChapters = <Chapter>[];
      // Those the source lists again, as they were.
      final known = <Chapter, Object>{};
      for (final (i, chap) in listed.indexed) {
        final url = chap.url!.trim();
        final existing = stored[i];
        if (existing == null) {
          final newChapter = Chapter(
            name: chap.name ?? '',
            url: url,
            dateUpload: (chap.dateUpload ?? '').isEmpty
                ? now.toString()
                : chap.dateUpload.toString(),
            scanlator: chap.scanlator ?? '',
            mangaId: savedMangaId,
            updatedAt: now,
            isFiller: chap.isFiller,
            thumbnailUrl: chap.thumbnailUrl,
            description: chap.description,
            downloadSize: chap.downloadSize,
            duration: chap.duration,
            number: chap.number,
            isExtra: chap.extra ?? false,
          )..manga.value = manga;

          if (alreadyRead(chap)) {
            newChapter.isRead = true;
            newChapter.lastPageRead = "1";
          }

          rows.add(newChapter);
          newChapters.add(newChapter);
        } else {
          final active =
              consolidated.activeIds.contains(existing.id) ||
              isDownloadScheduled(existing.id);
          final kept = consolidated.storageIds.contains(existing.id) || active;
          if (!active && existing.url != url) {
            ChapterCache().remove(existing);
          }
          final syncedBefore = _syncedChapter(existing);
          known[existing] = _fromSource(existing);
          existing
            ..name = kept ? existing.name : chap.name
            ..url = active ? existing.url : url
            ..scanlator = kept ? existing.scanlator : chap.scanlator
            ..isFiller = chap.isFiller
            ..thumbnailUrl = chap.thumbnailUrl
            ..description = chap.description
            ..downloadSize = chap.downloadSize
            ..duration = chap.duration
            ..dateUpload = (chap.dateUpload ?? '').isEmpty
                ? existing.dateUpload
                : chap.dateUpload
            ..number = chap.number
            ..isExtra = chap.extra ?? false;
          if (_syncedChapter(existing) != syncedBefore) {
            existing.updatedAt = now;
          }
          rows.add(existing);
        }
      }
      final oldestFirst = setPlaces(title, rows);

      // Most titles come back as they were, some with thousands of chapters.
      final changed = [
        for (final MapEntry(key: chapter, value: before) in known.entries)
          if (_fromSource(chapter) != before) chapter,
      ];
      if (changed.isNotEmpty) await chapterRepository.putAllAsync(changed);
      if (consolidated.updates.isNotEmpty) {
        for (final update in consolidated.updates) {
          update.chapterName = update.chapter.value?.name;
        }
        await updateRepository.putAllAsync(consolidated.updates);
      }

      if (newChapters.isNotEmpty) {
        final hasExisting = existingChapters.isNotEmpty;

        final orderedNew = oldestFirst
            ? newChapters
            : newChapters.reversed.toList();

        for (final chap in orderedNew) {
          chap.manga.value = manga;
        }

        await chapterRepository.putAllAsync(orderedNew);
        for (final chap in orderedNew) {
          await chap.manga.save();
        }

        final updatesToInsert = <Update>[];
        for (final chap in orderedNew) {
          if (hasExisting && !(chap.isRead ?? false)) {
            updatesToInsert.add(
              Update(
                mangaId: savedMangaId,
                chapterName: chap.name,
                date: now.toString(),
                updatedAt: now,
              )..chapter.value = chap,
            );
          }
        }

        if (updatesToInsert.isNotEmpty) {
          await updateRepository.putAllAsync(updatesToInsert);
          for (final upd in updatesToInsert) {
            await upd.chapter.save();
          }
        }
      }

      final allChapters = newChapters.isEmpty
          ? existingChapters
          : [...existingChapters, ...newChapters];
      if (allChapters.isNotEmpty) {
        final interval = FetchInterval.calculateInterval(allChapters);
        if (manga.smartUpdateDays != interval) {
          manga
            ..id = savedMangaId
            ..smartUpdateDays = interval;
          await mangaRepository.putAsync(manga);
        }
      }
    }, afterCommit: announce);
    updateErrors.remove(mangaId);
  } catch (e, s) {
    if (showToast) {
      toastError(e, stack: s, source: 'updateMangaDetail');
    } else {
      rethrow;
    }
  }
}

String? _urlKey(String? url) {
  final trimmed = url?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed.getUrlWithoutDomain;
}

/// What the source lists, without the rows it repeats. The number alone
/// tells nothing: a novel's "Side Story 1" is not its "Chapter 1".
List<MChapter> _withoutRepeats(String title, List<MChapter> chapters) {
  final recognition = ChapterRecognition();
  final seen = <String>{};
  return chapters.where((c) {
    final url = _urlKey(c.url);
    if (url == null || !seen.add(url)) return false;
    // The source's own number is a position in its list, not an identity.
    if (c.number != null) return true;
    final same = recognition.sameChapterKey(title, c.name ?? '', c.scanlator);
    return same == null || seen.add('c:$same');
  }).toList();
}

/// Tells of a new chapter whether it has been read, as another group's copy
/// or under another address. The season counts: episode 1 of season 2 is not
/// that of season 1.
bool Function(MChapter) _readElsewhere(String title, List<Chapter> stored) {
  final recognition = ChapterRecognition();
  String? episode(String? name, double? number) =>
      number != null ? null : recognition.chapterIdentityKey(title, name ?? '');
  late final read = stored
      .where((c) => c.isRead ?? false)
      .groupListsBy((c) => episode(c.name, c.number));
  return (chapter) {
    final copies = switch (episode(chapter.name, chapter.number)) {
      null => null,
      final key => read[key],
    };
    final name = ChapterRecognition.plainName(chapter.name ?? '');
    return copies?.any(
          (c) =>
              (c.scanlator ?? '') != (chapter.scanlator ?? '') ||
              ChapterRecognition.plainName(c.name ?? '') == name,
        ) ??
        false;
  };
}

/// The stored row of each chapter in [listed], null for a new one: the row
/// with its address or, where the source moved it, the one left with its name
/// or else its number. Never a choice between two, which could hand one
/// chapter's progress to another.
List<Chapter?> _storedRows(
  String title,
  List<MChapter> listed,
  Map<String, Chapter> byUrl,
  List<Chapter> stored,
) {
  final recognition = ChapterRecognition();
  String? byName(String name, String scanlator) =>
      recognition.sameChapterKey(title, name, scanlator) ??
      '$scanlator::${ChapterRecognition.plainName(name)}';
  String? byNumber(String name, String scanlator) =>
      recognition.chapterIdentityKey(title, name, scanlator);

  final claimed = <int?>{};
  final rows = [
    for (final c in listed)
      if (byUrl[_urlKey(c.url)] case final row? when claimed.add(row.id))
        row
      else
        null,
  ];
  if (!rows.contains(null)) return rows;
  final urls = {for (final c in listed) _urlKey(c.url)};
  final gone = [
    for (final c in stored)
      if (!urls.contains(_urlKey(c.url))) c,
  ];
  for (final keyOf in [byName, byNumber]) {
    final left = gone
        .where((c) => !claimed.contains(c.id))
        .groupListsBy((c) => keyOf(c.name ?? '', c.scanlator ?? ''));
    final open =
        [
          for (final (i, row) in rows.indexed)
            if (row == null) i,
        ].groupListsBy(
          (i) => keyOf(listed[i].name ?? '', listed[i].scanlator ?? ''),
        );
    for (final MapEntry(:key, value: places) in open.entries) {
      if (key == null || places.length > 1) continue;
      if (left[key] case [final row]) {
        rows[places.single] = row;
        claimed.add(row.id);
      }
    }
  }
  return rows;
}

// What other devices see of a row. A refresh that leaves it unchanged
// keeps the row's timestamp: a newer one would carry this device's read
// marks and library state over newer ones made elsewhere.
Object _synced(Manga m) => (
  m.imageUrl,
  m.name,
  m.author,
  m.artist,
  m.status,
  m.description,
  m.link,
  m.itemType,
  m.genre?.join('\n'),
);

/// All that a refresh writes in a chapter.
Object _fromSource(Chapter c) =>
    (_syncedChapter(c), c.number, c.isExtra, c.place);

Object _syncedChapter(Chapter c) => (
  c.name,
  c.url,
  c.scanlator,
  c.isFiller,
  c.thumbnailUrl,
  c.description,
  c.downloadSize,
  c.duration,
  c.dateUpload,
);
