import 'package:mangayomi/models/manga.dart';

/// The stored row that is the same browsed title as [wanted]: the same link,
/// or the same name when [wanted] has no link. A row saved without a source
/// id belongs to whichever source opens it first.
Manga? matchBrowsedTitle(Iterable<Manga> candidates, Manga wanted) {
  for (final row in candidates) {
    if (row.sourceId != null && row.sourceId != wanted.sourceId) continue;
    if (wanted.link != null
        ? row.link == wanted.link
        : row.name == wanted.name) {
      return row;
    }
  }
  return null;
}
