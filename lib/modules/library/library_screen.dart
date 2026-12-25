import 'package:mangayomi/modules/widgets/restore_bottom_padding.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/library_pages.dart';
import 'package:mangayomi/modules/library/providers/library_settings_provider.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/tv_home/tv_anime_home_view.dart';
import 'package:mangayomi/modules/library/utils/last_category.dart';
import 'package:mangayomi/modules/library/widgets/library_app_bar.dart';
import 'package:mangayomi/modules/library/widgets/library_body.dart';
import 'package:mangayomi/modules/library/widgets/library_selection.dart';
import 'package:mangayomi/modules/main_view/current_kind.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_pager.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/widgets/clear_of_cutout.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/category_providers.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class LibrarySearch {
  final String query;
  final bool ignoreFilters;

  const LibrarySearch(this.query, {this.ignoreFilters = false});
}

/// One page for the three library routes.
class LibraryScreen extends ConsumerStatefulWidget {
  final ItemType itemType;
  final LibrarySearch? search;
  const LibraryScreen({
    required this.itemType,
    required this.search,
    super.key,
  });

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  late ItemType _kind = widget.itemType;

  /// The tab each kind is on, at first the one it was last left on.
  late final Map<ItemType, Object> _tabs;
  late final KindPagerPosition _position;

  /// Whether the other kinds are read too, once the first one is there.
  bool _others = false;
  Timer? _othersSoon;

  bool _searchOpen = false;
  bool _ignoreFilters = false;
  final _query = TextEditingController();
  Timer? _searchDebounce;

  /// The last moment it reliably runs before the system may close the app.
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    if (widget.search != null) _openSearch(widget.search!);
    final settings = settingsRepository.currentOrNull;
    _tabs = {
      for (final kind in ItemType.values)
        kind:
            (settings == null ? null : lastLibraryCategoryId(settings, kind)) ??
            LibraryTab.uncategorized,
    };
    _position = KindPagerPosition((kind: _kind, tab: _tabs[_kind]!));
    _lifecycleListener = AppLifecycleListener(onHide: _saveTabs);
    // A notification or a link leads away past the selection bar.
    ref.listenManual(routerCurrentLocationStateProvider, (previous, next) {
      if (NavGroup.of(previous) == NavGroup.library &&
          NavGroup.of(next) != NavGroup.library &&
          ref.read(mangasListStateProvider).isNotEmpty) {
        clearLibrarySelection(ref);
      }
    });
  }

  void _openSearch(LibrarySearch search) {
    _searchOpen = true;
    _ignoreFilters = search.ignoreFilters;
    _query.text = search.query;
  }

  @override
  void didUpdateWidget(LibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.itemType != oldWidget.itemType) _kind = widget.itemType;
    // The screen stays; each request is a new one, even for the same text.
    final search = widget.search;
    if (search != null && !identical(search, oldWidget.search)) {
      _openSearch(search);
    }
  }

  /// Not on every tab change: writing a setting rebuilds the library.
  void _saveTabs() {
    final settings = settingsRepository.currentOrNull;
    if (settings == null) return;
    int? category(ItemType kind) => switch (_tabs[kind]) {
      final int id => id,
      _ => null,
    };
    final changed = [
      for (final kind in ItemType.values)
        if (lastLibraryCategoryId(settings, kind) != category(kind)) kind,
    ];
    if (changed.isEmpty) return;
    settingsRepository.update((s) {
      for (final kind in changed) {
        setLastLibraryCategoryId(s, kind, category(kind));
      }
    });
  }

  @override
  void dispose() {
    _saveTabs();
    _lifecycleListener.dispose();
    _othersSoon?.cancel();
    _searchDebounce?.cancel();
    _query.dispose();
    _position.dispose();
    super.dispose();
  }

  void _turn(KindTab page) {
    setState(() {
      _kind = page.kind;
      if (page.tab case int() || LibraryTab.uncategorized) {
        _tabs[page.kind] = page.tab;
      }
    });
    if (page.kind != widget.itemType) context.go(libraryRouteFor(page.kind));
  }

  bool _closeSearch() {
    if (!_searchOpen) return false;
    _query.clear();
    setState(() => _searchOpen = false);
    return true;
  }

  /// Esc and Android's Back end a selection, else close the search.
  bool _closeSelectionOrSearch() {
    if (!ref.read(isLongPressedStateProvider)) return _closeSearch();
    clearLibrarySelection(ref);
    return true;
  }

  /// The words follow the typing at a little distance.
  void _onQuery() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final error = ref.watch(
      getSettingsStreamProvider.select(
        (s) => s.hasError ? s.error.toString() : null,
      ),
    );
    if (error != null) {
      return ErrorState(
        detail: error,
        onRetry: () => ref.invalidate(getSettingsStreamProvider),
      );
    }
    if (isTv && _kind == ItemType.anime && ref.watch(tvHomeStyleProvider)) {
      if (ref.watch(librarySettingsProvider(_kind)) case final settings?) {
        return TvAnimeHomeView(settings: settings);
      }
    }
    final selecting = ref.watch(isLongPressedStateProvider);
    return PageKeys(
      find: () => setState(() => _searchOpen = true),
      close: _closeSelectionOrSearch,
      child: PopScope(
        canPop: !selecting && !_searchOpen,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) _closeSelectionOrSearch();
        },
        child: _page(context, selecting: selecting),
      ),
    );
  }

  Widget _page(BuildContext context, {required bool selecting}) {
    final visible = ref.watch(visibleKindsProvider);
    // A television keeps one destination a kind; a link opens a hidden one.
    final kinds = isTv
        ? [_kind]
        : [...visible, if (!visible.contains(_kind)) _kind];
    final query = _searchOpen ? _query.text : '';
    final searching = query.isNotEmpty;
    final tabs = {
      for (final kind in kinds)
        kind: searching
            // Every category is looked through, on a page of its own.
            ? const [LibraryTab.search]
            : kind == _kind || _others
            ? ref.watch(libraryTabsProvider(kind))
            : const [LibraryTab.all],
    };
    Object tabOf(ItemType kind) =>
        tabs[kind]!.contains(_tabs[kind]) ? _tabs[kind]! : tabs[kind]!.first;
    LibraryPage pageOf(KindTab page) => (
      kind: page.kind,
      tab: page.tab,
      query: page.tab == LibraryTab.search ? query : '',
      ignoreFilters: page.tab == LibraryTab.search && _ignoreFilters,
    );
    final shown = (kind: _kind, tab: tabOf(_kind));
    if (!_others && !isTv) _readOthersSoon(pageOf(shown));

    // The select bar takes the floating bar's height off the body's padding.
    final navBarInset = selecting ? 0.0 : MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      // Glass has the grid run on under it.
      extendBody: selecting && FloatingNavigationScope.enabledOf(context),
      appBar: LibraryAppBar(
        page: pageOf(shown),
        kinds: kinds,
        position: _position,
        onKind: (kind) => _turn((kind: kind, tab: tabOf(kind))),
        searchOpen: _searchOpen,
        ignoreFilters: _ignoreFilters,
        query: _query,
        onSearchOpened: () => setState(() => _searchOpen = true),
        onSearchClosed: _closeSearch,
        onQuery: _onQuery,
        onIgnoreFilters: (value) => setState(() => _ignoreFilters = value),
      ),
      body: RestoreBottomPadding(
        bottom: navBarInset,
        child: ClearOfCutout(
          child: KindPager(
            position: _position,
            tabs: tabs,
            shown: shown,
            tabOf: tabOf,
            onTurned: _turn,
            // Marking titles is for one kind at a time.
            turning: selecting ? KindTurning.withinKind : KindTurning.round,
            words: (kind) => _words(kind, tabs[kind]!),
            given: (page) => (pageOf(page), _searchOpen),
            page: (page) => LibraryBody(
              page: pageOf(page),
              searchOpen: _searchOpen,
              onKind: (kind) => _turn((kind: kind, tab: LibraryTab.search)),
            ),
            ahead: isTv ? null : (_) => true,
            // A page of covers is some 20 MB.
            keep: isTv ? 1 : 6,
          ),
        ),
      ),
      bottomNavigationBar: LibrarySelectBar(itemType: _kind),
    );
  }

  void _readOthersSoon(LibraryPage shown) {
    if (_othersSoon != null ||
        !ref.watch(libraryPageProvider(shown)).hasValue) {
      return;
    }
    _othersSoon = Timer(ShioriMotion.enter, () {
      setState(() => _others = true);
    });
  }

  /// None for a single tab, which would be no choice.
  List<Widget>? _words(ItemType kind, List<Object> tabs) {
    if (tabs.length < 2) return null;
    final categories = {
      for (final category
          in ref.watch(getMangaCategorieStreamProvider(itemType: kind)).value ??
              const [])
        category.id: category.name!,
    };
    final settings = ref.watch(librarySettingsProvider(kind));
    final counted =
        settings != null &&
        ref.watch(
          librarySwitchStateProvider(
            itemType: kind,
            settings: settings,
            which: LibrarySwitch.numbersOfItems,
          ),
        );
    return [
      for (final tab in tabs)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tab(text: categories[tab] ?? context.l10n.default0),
            if (counted) CategoryBadge(kind: kind, tab: tab),
          ],
        ),
    ];
  }
}
