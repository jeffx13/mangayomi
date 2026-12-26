import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';

/// Selects the next unread entries in reading order. Completed and already
/// queued downloads do not consume a slot in the requested batch size.
List<Chapter> selectNextDownloads(
  List<Chapter> chapters, {
  required int count,
  required Iterable<Download> downloads,
}) {
  if (count <= 0) return [];
  final unavailable = downloads
      .where(
        (download) =>
            download.isDownload == true || download.isStartDownload == true,
      )
      .map((download) => download.id)
      .toSet();
  return chapters
      .where(
        (chapter) =>
            chapter.isRead != true && !unavailable.contains(chapter.id),
      )
      .take(count)
      .toList();
}

/// Unread from [opening] on; from the start where that gives nothing. Asked
/// for by hand, so what was queued by itself and still waits counts among
/// them.
List<Chapter> selectNextDownloadsFrom(
  List<Chapter> readingOrder,
  Chapter? opening, {
  required int count,
  required Iterable<Download> downloads,
}) {
  final at = readingOrder.indexWhere((c) => c.id == opening?.id);
  final from = readingOrder.sublist(at < 0 ? 0 : at);
  return selectNextDownloads(
    from.any((c) => c.isRead != true) ? from : readingOrder,
    count: count,
    downloads: downloads.where(
      (d) => d.isDownload == true || d.byItself != true,
    ),
  );
}

/// Nothing unless [current] is downloaded: reading online asks for nothing
/// offline.
List<Chapter> selectDownloadAhead(
  List<Chapter> readingOrder,
  Chapter current, {
  required int count,
  required Iterable<Download> downloads,
}) {
  if (count <= 0) return [];
  final currentDownloaded = downloads.any(
    (download) => download.id == current.id && download.isDownload == true,
  );
  if (!currentDownloaded) return [];
  final index = readingOrder.indexWhere((c) => c.id == current.id);
  if (index < 0) return [];
  return selectNextDownloads(
    readingOrder.sublist(index + 1),
    count: count,
    downloads: downloads,
  );
}
