import 'package:mangayomi/models/manga.dart';

/// The stored row that is the same browsed title as [wanted]: the same link,
/// or the same name when [wanted] has no link, and of several the one in the
/// library. A row saved without a source id belongs to whichever source opens
/// it first.
Manga? matchBrowsedTitle(Iterable<Manga> candidates, Manga wanted) {
  Manga? match;
  for (final row in candidates) {
    if (row.sourceId != null && row.sourceId != wanted.sourceId) continue;
    if (wanted.link != null
        ? row.link == wanted.link
        : row.name == wanted.name) {
      if (row.favorite ?? false) return row;
      match ??= row;
    }
  }
  return match;
}

/// Whether the library title [existing] can follow [added]'s source: [added]
/// comes from a source with a page of its own, and [existing] is not a file
/// of a local folder.
bool canMigrateToSource(Manga existing, Manga added) =>
    added.sourceId != null &&
    added.link != null &&
    !(existing.isLocalArchive ?? false);

/// What names where the library title [existing] comes from: its source, or
/// the local folder it is in.
String duplicateOrigin(Manga existing, String? sourceName) =>
    (existing.isLocalArchive ?? false)
    ? (existing.link ?? '').split('/').first
    : sourceName ?? '';
