import 'package:isar_community/isar.dart' show Isar;
import 'package:path/path.dart' as p;

/// Whether [id] belongs to a saved row: a new row's id is null or
/// [Isar.autoIncrement], which is what its constructors give it.
bool isStoredId(int? id) => id != null && id != Isar.autoIncrement;

/// A saved local title, for [oneRowPerTitle]: [used] when it was opened,
/// read, marked or annotated.
typedef TitleRow = ({int id, String link, bool favorite, bool used});

/// The library's row, else the one read, else the oldest. Others are dropped,
/// or kept off the Local page ([shadowed]) when in the library or read.
({Map<String, int> keep, List<int> drop, Set<int> shadowed}) oneRowPerTitle(
  Iterable<TitleRow> rows,
) {
  final byLink = <String, List<TitleRow>>{};
  for (final r in rows) {
    if (r.link.isNotEmpty) byLink.putIfAbsent(r.link, () => []).add(r);
  }
  int rank(TitleRow r) => (r.favorite ? 2 : 0) + (r.used ? 1 : 0);
  final keep = <String, int>{};
  final drop = <int>[];
  final shadowed = <int>{};
  for (final MapEntry(key: link, value: group) in byLink.entries) {
    group.sort(
      (a, b) => rank(a) != rank(b)
          ? rank(b).compareTo(rank(a))
          : a.id.compareTo(b.id),
    );
    keep[link] = group.first.id;
    for (final r in group.skip(1)) {
      (rank(r) > 0 ? shadowed.add : drop.add)(r.id);
    }
  }
  return (keep: keep, drop: drop, shadowed: shadowed);
}

/// One scan at a time: requests made during one share the next, which reads
/// files added after the folders were listed.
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

/// The new `dateUpload`, by chapter id, where [fileDates] (ms, by virtual path)
/// differ.
Map<int, String> staleChapterDates(
  Map<String, int> fileDates,
  Iterable<({int id, String path, String? dateUpload})> chapters,
) => {
  for (final c in chapters)
    if (fileDates[c.path] case final date? when c.dateUpload != '$date')
      c.id: '$date',
};

/// [offloaded] replaces [directory]'s entries, so a deleted or renamed file
/// does not stay waiting.
void refreshNotDownloaded(
  Set<String> notDownloaded,
  String directory,
  Iterable<String> offloaded,
) {
  notDownloaded.removeWhere((path) => p.equals(p.dirname(path), directory));
  notDownloaded.addAll(offloaded);
}
