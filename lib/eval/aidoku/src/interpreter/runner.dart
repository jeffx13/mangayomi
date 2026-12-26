import '../models/chapter.dart';
import '../models/filter.dart';
import '../models/filter_value.dart';
import '../models/listing.dart';
import '../models/manga.dart';
import '../models/page.dart';
import '../models/response.dart';
import '../models/source_features.dart';

/// Public interface for running Aidoku source modules.
abstract interface class AidokuRunner {
  SourceFeatures get features;

  Future<MangaPageResult> getSearchMangaList(
    String? query,
    int page,
    List<FilterValue> filters,
  );
  Future<Manga> getMangaUpdate(
    Manga manga, {
    bool needsDetails = false,
    bool needsChapters = false,
  });
  Future<List<Page>> getPageList(Manga manga, Chapter chapter);
  Future<MangaPageResult> getMangaList(Listing listing, int page);
  Future<ImageRequestResult?> getImageRequest(
    String url, {
    PageContext? context,
  });
  Future<List<Filter>> getSearchFilters();
  Future<List<Listing>> getListings();
  void dispose();
}
