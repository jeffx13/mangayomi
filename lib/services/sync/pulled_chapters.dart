import 'package:mangayomi/services/sync/pulled_places.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/utils/client_id.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

/// The chapters of one page of a sync response, applied inside its
/// transaction, and what that page already read of the titles' chapters.
class PulledChapters {
  PulledChapters({required this.takeIds, required this.places});

  final PulledPlaces places;

  /// Take the id the host knows a row by even where ours stays.
  final bool takeIds;

  final _listed = <int, List<LocalChapterRow>>{};

  /// The first chapter of [manga] called [name], or null when it has none.
  Chapter? named(Manga manga, String? name) {
    final id = _chaptersOf(manga).where((c) => c.name == name).firstOrNull?.id;
    return id == null ? null : chapterRepository.findByIdSync(id);
  }

  /// Read once per page: asked for every new row, a title with thousands takes
  /// seconds.
  List<LocalChapterRow> _chaptersOf(Manga manga) => _listed[manga.id!] ??= [
    for (final c in chapterRepository.getAllByMangaId(manga.id)) _row(c),
  ];

  static LocalChapterRow _row(Chapter c) => (
    id: c.id!,
    path: c.archivePath ?? '',
    url: c.url ?? '',
    name: c.name ?? '',
  );

  /// False when its manga isn't here (yet).
  bool apply(Map<String, dynamic> wire) {
    final incoming = wire['updatedAt'] as int;
    final clientId = wire['clientId'] as int;
    final mangaLocal = mangaRepository.getByClientId(
      wire['mangaClientId'] as int,
    );
    if (mangaLocal == null) return false;

    final url = wire['url'] as String? ?? '';
    final archivePath = wire['archivePath'] as String? ?? '';
    final holder = chapterRepository.getByClientId(clientId);
    // Another volume's section has the id here: see [_takeChapterId].
    final taken =
        holder != null && !mayBeOneFile(holder.archivePath ?? '', archivePath);
    var existing = taken ? null : holder;
    final name = wire['name'] as String? ?? '';
    if (existing == null) {
      final rows = _chaptersOf(mangaLocal);
      final id = mangaLocal.isLocalArchive == true
          // The volumes of one title repeat their section ids: a chapter is
          // its file's path inside the folder and its section.
          ? matchLocalChapter(rows, path: archivePath, url: url, name: name)
          : url.isNotEmpty
          ? rows.where((r) => r.url == url).firstOrNull?.id
          // Local chapters have no url, and each device that scans a folder
          // makes its own rows: adopt the one of that name.
          : matchLocalChapter(rows, path: '', url: '', name: name);
      if (id != null) existing = chapterRepository.findByIdSync(id);
    }
    // Both devices' highlights stay. A row without the field (an older host, or
    // a list too long to send) says nothing about them.
    final hasNotes = wire.containsKey('annotations');
    final remoteNotes = wire['annotations'] as String?;
    // What was done with the chapter on one device counts over a newer row
    // from one that only lists it.
    final theirsUntouched = isChapterUntouched(
      isRead: wire['isRead'] as bool?,
      isBookmarked: wire['isBookmarked'] as bool?,
      lastPageRead: wire['lastPageRead'] as String?,
      position: wire['position'] as String?,
      annotations: remoteNotes,
    );
    final oursUntouched =
        existing == null ||
        isChapterUntouched(
          isRead: existing.isRead,
          isBookmarked: existing.isBookmarked,
          lastPageRead: existing.lastPageRead,
          // Not what the row says nothing about: sent back for that, it would
          // go round between two devices for good.
          position: wire.containsKey('position') ? existing.position : null,
          annotations: hasNotes ? existing.annotations : null,
        );
    final now = DateTime.now().millisecondsSinceEpoch;
    final duration = (wire['duration'] as int?)?.toString();
    if (existing != null && (existing.updatedAt ?? 0) >= incoming) {
      final merged = mergeAnnotations(existing.annotations, remoteNotes);
      final takesMarks = oursUntouched && !theirsUntouched;
      final changed = takesMarks || !identical(merged, existing.annotations);
      final takesId = takeIds && !taken && existing.clientId != clientId;
      if (!changed && !takesId) return true;
      if (takesMarks) {
        existing
          ..isRead = wire['isRead'] as bool? ?? false
          ..isBookmarked = wire['isBookmarked'] as bool? ?? false
          ..lastPageRead = wire['lastPageRead'] as String? ?? ''
          ..position = wire['position'] as String?
          ..duration = (existing.duration ?? '').isEmpty
              ? duration
              : existing.duration;
      }
      if (takesId) existing.clientId = clientId;
      // Newer than both, so what was merged is uploaded again.
      if (changed) {
        existing
          ..annotations = merged
          ..updatedAt = now;
      }
      chapterRepository.putSync(existing);
      return true;
    }

    final keepsMarks = theirsUntouched && !oursUntouched;
    final was = existing == null ? null : _row(existing);
    final placeWas = (existing?.lastPageRead, existing?.position);
    final chapter =
        existing ??
        Chapter(mangaId: mangaLocal.id, name: wire['name'] as String?);
    // A row from an older app has neither.
    final position = wire.containsKey('position')
        ? wire['position'] as String?
        : chapter.position;
    final annotations = hasNotes
        ? mergeAnnotations(remoteNotes, chapter.annotations)
        : chapter.annotations;
    chapter
      ..clientId = taken ? chapter.clientId ?? generateClientId() : clientId
      ..mangaId = mangaLocal.id
      ..name = wire['name'] as String?
      // A book already found on this device keeps its path.
      ..archivePath = (chapter.archivePath ?? '').isEmpty
          ? archivePath
          : chapter.archivePath
      ..url = wire['url'] as String? ?? ''
      ..scanlator = wire['scanlator'] as String? ?? ''
      ..dateUpload = (wire['dateUpload'] as int?)?.toString() ?? ''
      ..isFiller = wire['isFiller'] as bool? ?? false
      ..thumbnailUrl = wire['thumbnailUrl'] as String?
      ..description = wire['description'] as String?
      ..downloadSize = (wire['downloadSize'] as int?)?.toString()
      ..duration = duration ?? (keepsMarks ? chapter.duration : null)
      ..annotations = annotations
      ..number = wire.containsKey('number')
          ? (wire['number'] as num?)?.toDouble()
          : chapter.number
      ..isExtra = wire['isExtra'] as bool? ?? chapter.isExtra ?? false
      ..manga.value = mangaLocal
      // Ours added to theirs: newer than both, so it's uploaded again.
      ..updatedAt =
          !keepsMarks && (!hasNotes || identical(annotations, remoteNotes))
          ? incoming
          : now;
    if (!keepsMarks) {
      chapter
        ..isRead = wire['isRead'] as bool? ?? false
        ..isBookmarked = wire['isBookmarked'] as bool? ?? false
        ..lastPageRead = wire['lastPageRead'] as String? ?? ''
        ..position = position;
    }
    chapterRepository.putSync(chapter);
    chapter.manga.saveSync();
    if (existing != null &&
        (chapter.lastPageRead, chapter.position) != placeWas) {
      places.moved(
        PulledPlace(
          mangaId: mangaLocal.id!,
          chapterId: chapter.id!,
          current: false,
          device: wire['readOn'] as String?,
          lastPageRead: chapter.lastPageRead,
          position: chapter.position,
          isRead: chapter.isRead ?? false,
        ),
      );
    }
    final row = _row(chapter);
    if (row != was) {
      final rows = _listed[mangaLocal.id!];
      if (was != null) rows?.remove(was);
      rows?.add(row);
    }
    return true;
  }
}
