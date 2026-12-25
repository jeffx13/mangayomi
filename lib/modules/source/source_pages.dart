import 'package:flutter/foundation.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';

/// What tells a title of a source from the others: its link, or its name where
/// the source gives none.
String? sourceTitleKey(String? link, String? name) =>
    (link ?? '').isNotEmpty ? link : name?.trim();

/// One list of a source's titles, gathered page by page.
class SourcePages extends ChangeNotifier {
  final List<MManga> titles = [];
  final _listed = <String?>{};
  int _page = 1;

  /// How much is shown of what a source returns at once.
  int _shownOfAll = 50;
  bool _hasNextPage = true;
  bool _isLoading = false;
  bool _disposed = false;

  /// Why loading the last next page failed, shown with Retry at the list's
  /// end.
  Object? _error;

  /// Counts the lists shown, so a page arriving for an earlier one is dropped.
  int _generation = 0;

  bool get isLoading => _isLoading;
  Object? get error => _error;

  /// Whether the list goes on: with a next page, or with more of what a source
  /// returned at once.
  bool hasMore({required bool fullData}) =>
      fullData ? titles.length > _shownOfAll : _hasNextPage;

  /// How many of [titles] are on the page.
  int count({required bool fullData}) =>
      fullData && titles.length > _shownOfAll ? _shownOfAll : titles.length;

  /// Takes in the [first] page.
  void seed(MPages first) {
    // The first page says whether a second one follows.
    if (_page == 1 && !first.hasNextPage) _hasNextPage = false;
    if (titles.isEmpty) _addNew(first.list);
  }

  /// Adds the titles of [page] not listed yet, and returns whether there was
  /// one: a title published since the last page pushes some of it onto this.
  bool _addNew(List<MManga> page) {
    final before = titles.length;
    titles.addAll(
      page.where((m) => _listed.add(sourceTitleKey(m.link, m.name))),
    );
    return titles.length > before;
  }

  /// Adds the page [load] fetches, or 50 more of a list returned whole. Nothing new
  /// ends the list; a failure shows Retry.
  Future<void> loadNext({
    required bool fullData,
    required Future<MPages?> Function(int page) load,
  }) async {
    if (_isLoading) return;
    final generation = _generation;
    bool stale() => _disposed || generation != _generation;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      MPages? page;
      if (fullData) {
        _shownOfAll += 50;
      } else {
        page = await load(_page + 1);
      }
      if (stale()) return;
      if (page != null && _addNew(page.list)) {
        _page++;
        _hasNextPage = page.hasNextPage;
      } else {
        _hasNextPage = false;
      }
      notifyListeners();
    } catch (error) {
      if (stale()) return;
      _error = error;
      notifyListeners();
    } finally {
      if (!stale()) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  /// Goes back to the first page, for whatever is shown next.
  void restart() {
    _generation++;
    titles.clear();
    _listed.clear();
    _page = 1;
    _shownOfAll = 50;
    _hasNextPage = true;
    _isLoading = false;
    _error = null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
