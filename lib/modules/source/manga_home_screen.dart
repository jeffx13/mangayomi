import 'package:mangayomi/modules/widgets/desktop_keys.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/modules/browse/widgets/source_code_error_banner.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/source/providers/state_provider.dart';
import 'package:mangayomi/modules/source/source_pages.dart';
import 'package:mangayomi/modules/source/widget/filter_widget.dart';
import 'package:mangayomi/modules/source/widget/source_home_actions.dart';
import 'package:mangayomi/modules/source/widget/source_list_error.dart';
import 'package:mangayomi/modules/source/widget/source_list_tabs.dart';
import 'package:mangayomi/modules/source/widget/source_titles.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/get_filter_list.dart';
import 'package:mangayomi/services/get_latest_updates.dart';
import 'package:mangayomi/services/get_popular.dart';
import 'package:mangayomi/services/get_source_baseurl.dart';
import 'package:mangayomi/services/search.dart';
import 'package:mangayomi/services/supports_latest.dart';
import 'package:mangayomi/modules/source/widget/mangas_card_selector.dart';
import 'package:mangayomi/modules/widgets/search_in_bar.dart';
import 'package:mangayomi/modules/source/widget/saved_searches_sheet.dart';
import 'package:mangayomi/modules/widgets/cover_grid_skeleton.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/models/track_search.dart';

class MangaHomeScreen extends ConsumerStatefulWidget {
  final Source source;
  final bool isSearch;
  final bool isLatest;
  final String query;

  /// A genre to browse: picked in the source's filters when it has that one,
  /// searched for as text otherwise.
  final String? genre;

  /// An author or artist to list the works of: written into the source's
  /// filter for them when it has one, searched for by name otherwise.
  final ({String name, bool artist})? creator;

  /// The tracker's entry [query] looks for: what is opened or added from that
  /// search is linked to it.
  final TrackSearch? found;
  const MangaHomeScreen({
    required this.source,
    this.query = "",
    this.isSearch = false,
    this.isLatest = false,
    this.genre,
    this.creator,
    this.found,
    super.key,
  });

  @override
  ConsumerState<MangaHomeScreen> createState() => _MangaHomeScreenState();
}

class _MangaHomeScreenState extends ConsumerState<MangaHomeScreen> {
  final ScrollController _scrollController = ScrollController();
  late int _selectedIndex = widget.isLatest
      ? 1
      : widget.isSearch
      ? 2
      : 0;
  late Source source = widget.source;
  late List<dynamic> filters = getFilterList(source: source);
  bool _askedFilters = false;
  final _pages = SourcePages();
  late StreamSubscription<List<Manga>> _mangaStreamSub;

  /// The titles of this source the app has, by [_titleKey].
  Map<String?, Manga> _known = {};
  Manga? _knownTitle(int index) {
    final title = _pages.titles[index];
    return _known[sourceTitleKey(title.link, title.name)];
  }

  /// Once, after the source has answered with a page.
  Future<void> _askFiltersAgain() async {
    if (_askedFilters) return;
    _askedFilters = true;
    final server = ref.read(androidProxyServerStateProvider);
    if (!await refreshFilterList(source, server) || !mounted) return;
    // Filters already set stay as they are.
    if (!_isFiltering) {
      // In the same list: it keys the search, and another one searches again.
      setState(() {
        filters
          ..clear()
          ..addAll(getFilterList(source: source));
      });
    }
  }

  Future<void> _loadNextPage() => _pages.loadNext(
    fullData: source.isFullData!,
    load: (page) => switch (_shown) {
      1 => ref.read(
        getLatestUpdatesProvider(source: source, page: page).future,
      ),
      2 => ref.read(
        searchProvider(
          source: source,
          query: _query,
          page: page,
          filterList: filters,
        ).future,
      ),
      _ => ref.read(getPopularProvider(source: source, page: page).future),
    },
  );

  @override
  void initState() {
    super.initState();
    _openOnTarget();
    _openedOnSearch = _query.isNotEmpty;
    if (_selectedIndex == 1 &&
        !ref.read(supportsLatestProvider(source: source))) {
      _selectedIndex = 0;
    }
    _scrollController.addListener(_onScroll);
    _pages.addListener(() {
      if (mounted) setState(() {});
    });
    _mangaStreamSub = mangaRepository
        .watchBySourceAndLang(source.name, source.lang)
        .listen((mangas) {
          if (mounted) {
            setState(() {
              _known = {};
              // In id order: of two rows for one title, the first is the one
              // that opens.
              for (final m in mangas) {
                if (m.sourceId != null && m.sourceId != source.id) continue;
                _known.putIfAbsent(sourceTitleKey(m.link, m.name), () => m);
              }
            });
          }
        });
  }

  @override
  void dispose() {
    _mangaStreamSub.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _pages.dispose();
    _textEditingController.dispose();
    _searchFieldFocus.dispose();
    _postSearchFocus.dispose();
    super.dispose();
  }

  /// The next page loads this far from the end: waiting for it stopped a fling short.
  static const _prefetchDistance = 600.0;

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _prefetchDistance) {
      if (_pages.titles.isNotEmpty &&
          _pages.hasMore(fullData: source.isFullData!) &&
          _pages.error == null &&
          !_pages.isLoading &&
          !(_getManga?.isLoading ?? false)) {
        unawaited(_loadNextPage());
      }
    }
  }

  Future<void> _promptSaveSearch() async {
    await showSaveSearchPrompt(
      context: context,
      ref: ref,
      source: source,
      query: _query,
    );
  }

  void _showSavedSearches() {
    showSavedSearchesSheet(
      context: context,
      source: source,
      onSelect: _runSavedSearch,
    );
  }

  /// What the page lists: the popular titles (0), the latest (1), or what a
  /// search or the filters find (2).
  int get _shown => _isFiltering || (_selectedIndex == 2 && _query.isNotEmpty)
      ? 2
      : _selectedIndex == 1
      ? 1
      : 0;

  void _resetFilters() => setState(() {
    _pages.restart();
    filters = getFilterList(source: source);
    _isFiltering = false;
    if (_query.isEmpty) {
      _selectedIndex = 0;
      _isSearch = false;
    }
  });

  /// Fetches again whatever the screen shows.
  void _retry() => ref.invalidate(switch (_shown) {
    1 => getLatestUpdatesProvider(source: source, page: 1),
    2 => searchProvider(
      source: source,
      query: _query,
      page: 1,
      filterList: filters,
    ),
    _ => getPopularProvider(source: source, page: 1),
  });

  /// Empties the search field, and goes back from a search's results to
  /// Popular, or to the filters set.
  void _clearSearch() {
    _textEditingController.clear();
    if (_query.isEmpty) return;
    _pages.restart();
    _query = "";
    _selectedIndex = _isFiltering ? 2 : 0;
  }

  void _openOnTarget() {
    final creator = widget.creator;
    final target = widget.genre ?? creator?.name;
    if (target == null) return;
    _selectedIndex = 2;
    final filtered = creator == null
        ? selectGenreFilter(filters, target)
        : setCreatorFilter(filters, target, artist: creator.artist);
    if (filtered) {
      _isFiltering = true;
    } else {
      _isSearch = true;
      _query = target;
      _textEditingController.text = target;
    }
  }

  /// The way to look for [name] everywhere, with who is listed where the
  /// search field does not already say.
  Widget _creatorBar(String name) {
    void searchAll() =>
        context.push('/globalSearch', extra: (name, source.itemType));
    // The name is in the field while it is searched: a whole row then, not a
    // button alone at one end.
    if (_isSearch) {
      return ShioriListRow(
        leading: const Icon(Symbols.travel_explore_rounded),
        title: context.l10n.creator_search_all,
        trailing: const ShioriRowArrow(),
        onTap: searchAll,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: ShioriSpace.s8,
          children: [
            Text(name, style: context.shiori.text.row),
            ShioriButton.quiet(
              label: context.l10n.creator_search_all,
              icon: Symbols.travel_explore_rounded,
              onPressed: searchAll,
            ),
          ],
        ),
      ),
    );
  }

  void _runSavedSearch(String query) {
    _textEditingController.text = query;
    setState(() {
      _pages.restart();
      // Apply the saved search alone, without the filters set before it.
      filters = getFilterList(source: source);
      _isFiltering = false;
      _isSearch = true;
      _selectedIndex = 2;
      _query = query;
    });
  }

  late final _textEditingController = TextEditingController(text: widget.query);
  // TV: submitting a search hands focus on, as focus back on Popular or Latest
  // would select it and close the field.
  final _searchFieldFocus = FocusNode();
  final _postSearchFocus = FocusNode();
  late String _query = widget.query;

  /// Whether the page opened on a search, from the global one or a genre.
  late final bool _openedOnSearch;
  late bool _isSearch = widget.isSearch;
  AsyncValue<MPages?>? _getManga;
  bool _isFiltering = false;
  Future<void> _onSourceOverflow(int value) async {
    if (value == 0) {
      final baseUrl = ref.read(sourceBaseUrlProvider(source: source));
      if (mounted) {
        context.push("/mangawebview", extra: {'url': baseUrl, 'title': ''});
      }
    } else {
      final res = await context.push('/extension_detail', extra: source);
      if (!mounted) return;
      setState(() {
        if (res != null) {
          source = res as Source;
          filters = getFilterList(source: source);
        }
        _pages.restart();
      });
      // A swipe back returns nothing, and the settings may have changed all
      // the same.
      _retry();
    }
  }

  Future<void> _onTab(int index) async {
    if (index == 2) {
      final edited = await showSourceFilters(context, source, filters);
      if (edited == null) return;
      filters = edited;
      if (mounted) {
        setState(() {
          _pages.restart();
          _selectedIndex = 2;
          _isFiltering = true;
        });
      }
      _getManga = ref.refresh(
        searchProvider(
          source: source,
          query: _query,
          page: 1,
          filterList: filters,
        ),
      );
    } else {
      setState(() {
        _pages.restart();
        _selectedIndex = index;
        _isFiltering = false;
        _isSearch = false;
        _query = "";
        _textEditingController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final supportsLatest = ref.watch(supportsLatestProvider(source: source));
    _getManga = switch (_shown) {
      1 => ref.watch(getLatestUpdatesProvider(source: source, page: 1)),
      2 => ref.watch(
        searchProvider(
          source: source,
          query: _query,
          page: 1,
          filterList: filters,
        ),
      ),
      _ => ref.watch(getPopularProvider(source: source, page: 1)),
    };
    final l10n = context.l10n;
    final displayType = ref.watch(mangaHomeDisplayTypeStateProvider);
    final page = Scaffold(
      appBar: AppBar(
        title: _isSearch
            ? null
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${source.name}'),
                  if ((source.notes ?? '').isNotEmpty)
                    Text(
                      l10n.extension_notes(source.notes!),
                      style: context.shiori.text.meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
        leading: !_isSearch ? null : Container(),
        actions: [
          _isSearch
              ? SearchInBar(
                  onSubmitted: (submit) {
                    setState(() {
                      final query = submit.trim();
                      if (query.isEmpty) return _clearSearch();
                      _pages.restart();
                      _query = query;
                      _selectedIndex = 2;
                    });
                    // Hand focus to the next button in the row so it never
                    // reverts to Popular / Latest.
                    if (isTv) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _postSearchFocus.requestFocus();
                      });
                    }
                  },
                  onCleared: () => setState(_clearSearch),
                  // Back to where the search was asked for: this source's
                  // list, or the page it was opened from.
                  onBack: () {
                    if (_openedOnSearch && _query.isNotEmpty) {
                      Navigator.pop(context);
                      return;
                    }
                    setState(() {
                      _clearSearch();
                      _isSearch = false;
                    });
                  },
                  controller: _textEditingController,
                  focusNode: _searchFieldFocus,
                  autofocus: _textEditingController.text.isEmpty,
                )
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).searchFieldLabel,
                  splashRadius: 20,
                  onPressed: _openSearch,
                  icon: Icon(
                    Symbols.search_rounded,
                    fill: 1,
                    color: context.shiori.color.fgMuted,
                  ),
                ),
          SourceDisplayButton(
            focusNode: _postSearchFocus,
            onSaveSearch: _promptSaveSearch,
            onSavedSearches: _showSavedSearches,
          ),
          SourceMoreButton(
            title: source.name ?? '',
            onSelected: _onSourceOverflow,
          ),
        ],
        bottom: PreferredSize(
          // The row and the divider under it.
          preferredSize: Size.fromHeight(selectorRowHeight(context) + 1),
          child: SourceListTabs(
            selected: _selectedIndex,
            hasLatest: supportsLatest,
            hasFilters: filters.isNotEmpty,
            onSelected: _onTab,
          ),
        ),
      ),
      // In developer mode, what failed in the source's code, on the page.
      body: Column(
        children: [
          SourceCodeErrorBanner(source: source),
          if (widget.creator case final creator? when _shown == 2)
            _creatorBar(creator.name),
          Expanded(
            child: _getManga!.isLoading
                // A skeleton of the grid; a list has no fixed cell shape, so it keeps the spinner.
                ? (displayType == DisplayType.list
                      ? const ShioriLoading()
                      : Consumer(
                          builder: (context, ref, child) => CoverGridSkeleton(
                            gridSize: ref.watch(
                              libraryGridSizeStateProvider(
                                itemType: source.itemType,
                              ),
                            ),
                            childAspectRatio:
                                displayType == DisplayType.comfortableGrid
                                ? 0.642
                                : 0.69,
                          ),
                        ))
                : _getManga!.when(
                    data: (data) {
                      _pages.seed(data!);
                      unawaited(_askFiltersAgain());
                      if (data.list.isEmpty) {
                        // For words typed, not filters; an author's bar above
                        // already has the button.
                        final elsewhere =
                            _shown == 2 &&
                            !_isFiltering &&
                            widget.creator == null;
                        return ShioriEmptyState(
                          mood: ShioriMood.searching,
                          title: l10n.no_result,
                          actionLabel: elsewhere
                              ? l10n.creator_search_all
                              : _isFiltering
                              ? l10n.reset_filters
                              : _shown == 2
                              ? null
                              : l10n.retry,
                          onAction: elsewhere
                              ? () => context.push(
                                  '/globalSearch',
                                  extra: (_query, source.itemType),
                                )
                              : _isFiltering
                              ? _resetFilters
                              : _retry,
                        );
                      }
                      return SourceTitles(
                        source: source,
                        titles: _pages.titles,
                        count: _pages.count(fullData: source.isFullData!),
                        known: _knownTitle,
                        displayType: displayType,
                        controller: _scrollController,
                        autofocusFirst: !_isSearch,
                        found:
                            _shown == 2 &&
                                !_isFiltering &&
                                _query == widget.query
                            ? widget.found
                            : null,
                        footer: SourceListFooter(
                          error: _pages.error,
                          hasMore:
                              data.list.isNotEmpty &&
                              _pages.hasMore(fullData: source.isFullData!),
                          loading: _pages.isLoading,
                          onLoadMore: _loadNextPage,
                        ),
                      );
                    },
                    // Retry with the provider this view reads, or open the
                    // source in the browser, the way past a Cloudflare check.
                    error: (error, stackTrace) => SourceListError(
                      source: source,
                      error: error,
                      stackTrace: stackTrace,
                      onUpdated: () {
                        if (!mounted) return;
                        setState(
                          () => source = sourceRepository.getById(source.id!)!,
                        );
                        _retry();
                      },
                      onRetry: _retry,
                      // Once past the check in the browser, reload the page.
                      onWebView: () async {
                        final baseUrl = ref.read(
                          sourceBaseUrlProvider(source: source),
                        );
                        await context.push(
                          "/mangawebview",
                          extra: {'url': baseUrl, 'title': ''},
                        );
                        if (mounted) _retry();
                      },
                    ),
                    loading: () => const ShioriLoading(),
                  ),
          ),
        ],
      ),
    );
    return PageKeys(
      find: _openSearch,
      close: () {
        // Opened on a search, the search is the page: back leaves it.
        if (!_isSearch || (_openedOnSearch && _query.isNotEmpty)) return false;
        setState(() {
          _clearSearch();
          _isSearch = false;
        });
        return true;
      },
      child: scrollsByClock(_scrollController, page: page),
    );
  }

  void _openSearch() {
    setState(() => _isSearch = true);
    // TV: or the focus goes back to what had it, which closes the field.
    if (isTv) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFieldFocus.requestFocus();
      });
    }
  }
}
