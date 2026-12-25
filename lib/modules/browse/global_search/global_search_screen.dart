import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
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
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/modules/library/widgets/search_text_form_field.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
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
  /// below them, so that none already shown moves under a finger.
  List<Source> get _rows {
    final byId = {for (final s in sourceList) s.id: s};
    return [
      for (final id in _withResults) byId[id]!,
      for (final source in sourceList)
        if (!_withResults.contains(source.id) &&
            !_nothingToShow.containsKey(source.id))
          source,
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
        leading: Container(),
        actions: [
          SeachFormTextField(
            onChanged: (value) {},
            onPressed: () {
              Navigator.pop(context);
            },
            onFieldSubmitted: _run,
            onSuffixPressed: () {
              _textEditingController.clear();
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
          ? _noSources(context)
          // Not lazy: rows that find nothing collapse, and a lazy list's estimates then
          // fight the scroll. There is one row per source and all are asked anyway.
          : SingleChildScrollView(
              padding: pageBottomInsets(context),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: [
                  for (final source in _rows)
                    SourceSearchRow(
                      key: ValueKey('$_search#${source.id}'),
                      query: query,
                      source: source,
                      fetchGate: _fetchGate,
                      onAnswer: (nothing) => _answered(source, nothing),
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

  /// The entry and its names go with its title, not with a query typed here.
  bool get _ofEntry => _query.trim() == widget.search?.trim();

  Future<String> Function()? _ownQuery(Source source) {
    final queries = _queries;
    return queries == null
        ? null
        : () async =>
              _asked[source.id] = await queries.forLanguage(source.lang ?? '');
  }

  /// Two of the three reasons are settings, so "no sources installed" would mislead.
  Widget _noSources(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final pinnedOnly = ref.read(onlyIncludePinnedSourceStateProvider);

    final (String message, String hint) = switch (noSourcesReason(
      installed: _installedSources.length,
      pinnedOnly: pinnedOnly,
    )) {
      NoSourcesReason.noneInstalled => (
        l10n.global_search_no_sources(widget.itemType.localized(l10n)),
        l10n.global_search_no_sources_hint,
      ),
      NoSourcesReason.nonePinned => (
        l10n.global_search_only_pinned(_installedSources.length),
        l10n.global_search_only_pinned_hint,
      ),
      NoSourcesReason.allNsfw => (
        l10n.global_search_all_nsfw,
        l10n.global_search_all_nsfw_hint,
      ),
    };

    return ShioriEmptyState(
      mood: ShioriMood.worried,
      title: message,
      message: hint,
    );
  }

  /// Collapsed, with the reason on each row: the only clue to the broken extension.
  Widget _nothingToShowGroup(BuildContext context) {
    if (_nothingToShow.isEmpty) return const SizedBox.shrink();
    final byId = {for (final s in sourceList) s.id: s};
    final theme = Theme.of(context);
    return Theme(
      // Drop the divider lines ExpansionTile draws by default.
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        dense: true,
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Icon(
          Symbols.error_rounded,
          size: 18,
          color: context.shiori.color.fgMuted,
        ),
        title: Text(
          l10nLocalizations(context)!
              .sources_with_no_results(_nothingToShow.length),
          style: context.shiori.caption,
        ),
        children: [
          for (final entry in _nothingToShow.entries)
            if (byId[entry.key] != null)
              ListTile(
                dense: true,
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
                title: Text(byId[entry.key]!.name!),
                subtitle: Text(
                  entry.value,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const ShioriRowArrow(),
              ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    _field.dispose();
    super.dispose();
  }
}
