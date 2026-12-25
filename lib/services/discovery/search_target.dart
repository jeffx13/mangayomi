import 'package:mangayomi/models/manga.dart';

/// Seasons and episodes are opened through their parent title.
final class SearchTarget {
  const SearchTarget({required this.query, required this.itemType});

  final String query;
  final ItemType itemType;
}

/// The names a title goes by besides the one it is searched as, so that a
/// source can be searched in its own language.
final class TitleNames {
  const TitleNames({this.english, this.native, this.anilistId, this.later});

  final String? english;

  /// In the script of where it comes from: Japanese for an anime.
  final String? native;

  /// Where the names are asked of AniList when neither is known.
  final int? anilistId;

  /// The names still being asked for.
  final Future<TitleNames>? later;
}

/// A title's id in one catalog, named by the tracker that goes by it.
typedef CatalogId = (int syncId, int mediaId);
