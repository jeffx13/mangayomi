import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/modules/title/widgets/tracker_facts.dart';
import 'package:mangayomi/modules/widgets/count_down.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/modules/widgets/whole_sentences.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/discovery/anilist_limit.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/services/trackers/line_up.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';

class TrackerWidgetSearch extends ConsumerStatefulWidget {
  final ItemType itemType;
  final Track track;

  /// Searched for where the track's title finds nothing.
  final String? fallback;

  /// And, one after the other, where [fallback] finds nothing either.
  final List<String> otherNames;

  /// The entry to put first, where the search finds it.
  final int? firstId;

  /// When given, a single good match is asked about before any list.
  final VoidCallback? onSure;

  /// The title being linked. Where the entry picked is one of the several its
  /// episodes count through, all of them are offered to [onAll].
  final Manga? manga;

  /// The first [watched] of the seasons were watched to the end before.
  final void Function(List<ListedSeason> seasons, int watched)? onAll;

  /// The one linked already, whose other seasons are asked for at once, without
  /// a search.
  final TrackSearch? entry;
  const TrackerWidgetSearch({
    required this.itemType,
    required this.track,
    this.fallback,
    this.otherNames = const [],
    this.firstId,
    this.onSure,
    this.manga,
    this.onAll,
    this.entry,
    super.key,
  });

  @override
  ConsumerState<TrackerWidgetSearch> createState() =>
      _TrackerWidgetSearchState();
}

class _TrackerWidgetSearchState extends ConsumerState<TrackerWidgetSearch> {
  late final _controller = TextEditingController(
    text: widget.track.title?.trim() ?? '',
  );
  List<TrackSearch> _results = [];
  String? _error;
  bool _loading = true;
  late bool _asking = widget.onSure != null;
  TrackSearch? _sure;

  /// The seasons of the show [_sure] is one of; [_lining] while they are asked
  /// for.
  _Lined? _lined;
  bool _lining = false;
  bool _markBefore = false;

  /// Why there are no other seasons to link, and whether asking again may
  /// change that.
  ({String words, bool again})? _problem;

  @override
  void initState() {
    super.initState();
    if (widget.entry case final entry?) {
      _loading = _asking = false;
      _ask(entry);
      return;
    }
    // After the first frame, so the provider isn't read during build.
    WidgetsBinding.instance.addPostFrameCallback((_) => _search());
  }

  /// What the title has here, where its episodes may count through several
  /// entries of this tracker.
  TitleSeasons? get _here {
    final manga = widget.manga;
    final syncId = widget.track.syncId;
    if (manga == null ||
        widget.onAll == null ||
        manga.itemType != ItemType.anime ||
        !linesUp(syncId)) {
      return null;
    }
    final seasons = TitleSeasons.of(manga);
    return seasons.all.isEmpty && seasons.here.isNotEmpty ? seasons : null;
  }

  /// Whether [result] may be shorter than what is here.
  bool _isShort(TrackSearch result) {
    final here = _here?.here;
    final total = result.totalChapter ?? 0;
    return here != null && (total == 0 || total < here.reduce(max));
  }

  /// Asks about [result], and for the seasons it is one of. One [picked] from
  /// the list is taken as it is where it has none.
  Future<void> _ask(TrackSearch result, {bool picked = false}) async {
    _sure = result;
    _lined = null;
    _problem = null;
    _markBefore = false;
    _lining = _isShort(result);
    if (!_lining) return;
    _Lined? lined;
    Object? failure;
    try {
      lined = await _lineUp(result);
    } catch (e, stack) {
      failure = e;
      recordError(e, stack: stack, source: 'tracker', level: LogLevel.warning);
    }
    if (!mounted || _sure != result) return;
    if (picked && lined == null && failure == null) {
      Navigator.pop(context, result);
      return;
    }
    setState(() {
      _lined = lined;
      _lining = false;
      final tracker = trackInfos(result.syncId!).$2;
      if (failure != null) {
        _problem = (
          words:
              '${context.l10n.tracker_seasons_not_loaded(tracker)}\n'
              '${failureInWords(failure)}',
          again: true,
        );
      } else if (lined == null && result == widget.entry) {
        _problem = (
          words: context.l10n.tracker_seasons_do_not_fit(tracker),
          again: false,
        );
      }
    });
  }

  Future<_Lined?> _lineUp(TrackSearch result) async {
    final manga = widget.manga!;
    final seasons = await lineUpTitle(
      manga,
      syncId: widget.track.syncId!,
      mediaId: result.mediaId!,
    );
    if (seasons.length < 2) return null;
    final title = TitleSeasons.of(manga, listed: seasons);
    final next =
        title.here.where((n) => n > title.watched).minOrNull ?? title.watched;
    return (
      seasons: seasons,
      show: askedEntry(seasons.first),
      episodes: seasons.endOf(seasons.length - 1) ?? title.here.reduce(max),
      next: next,
      place: max(0, seasons.placeOf(next)),
      watched: title.watched,
    );
  }

  /// Links [sure] with the seasons it was lined up with, if any.
  void _take(TrackSearch sure) {
    if (_lined case final lined?) {
      widget.onAll!(lined.seasons, _markBefore ? lined.place : 0);
    }
    widget.onSure?.call();
    Navigator.pop(context, sure);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _request = 0;

  Future<void> _search() async {
    final id = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    Future<List<TrackSearch>?> ask(String query) => ref
        .read(
          trackStateProvider(
            track: widget.track,
            itemType: widget.itemType,
            widgetRef: ref,
          ).notifier,
        )
        .search(query);
    try {
      final query = _controller.text.trim();
      var results = await ask(query);
      for (final other in [?widget.fallback, ...widget.otherNames]) {
        if (!mounted ||
            id != _request ||
            !(results?.isEmpty ?? true) ||
            !_tried(query, widget.track.title)) {
          break;
        }
        _controller.text = other;
        results = await ask(other.trim());
      }
      if (id != _request) return;
      final first = widget.firstId;
      _results = [
        ...?results?.where((result) => result.mediaId == first),
        ...?results?.where((result) => result.mediaId != first),
      ];
      // Only of the first search: what is typed afterwards is looked through.
      final sure = _asking
          ? _onlyMatch(_results, [
              _controller.text,
              ?widget.fallback,
              ...widget.otherNames,
            ])
          : null;
      _asking = false;
      if (sure == null) {
        _sure = null;
      } else {
        unawaited(_ask(sure));
      }
    } catch (e) {
      if (id != _request) return;
      _error = e.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = MediaQuery.of(context);
    final head = widget.onSure == null && widget.entry == null && _sure == null
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s16,
              ShioriSpace.s16,
              ShioriSpace.s16,
              ShioriSpace.s8,
            ),
            child: Semantics(
              header: true,
              child: Text(
                _sure != null
                    ? l10n.tracker_is_this_it
                    : trackInfos(widget.track.syncId!).$2,
                style: context.shiori.text.section.copyWith(
                  color: context.shiori.color.fg,
                ),
              ),
            ),
          );
    final Widget body;
    if (_sure case final sure? when !_loading) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          head!,
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: ShioriSpace.s8,
                bottom: ShioriSpace.s16 + media.padding.bottom,
              ),
              child: _SureMatch(
                result: sure,
                itemType: widget.itemType,
                lining: _lining,
                lined: _lined,
                problem: _problem?.words,
                onAgain: _problem?.again ?? false
                    ? () => setState(() => unawaited(_ask(sure)))
                    : null,
                onAlone: _problem != null && widget.entry == null
                    ? () => _take(sure)
                    : null,
                markBefore: _markBefore,
                onMarkBefore: (on) => setState(() => _markBefore = on),
                onYes: _lining ? null : () => _take(sure),
                onOther: () {
                  setState(() => _sure = null);
                  if (widget.entry != null && _results.isEmpty) _search();
                },
              ),
            ),
          ),
        ],
      );
    }
    if (_loading) {
      body = widget.track.syncId == TrackerProviders.anilist.syncId
          ? const _AnilistLoading()
          : const ShioriLoading();
    } else if (_error != null) {
      body = ErrorState(
        who: trackInfos(widget.track.syncId!).$2,
        detail: _error,
        // A tracker's search has no web view to offer.
        advice: switch (sourceProblem(_error)) {
          SourceProblem.refused ||
          SourceProblem.browserCheck => l10n.failed_not_answering_advice,
          _ => null,
        },
        onRetry: _search,
        compact: true,
      );
    } else if (_results.isEmpty) {
      body = ShioriEmptyState(
        mood: ShioriMood.searching,
        title: l10n.no_result,
        compact: true,
      );
    } else {
      body = ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.only(
          bottom: ShioriSpace.s16 + media.padding.bottom,
        ),
        itemCount: _results.length,
        itemBuilder: (context, index) => _ResultRow(
          result: _results[index],
          itemType: widget.itemType,
          onTap: () {
            final result = _results[index];
            if (_isShort(result)) {
              setState(() => unawaited(_ask(result, picked: true)));
            } else {
              Navigator.pop(context, result);
            }
          },
        ),
      );
    }
    return AnimatedSize(
      duration: ShioriMotion.of(context, ShioriMotion.standard),
      curve: ShioriMotion.standardCurve,
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?head,
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ShioriSpace.s16,
                0,
                ShioriSpace.s16,
                ShioriSpace.s8,
              ),
              child: ShioriSearchField(
                controller: _controller,
                hint: l10n.search,
                onSubmitted: (_) => _search(),
              ),
            ),
            Flexible(
              child: body is ListView
                  ? body
                  : ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: context.shiori.scaled(240),
                      ),
                      child: IntrinsicHeight(child: body),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Says how long AniList's limit holds the search back, where it does.
class _AnilistLoading extends StatelessWidget {
  const _AnilistLoading();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: anilistResumes,
    builder: (context, until, loading) => until == null
        ? loading!
        : CountDown(
            until: until,
            builder: (context, seconds) => seconds == 0
                ? loading!
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(child: loading!),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ShioriSpace.s24,
                        ),
                        child: Text(
                          '${context.l10n.ask_limit_reached(DiscoveryService.anilist.label)} '
                          '${context.l10n.ask_limit_goes_on(seconds)}',
                          textAlign: TextAlign.center,
                          style: context.shiori.caption,
                        ),
                      ),
                    ],
                  ),
          ),
    child: const ShioriLoading(),
  );
}

/// Whether [query] is what was searched by itself, not typed since.
bool _tried(String query, String? title) => query == title?.trim();

/// null where more than one goes by the names.
TrackSearch? _onlyMatch(List<TrackSearch> results, List<String> names) {
  final keys = {
    for (final name in names)
      if (showKey(name) case final key when key.name.isNotEmpty) key,
  };
  final matches = [
    for (final result in results)
      if ([?result.title, ...result.names].map(showKey).any(keys.contains))
        result,
  ];
  return matches.length == 1 ? matches.single : null;
}

/// The seasons a title counts through, and where it stands in them.
typedef _Lined = ({
  List<ListedSeason> seasons,

  /// The first of them.
  DiscoveryMedia? show,
  int episodes,

  /// The episode to watch next, or the last where all are watched, and the
  /// place of the season it is of.
  int next,
  int place,
  int watched,
});

class _SureMatch extends StatelessWidget {
  const _SureMatch({
    required this.result,
    required this.itemType,
    required this.lining,
    required this.lined,
    required this.problem,
    required this.onAgain,
    required this.onAlone,
    required this.markBefore,
    required this.onMarkBefore,
    required this.onYes,
    required this.onOther,
  });

  final TrackSearch result;
  final ItemType itemType;
  final bool lining;
  final _Lined? lined;

  /// Said in the place of the button that links it.
  final String? problem;
  final VoidCallback? onAgain;

  /// Links it without the seasons that did not load.
  final VoidCallback? onAlone;
  final bool markBefore;
  final ValueChanged<bool> onMarkBefore;
  final VoidCallback? onYes;
  final VoidCallback onOther;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final lined = this.lined;
    final show = lined?.show;
    final cover = show?.coverImage ?? result.coverUrl ?? '';
    final title = show?.title ?? result.title ?? '';
    final original = show?.native ?? result.originalTitle ?? '';
    final tracker = trackInfos(result.syncId!).$2;
    final score = result.score ?? 0;
    final lines = <String>[
      if ((lining || lined != null) && original != title) original,
      if (lined != null) ...[
        l10n.tracker_season_entries(
          tracker,
          lined.seasons.length,
          lined.episodes,
        ),
        l10n.tracker_your_number_of(
          itemType.name,
          lined.next,
          lined.next - lined.seasons[lined.place].begins + 1,
          seasonLabel(l10n, lined.seasons[lined.place]),
        ),
      ] else if (!lining)
        for (final line in [
          [tracker, result.kind(l10n), ?result.year],
          [
            ?result.length(l10n, itemType),
            if (score > 0) '${(score * 10).round()} %',
          ],
          [?result.state(l10n, itemType)],
        ])
          line.where((part) => part.isNotEmpty).join(' · '),
    ];
    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
      child: child,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ShioriSpace.s8,
      children: [
        padded(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ShioriSpace.s16,
            children: [
              ShioriThumbnail(
                height: tokens.scaled(160),
                child: cover.isEmpty
                    ? Icon(Symbols.image_rounded, color: tokens.color.fgMuted)
                    : Image(image: coverProvider(cover), fit: BoxFit.cover),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ShioriSpace.s4,
                  children: [
                    Text(
                      title,
                      style: tokens.text.card.copyWith(color: tokens.color.fg),
                    ),
                    for (final line in lines)
                      if (line.isNotEmpty) Text(line, style: tokens.caption),
                    if (lining)
                      ShioriLoadingRegion(
                        label: l10n.loading,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: ShioriSpace.s8,
                          children: [
                            ShioriSkeleton.line(width: tokens.scaled(150)),
                            ShioriSkeleton.line(width: tokens.scaled(180)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (lined != null && lined.place > 0)
          ShioriSwitchRow(
            title: l10n.tracker_mark_before(lined.place),
            subtitle: l10n.tracker_watched_up_to(lined.watched),
            value: markBefore,
            onChanged: onMarkBefore,
          ),
        if (problem case final problem?)
          padded(Text(problem, style: tokens.caption)),
        const SizedBox(height: ShioriSpace.s4),
        if (problem == null || onAgain != null)
          padded(
            ShioriButton(
              // Made anew once it can be pressed, so that it takes the focus.
              key: ValueKey(onYes != null),
              label: problem != null
                  ? l10n.retry
                  : lined == null
                  ? l10n.tracker_link_it
                  : l10n.tracker_link_all,
              onPressed: problem != null ? onAgain : onYes,
              expand: true,
              autofocus: true,
            ),
          ),
        if (onAlone != null)
          padded(
            ShioriButton.quiet(
              label: l10n.tracker_link_it,
              onPressed: onAlone,
              expand: true,
            ),
          ),
        padded(
          ShioriButton.quiet(
            label: l10n.tracker_search_another,
            onPressed: onOther,
            expand: true,
          ),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.result,
    required this.itemType,
    required this.onTap,
  });

  final TrackSearch result;
  final ItemType itemType;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final title = result.title ?? '';
    final original = result.originalTitle ?? '';
    final facts = result.facts(context.l10n, itemType);
    final summary = result.summary?.trim() ?? '';
    final cover = result.coverUrl ?? '';
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s16,
          vertical: ShioriSpace.s8,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: ShioriSpace.s12,
          children: [
            ShioriThumbnail(
              height: tokens.scaled(96),
              child: cover.isEmpty
                  ? Icon(Symbols.image_rounded, color: c.fgMuted)
                  : Image(image: coverProvider(cover), fit: BoxFit.cover),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.text.row.copyWith(
                      color: c.fg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (original.isNotEmpty && original != title)
                    Text(original, style: tokens.caption),
                  if (facts.isNotEmpty)
                    Text(facts, style: tokens.caption.copyWith(color: c.fg)),
                  if (summary.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: ShioriSpace.s4),
                      child: WholeSentences(
                        summary,
                        maxLines: 3,
                        style: tokens.text.meta.copyWith(color: c.fgMuted),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<TrackSearch?> trackersSearchDraggableMenu(
  BuildContext context, {
  required Track track,
  required ItemType itemType,
  String? fallback,
  List<String> otherNames = const [],
  int? firstId,
  VoidCallback? onSure,
  Manga? manga,
  void Function(List<ListedSeason> seasons, int watched)? onAll,
  TrackSearch? entry,
}) {
  return showShioriSheet<TrackSearch>(
    context,
    title: track.syncId == null || onSure != null || entry != null
        ? null
        : trackInfos(track.syncId!).$2,
    scrollable: false,
    builder: (_) => TrackerWidgetSearch(
      track: track,
      itemType: itemType,
      fallback: fallback,
      otherNames: otherNames,
      firstId: firstId,
      onSure: onSure,
      manga: manga,
      onAll: onAll,
      entry: entry,
    ),
  );
}
