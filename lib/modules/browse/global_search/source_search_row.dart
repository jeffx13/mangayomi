import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/browse/sources/widgets/source_list_tile.dart';
import 'package:mangayomi/modules/source/manga_home_screen.dart';
import 'package:mangayomi/modules/title/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/modules/widgets/cover_grid_skeleton.dart';
import 'package:mangayomi/modules/widgets/global_search_result_card.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/fetch_gate.dart';
import 'package:mangayomi/services/get_popular.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/search.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// One source's row of results in a global search.
class SourceSearchRow extends ConsumerStatefulWidget {
  final String query;

  final Source source;

  final FetchGate fetchGate;

  /// Called once this source has answered: null with results, else why it has none.
  final void Function(String? nothing)? onAnswer;

  final TrackSearch? found;

  /// What to search this source for in place of [query].
  final Future<String> Function()? ownQuery;

  const SourceSearchRow({
    super.key,
    required this.query,
    required this.source,
    required this.fetchGate,
    this.onAnswer,
    this.found,
    this.ownQuery,
  });

  @override
  ConsumerState<SourceSearchRow> createState() => _SourceSearchRowState();
}

class _SourceSearchRowState extends ConsumerState<SourceSearchRow> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Object? _error;
  bool _isLoading = true;
  MPages? pages;
  late String _query = widget.query;
  Future<void> _init() async {
    // Asked before a slot is taken: other sources don't wait for a name.
    if (widget.ownQuery case final ask?) {
      _query = await ask();
      if (!mounted) return;
    }
    // Throttled: with many sources installed, letting every row fire its
    // isolate call the moment it's built is what made this screen laggy.
    final release = await widget.fetchGate.acquire();
    // A new query replaces every row, and the ones still queued for the old
    // one have nothing left to show.
    if (!mounted) {
      release();
      return;
    }
    try {
      _error = null;
      // No query: the source's own Popular, so an empty search is not a blank page.
      pages = _query.trim().isEmpty
          ? await ref.read(
              getPopularProvider(source: widget.source, page: 1).future,
            )
          : await ref.read(
              searchProvider(
                source: widget.source,
                page: 1,
                query: _query,
                filterList: const [],
              ).future,
            );
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _isLoading = false;
        });
      }
    } finally {
      release();
    }
  }

  Widget _result(BuildContext context, MManga manga) {
    void open({bool add = false}) => pushToMangaReaderDetail(
      ref: ref,
      context: context,
      getManga: manga,
      lang: widget.source.lang!,
      itemType: widget.source.itemType,
      useMaterialRoute: !add,
      source: widget.source.name!,
      sourceId: widget.source.id,
      addToFavourite: add,
      found: widget.found,
    );
    return GlobalSearchResultCard(
      manga: manga,
      source: widget.source,
      anySource: true,
      width: _cover.width,
      height: _cover.height,
      padding: _around,
      onActivate: open,
      // A direct add, as a long press elsewhere, with no check for the same
      // title from another source: that belongs to the detail page's button.
      onLongPress: () => open(add: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;

    // A source with nothing to show takes no slot between those with results.
    final error = _error;
    final hasResults = error == null && (pages?.list.isNotEmpty ?? false);
    final collapsed = !_isLoading && !hasResults;

    if (!_isLoading && hasResults) widget.onAnswer?.call(null);
    if (collapsed) {
      widget.onAnswer?.call(switch (sourceProblem(error)) {
        _ when error == null => l10n.no_result,
        // The error itself says the most about a fault in the extension.
        SourceProblem.extension =>
          "${l10n.failed} ${'$error'.replaceAll(RegExp(r'\s+'), ' ').trim()}",
        final problem => [
          problem.text(l10n),
          ?problem.advice(l10n),
        ].join(' · '),
      });
      return AfterSiteCheck(
        url: checkOf(error),
        again: () {
          setState(() => _isLoading = true);
          _init();
        },
        child: const SizedBox.shrink(),
      );
    }

    final header = ListTile(
      dense: true,
      onTap: () {
        Navigator.push(
          context,
          createRoute(
            page: MangaHomeScreen(
              query: _query,
              source: widget.source,
              // With no query the row shows Popular, so the source opens on that.
              isSearch: _query.trim().isNotEmpty,
              found: widget.found,
            ),
          ),
        );
      },
      // The source's icon, as in the sources list, so a row of results is
      // found by its look as well as its name.
      leading: SourceIcon(iconUrl: widget.source.iconUrl),
      title: Text(widget.source.name!),
      subtitle: Text(languageName(context, widget.source.lang!)),
      trailing: const ShioriRowArrow(),
    );

    final room = GlobalSearchResultCard.roomFor(context, _cover, _around);
    return ClipRect(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          // No retry here: a failure is almost always a broken extension failing again.
          SizedBox(
            height: room.height,
            child: _isLoading
                // The shape of what is coming: a row of covers.
                ? ListView(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsetsDirectional.only(
                      start: ShioriSpace.s16,
                    ),
                    children: [
                      for (var i = 0; i < 6; i++)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            top: 2,
                            end: ShioriSpace.s16,
                          ),
                          child: CoverCardSkeleton(
                            width: _cover.width,
                            coverHeight: _cover.height,
                          ),
                        ),
                    ],
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemExtent: room.width,
                    // With the 14 points before a card and its ring's 2, its
                    // cover starts 16 from the edge, under the source's icon.
                    padding: isTv
                        ? const EdgeInsets.symmetric(horizontal: ShioriSpace.s8)
                        : const EdgeInsetsDirectional.only(end: 14),
                    itemCount: pages!.list.length,
                    itemBuilder: (context, index) =>
                        _result(context, pages!.list[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

const _cover = Size(150, 220);

/// On a TV the room the focused card grows into.
EdgeInsetsGeometry get _around => isTv
    ? const EdgeInsets.all(ShioriSpace.s8)
    : const EdgeInsetsDirectional.only(start: 14);
