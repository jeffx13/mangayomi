import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/browse/sources/widgets/source_list_tile.dart';
import 'package:mangayomi/modules/title/widgets/migrate_result_card.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/fetch_gate.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/search.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/language.dart';

class MigrationSourceRow extends ConsumerStatefulWidget {
  final String query;

  /// Tried in turn while [query] finds nothing.
  final List<String> otherNames;
  final Manga manga;
  final TrackSearch? trackSearch;

  final Source source;
  final FetchGate fetchGate;
  final bool isFirst;
  // True for the first row with results only, which takes the TV focus.
  final bool Function()? claimAutofocus;
  const MigrationSourceRow({
    super.key,
    required this.query,
    this.otherNames = const [],
    required this.manga,
    required this.source,
    required this.fetchGate,
    this.trackSearch,
    this.isFirst = false,
    this.claimAutofocus,
  });

  @override
  ConsumerState<MigrationSourceRow> createState() => _MigrationSourceRowState();
}

class _MigrationSourceRowState extends ConsumerState<MigrationSourceRow>
    with AutomaticKeepAliveClientMixin<MigrationSourceRow> {
  // Or scrolling back would search the source again, failed ones too.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Object? _error;
  bool _isLoading = true;
  bool _autofocusFirst = false;
  MPages? pages;
  Future<void> _init() async {
    final release = await widget.fetchGate.acquire();
    // A new query replaced this row.
    if (!mounted) {
      release();
      return;
    }
    try {
      _error = null;
      for (final query in [widget.query, ...widget.otherNames]) {
        pages = await ref.read(
          searchProvider(
            source: widget.source,
            page: 1,
            query: query,
            filterList: const [],
          ).future,
        );
        if (!mounted || (pages?.list.isNotEmpty ?? false)) break;
      }
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        // Later rows wait a beat, so the first wins where it has results too.
        final claim = widget.claimAutofocus;
        if (claim != null && (pages?.list.isNotEmpty ?? false)) {
          if (!widget.isFirst) {
            await Future.delayed(const Duration(milliseconds: 150));
          }
          if (mounted && claim()) {
            setState(() => _autofocusFirst = true);
          }
        }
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

  void _retry() {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    _init();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = l10nLocalizations(context)!;
    final found = _isLoading ? null : pages?.list;
    final error = _error;
    final problem = error == null ? null : sourceProblem(error);
    final room = MigrationResultCard.roomFor(context);

    final row = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // One line, so it pushes no other titles off the screen.
        ListTile(
          dense: true,
          leading: SourceIcon(iconUrl: widget.source.iconUrl),
          title: Text(widget.source.name!),
          subtitle: Text(
            [
              languageName(context, widget.source.lang!),
              if (problem == SourceProblem.extension)
                '${l10n.failed} ${'$error'.split('\n').first}'
              else if (problem != null)
                problem.text(l10n)
              else if (found?.isEmpty ?? false)
                l10n.no_result,
            ].join(' · '),
            style: context.shiori.caption,
          ),
          trailing: error != null
              ? IconButton(
                  tooltip: l10n.retry,
                  onPressed: _retry,
                  icon: const Icon(Symbols.refresh_rounded),
                )
              : null,
        ),
        if (_isLoading)
          const SizedBox(
            height: 60,
            child: Center(child: ShioriLoading.inline()),
          ),
        if (found != null && found.isNotEmpty)
          SizedBox(
            height: room.height,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemExtent: room.width,
              // With the 10 points around a cover, 16 from the edge.
              padding: const EdgeInsets.symmetric(horizontal: 6),
              itemCount: found.length,
              itemBuilder: (_, index) => MigrationResultCard(
                oldManga: widget.manga,
                manga: found[index],
                source: widget.source,
                trackSearch: widget.trackSearch,
                autofocus: _autofocusFirst && index == 0,
              ),
            ),
          ),
      ],
    );
    return AfterSiteCheck(url: checkOf(error), again: _retry, child: row);
  }
}
