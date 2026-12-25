import 'package:mangayomi/models/manga.dart';

/// A row saved without a source id belongs to whichever source opens it first.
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

/// Not for a file of a local folder, nor a source without a page of its own.
bool canMigrateToSource(Manga existing, Manga added) =>
    added.sourceId != null &&
    added.link != null &&
    !(existing.isLocalArchive ?? false);

String duplicateOrigin(Manga existing, String? sourceName) =>
    (existing.isLocalArchive ?? false)
    ? (existing.link ?? '').split('/').first
    : sourceName ?? '';
