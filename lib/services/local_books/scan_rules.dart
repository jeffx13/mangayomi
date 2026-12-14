import 'package:isar_community/isar.dart' show Isar;
import 'package:mangayomi/models/manga.dart';
import 'package:path/path.dart' as p;

/// Whether [id] belongs to a saved row: a new row's id is null or
/// [Isar.autoIncrement], which is what its constructors give it.
bool isStoredId(int? id) => id != null && id != Isar.autoIncrement;

/// From 2026-12-14 01:00 UTC on, a local novel joins the library only when
/// added. One that was in it, and has not changed since, was put there by an
/// older build on its own.
const localNovelsAskedFrom = 1797210000000;

/// Whether [manga] is a local novel an older build put in the library on its
/// own.
bool leftInLibrary(Manga manga) =>
    manga.favorite == true &&
    manga.source == 'local' &&
    manga.itemType == ItemType.novel &&
    (manga.updatedAt ?? 0) < localNovelsAskedFrom;

/// Runs one scan at a time. A scan asked for while another runs waits for
/// it, and every request made in the meantime shares that one scan: files
/// added after the running scan listed its folders are read by the next.
class ScanGate<T> {
  Future<T>? _running;
  Future<T>? _next;

  Future<T> run(Future<T> Function() scan) {
    final running = _running;
    if (running == null) return _start(scan);
    return _next ??= running.then(
      (_) => _start(scan),
      onError: (_) => _start(scan),
    );
  }

  Future<T> _start(Future<T> Function() scan) {
    _next = null;
    final done = scan();
    _running = done;
    void finished(Object? _) {
      if (identical(_running, done)) _running = null;
    }

    done.then(finished, onError: finished);
    return done;
  }
}

/// The new `dateUpload` of each chapter whose file's modification time
/// ([fileDates], in ms, by virtual path) differs from the one it carries,
/// by chapter id.
Map<int, String> staleChapterDates(
  Map<String, int> fileDates,
  Iterable<({int id, String path, String? dateUpload})> chapters,
) => {
  for (final c in chapters)
    if (fileDates[c.path] case final date? when c.dateUpload != '$date')
      c.id: '$date',
};

/// Updates [notDownloaded] with a listing of [directory]: its entries are
/// replaced by [offloaded], so a file deleted or renamed in iCloud Drive
/// does not stay waiting.
void refreshNotDownloaded(
  Set<String> notDownloaded,
  String directory,
  Iterable<String> offloaded,
) {
  notDownloaded.removeWhere((path) => p.equals(p.dirname(path), directory));
  notDownloaded.addAll(offloaded);
}
