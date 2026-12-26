import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/modules/widgets/fold_row.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/source_queries.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/modules/source/manga_home_screen.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/fetch_gate.dart';
import 'package:mangayomi/modules/widgets/search_in_bar.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/browse/global_search/no_sources_reason.dart';
import 'package:mangayomi/modules/browse/global_search/source_search_row.dart';

class GlobalSearchScreen extends ConsumerStatefulWidget {
  final String? search;
  final ItemType itemType;

  /// The tracker entry [search] is the title of: what is added from here is
  /// linked to it.
  final TrackSearch? found;

  /// The other names of [search], for sources in their languages.
  final TitleNames? names;
  const GlobalSearchScreen({
    this.search,
    required this.itemType,
    this.found,
    this.names,
    super.key,
  });

  @override
  ConsumerState<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends ConsumerState<GlobalSearchScreen> {
  String _query = "";
  final _textEditingController = TextEditingController();
  final _field = FocusNode();
  late final bool _showNSFW = ref.read(showNSFWStateProvider);

  /// Counts the searches: each builds its rows anew, the same query's too, and
  /// waits behind none of the last one's sources.
  var _search = 0;
  var _fetchGate = FetchGate(3);

  /// What [widget.search] is searched as by language, where it is a catalog's
  /// title; a query typed here is searched as typed.
  late final SourceQueries? _queries = () {
    final found = widget.found;
    final names =
        widget.names ??
        (found?.syncId == TrackerProviders.anilist.syncId
            ? TitleNames(anilistId: found?.mediaId)
            : null);
    final search = widget.search;
    return names == null || search == null
        ? null
        : SourceQueries(search, names, itemType: widget.itemType);
  }();

  /// What each source was searched for, by its id.
  final _asked = <int?, String>{};

  /// Kept to say why a search has no source: none installed, pinned or not NSFW.
  late final List<Source> _installedSources = sourceRepository
      .getUsableByItemType(widget.itemType);

  late final List<Source> sourceList = () {
    final sources = ref.read(onlyIncludePinnedSourceStateProvider)
        ? _installedSources.where((e) => e.isPinned ?? false)
        : _installedSources;
    if (_showNSFW) return sources.toList();
    return sources.where((e) => !(e.isNsfw ?? false)).toList();
  }();

  /// Sources with nothing to show, id to reason, gathered at the bottom.
  final Map<int, String> _nothingToShow = {};

  /// Sources that answered with results, in the order they did.
  final Set<int> _withResults = {};

  /// The rows: those with results, then those still asked. A new one goes
  /// below them, so that none already shown moves under a finger. Those with
  /// nothing take no room, and wait there for the check of their site.
  List<Source> get _rows {
    final byId = {for (final s in sourceList) s.id: s};
    return [
      for (final id in _withResults) byId[id]!,
      for (final source in sourceList)
        if (!_withResults.contains(source.id)) source,
    ];
  }

  @override
  void initState() {
    super.initState();
    _textEditingController.text = widget.search ?? "";
    // Once cleared, the field searches nothing, not the term it opened with.
    _query = widget.search ?? "";
  }

  /// Searches for [query], again if it is the same: that is how a source that
  /// timed out or went offline is tried again.
  void _run(String query) => setState(() {
    _query = query.trim();
    _search++;
    _fetchGate = FetchGate(3);
    _nothingToShow.clear();
    _withResults.clear();
  });

  /// [source] has answered: with results, or with [nothing], the reason it has
  /// none.
  void _answered(Source source, String? nothing) {
    final id = source.id;
    if (id == null) return;
    if (nothing == null
        ? _withResults.contains(id)
        : _nothingToShow[id] == nothing) {
      return;
    }
    final search = _search;
    // Reported from the child's build, so defer the parent rebuild a frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || search != _search) return;
      setState(() {
        if (nothing == null) {
          _withResults.add(id);
        } else {
          _nothingToShow[id] = nothing;
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = _query;
    final ofEntry = _ofEntry;

    final page = Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [
          SearchInBar(
            alone: true,
            hint: context.l10n.search_all_kind_sources(
              widget.itemType.localized(context.l10n),
            ),
            onBack: () => Navigator.pop(context),
            onSubmitted: _run,
            onCleared: () {
              if (_query.isNotEmpty) _run('');
            },
            controller: _textEditingController,
            focusNode: _field,
            // Opened on a search, what it finds comes first.
            autofocus: _textEditingController.text.isEmpty,
          ),
        ],
      ),
      body: sourceList.isEmpty
          // Without this a blank page under the field reads as "nothing matched".
          ? NoSourcesState(
              itemType: widget.itemType,
              installed: _installedSources.length,
              pinnedOnly: ref.read(onlyIncludePinnedSourceStateProvider),
            )
          // Not lazy: rows that find nothing collapse, and a lazy list's estimates then
          // fight the scroll. There is one row per source and all are asked anyway.
          : SingleChildScrollView(
              padding: pageBottomInsets(context),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  _progress(context),
                  for (final source in _rows)
                    SourceSearchRow(
                      key: ValueKey('$_search#${source.id}'),
                      query: query,
                      source: source,
                      fetchGate: _fetchGate,
                      onAnswer: (nothing) => _answered(source, nothing),
                      onAskedAgain: () =>
                          setState(() => _nothingToShow.remove(source.id)),
                      found: ofEntry ? widget.found : null,
                      ownQuery: ofEntry ? _ownQuery(source) : null,
                    ),
                  _nothingToShowGroup(context),
                ],
              ),
            ),
    );
    return PageKeys(find: _field.requestFocus, child: page);
  }

  /// How many sources have answered, gone once all have. Its room stays, so
  /// that no result moves up under a finger.
  Widget _progress(BuildContext context) {
    final answered = _withResults.length + _nothingToShow.length;
    final all = sourceList.length;
    final tokens = context.shiori;
    return Visibility(
      visible: answered < all,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ShioriSpace.s16,
          ShioriSpace.s4,
          ShioriSpace.s16,
          0,
        ),
        child: Row(
          spacing: ShioriSpace.s12,
          children: [
            Expanded(
              child: ShioriProgressBar(value: answered / all, height: 2),
            ),
            Text(
              context.l10n.sources_answered(answered, all),
              style: tokens.caption,
            ),
          ],
        ),
      ),
    );
  }

  /// The entry and its names go with its title, not with a query typed here.
  bool get _ofEntry => _query.trim() == widget.search?.trim();

  Future<String> Function()? _ownQuery(Source source) {
    final queries = _queries;
    return queries == null
        ? null
        : () async =>
              _asked[source.id] = await queries.forLanguage(source.lang ?? '');
  }

  bool _nothingOpen = false;

  /// Collapsed, with the reason on each row: the only clue to the broken extension.
  Widget _nothingToShowGroup(BuildContext context) {
    if (_nothingToShow.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final byId = {for (final s in sourceList) s.id: s};
    final count = _nothingToShow.length;
    return Column(
      children: [
        FoldRow(
          // Nothing was looked for yet: each was asked for what it has.
          title: _query.trim().isEmpty
              ? l10n.sources_not_loaded(count)
              : l10n.sources_with_no_results(count),
          open: _nothingOpen,
          onTap: () => setState(() => _nothingOpen = !_nothingOpen),
        ),
        if (_nothingOpen)
          for (final entry in _nothingToShow.entries)
            if (byId[entry.key] != null)
              ShioriListRow(
                onTap: () {
                  final q = _asked[entry.key] ?? _query;
                  Navigator.push(
                    context,
                    createRoute(
                      page: MangaHomeScreen(
                        query: q,
                        source: byId[entry.key]!,
                        isSearch: q.trim().isNotEmpty,
                        found: _ofEntry ? widget.found : null,
                      ),
                    ),
                  );
                },
                title: byId[entry.key]!.name!,
                subtitle: entry.value,
                trailing: const ShioriRowArrow(),
              ),
      ],
    );
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    _field.dispose();
    super.dispose();
  }
}
