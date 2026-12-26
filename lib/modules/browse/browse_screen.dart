import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/browse/extension/extension_screen.dart';
import 'package:mangayomi/modules/browse/providers/browse_initial_tab_provider.dart';
import 'package:mangayomi/modules/browse/sources/sources_screen.dart';
import 'package:mangayomi/modules/browse/widgets/tv_browse.dart';
import 'package:mangayomi/modules/widgets/search_in_bar.dart';
import 'package:mangayomi/modules/main_view/current_kind.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_pager.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_titles.dart';
import 'package:mangayomi/modules/tracker_library/discover_view.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/modules/widgets/refresh_action.dart';
import 'package:mangayomi/providers/installed_sources_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/utils/platform_utils.dart';

enum BrowseTabKind { sources, extensions, discover }

class BrowseTab {
  final ItemType type;
  final BrowseTabKind kind;

  const BrowseTab(this.type, this.kind);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BrowseTab && type == other.type && kind == other.kind;

  @override
  int get hashCode => Object.hash(type, kind);
}

class BrowseScreen extends StatelessWidget {
  const BrowseScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      isTv ? const TvBrowse() : const _Browse();
}

/// The kinds as the title; under them the search over all sources and the
/// parts, which a finger turns through.
class _Browse extends ConsumerStatefulWidget {
  const _Browse();

  @override
  ConsumerState<_Browse> createState() => _BrowseState();
}

class _BrowseState extends ConsumerState<_Browse> {
  var _part = BrowseTabKind.sources;

  /// The extensions' own search, the one the head turns into.
  final _query = TextEditingController();
  bool _searching = false;

  final _discover = <ItemType, GlobalKey<DiscoverViewState>>{};

  /// The kind asked for on the way in, shown before the provider has it.
  ItemType? _opening;

  late final KindPagerPosition _position;

  @override
  void initState() {
    super.initState();
    final asked = ref.read(browseInitialTabProvider);
    _part = asked?.kind ?? _part;
    _opening = asked?.type;
    _position = KindPagerPosition((
      kind: _opening ?? ref.read(currentKindProvider),
      tab: _part,
    ));
    if (asked == null) return;
    // Riverpod counts initState as part of the build and refuses a write.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _open(asked);
      _done();
    });
  }

  @override
  void dispose() {
    _query.dispose();
    _position.dispose();
    super.dispose();
  }

  void _open(BrowseTab tab) {
    if (ref.read(visibleKindsProvider).contains(tab.type)) {
      ref.read(currentKindProvider.notifier).set(tab.type);
    }
    _part = tab.kind;
  }

  void _done() {
    ref.read(browseInitialTabProvider.notifier).clear();
    setState(() => _opening = null);
  }

  void _turn(ItemType kind, BrowseTabKind part) {
    setState(() {
      _part = part;
      _stopSearching();
    });
    ref.read(currentKindProvider.notifier).set(kind);
  }

  void _stopSearching() {
    _query.clear();
    _searching = false;
  }

  bool _closeSearch() {
    if (!_searching) return false;
    setState(_stopSearching);
    return true;
  }

  void _searchAll(ItemType type) =>
      context.push('/globalSearch', extra: (null, type));

  /// The Extensions part searches its own list, the others every source.
  void _find(ItemType type) {
    if (_part == BrowseTabKind.extensions) {
      setState(() => _searching = true);
    } else {
      _searchAll(type);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Browse stays mounted, so a request made while it is built is taken here.
    ref.listen<BrowseTab?>(browseInitialTabProvider, (_, tab) {
      if (tab == null) return;
      _open(tab);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _done();
      });
      setState(() {});
    });
    ref.listen(currentKindProvider, (_, _) => setState(_stopSearching));
    final kinds = ref.watch(visibleKindsProvider);
    if (kinds.isEmpty) return const SizedBox.shrink();
    final current = ref.watch(currentKindProvider);
    final opening = _opening;
    final shown = kinds.contains(opening) ? opening! : current;
    // A link can turn to a hidden library.
    final kind = kinds.contains(shown) ? shown : kinds.first;
    return PageKeys(
      find: () => _find(kind),
      close: _closeSearch,
      child: PopScope(
        canPop: !_searching,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) _closeSearch();
        },
        child: _page(kind, kinds),
      ),
    );
  }

  Widget _page(ItemType kind, List<ItemType> kinds) {
    final l10n = context.l10n;
    final words = _searching ? _query.text : '';
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        // iOS would center the titles beside a single button.
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        title: _searching
            ? null
            : KindTitles(
                kinds: kinds,
                selected: kind,
                position: _position,
                onSelected: (kind) => _turn(kind, _part),
                waiting: {
                  for (final type in kinds)
                    type: ref.watch(extensionUpdateCountProvider(type)),
                },
              ),
        actions: _searching
            ? [
                SearchInBar(
                  alone: true,
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  onBack: _closeSearch,
                  // Over the field that searches all sources.
                  hint: l10n.search_extensions,
                ),
              ]
            : _actions(kind, l10n),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The extensions' own search has taken the title's place.
          if (!_searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ShioriSpace.s16,
                ShioriSpace.s4,
                ShioriSpace.s16,
                0,
              ),
              child: ShioriSearchField.opens(
                hint: l10n.creator_search_all,
                onTap: () => _searchAll(kind),
              ),
            ),
          Expanded(
            child: KindPager(
              position: _position,
              tabs: {for (final kind in kinds) kind: BrowseTabKind.values},
              shown: (kind: kind, tab: _part),
              tabOf: (_) => _part,
              onTurned: (page) => _turn(page.kind, page.tab as BrowseTabKind),
              words: (kind) => [
                Tab(text: l10n.sources),
                Tab(child: _ExtensionsWord(kind)),
                Tab(text: l10n.discover),
              ],
              // The other parts ask the web, which waits until they are wanted.
              ahead: (page) => page.tab == BrowseTabKind.sources,
              given: (page) => page.kind == kind ? words : '',
              page: (page) => switch (page.tab as BrowseTabKind) {
                BrowseTabKind.sources => SourcesScreen(
                  itemType: page.kind,
                  onShowExtensions: () =>
                      _turn(page.kind, BrowseTabKind.extensions),
                ),
                BrowseTabKind.extensions => ExtensionScreen(
                  itemType: page.kind,
                  query: page.kind == kind ? words : '',
                ),
                BrowseTabKind.discover => DiscoverView(
                  key: _discover.putIfAbsent(page.kind, GlobalKey.new),
                  itemType: page.kind,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _actions(ItemType kind, AppLocalizations l10n) {
    final muted = context.shiori.color.fgMuted;
    return [
      if (_part == BrowseTabKind.sources)
        IconButton(
          tooltip: l10n.filter,
          onPressed: () => context.push('/sourceFilter', extra: kind),
          icon: Icon(Symbols.filter_list_rounded, color: muted),
        ),
      if (_part == BrowseTabKind.extensions) ...[
        RefreshAction(
          key: ValueKey((kind, _part)),
          onRefresh: () => ref.refresh(
            fetchItemSourcesListProvider(
              id: null,
              reFresh: true,
              itemType: kind,
            ).future,
          ),
        ),
        IconButton(
          tooltip: MaterialLocalizations.of(context).searchFieldLabel,
          onPressed: () => _find(kind),
          icon: Icon(Symbols.search_rounded, color: muted),
        ),
      ],
      if (_part == BrowseTabKind.discover && kind != ItemType.novel)
        RefreshAction(
          key: ValueKey((kind, _part)),
          onRefresh: () async => _discover[kind]?.currentState?.refresh(),
        ),
      ShioriMenuButton(
        tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
        items: [
          ShioriMenuItem(
            icon: Symbols.translate_rounded,
            label: l10n.filter_languages,
            onSelected: () => context.push('/ExtensionLang', extra: kind),
          ),
          ShioriMenuItem(
            icon: Symbols.source_rounded,
            label: l10n.manage_repositories,
            onSelected: () => context.push('/SourceRepositories'),
          ),
          ShioriMenuItem(
            icon: Symbols.health_and_safety_rounded,
            label: l10n.source_check_title,
            onSelected: () => context.push('/sourceCheck'),
          ),
          ShioriMenuItem(
            icon: Symbols.extension_off_rounded,
            label: l10n.sourceless_title,
            onSelected: () => context.push('/sourcelessTitles'),
          ),
          if (ref.watch(developerModeStateProvider))
            ShioriMenuItem(
              icon: Symbols.add_rounded,
              label: l10n.create_extension,
              onSelected: () => context.push('/createExtension'),
            ),
        ],
      ),
    ];
  }
}

/// "Extensions" with the number of updates in the gap before the next word,
/// where it takes no room: the words stay put from one kind to the next.
class _ExtensionsWord extends ConsumerWidget {
  const _ExtensionsWord(this.itemType);

  final ItemType itemType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(extensionUpdateCountProvider(itemType));
    final word = Text(context.l10n.extensions);
    if (count == 0) return word;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        word,
        PositionedDirectional(
          end: -ShioriSpace.s24,
          width: ShioriSpace.s24 - ShioriSpace.s4,
          top: 0,
          bottom: 0,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            // Not growing over the next word.
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Text(
                '$count',
                softWrap: false,
                overflow: TextOverflow.visible,
                style: context.shiori.text.meta.copyWith(
                  color: context.shiori.color.fgMuted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
