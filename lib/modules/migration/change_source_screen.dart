import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/browse/global_search/no_sources_reason.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_service.dart';
import 'package:mangayomi/modules/migration/services/source_matches.dart';
import 'package:mangayomi/modules/migration/widgets/change_source_dialog.dart';
import 'package:mangayomi/modules/migration/widgets/source_match_row.dart';
import 'package:mangayomi/modules/title/add_to_library.dart';
import 'package:mangayomi/modules/title/mark_read_offer.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/modules/widgets/fold_row.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A source's title one picked by hand, with its chapters.
typedef PickedSource = ({Source source, MManga title, MManga preview});

/// The chapter or episode one is at: where reading goes on, or the last where
/// all is read. Null before anything was begun, or where it has no number.
ChapterPlace? placeOfTitle(Manga manga) {
  final chapters = withoutTrailers(manga.chapters);
  final named = namedChapterOf(manga, chapters, incognito: false);
  if (named == null) return null;
  final chapter = named.again ? manga.chaptersInOrder().last : named.chapter;
  final (season, number) = ChapterRecognition().seasonAndNumberOf(
    manga.name ?? '',
    chapter,
  );
  if (number == null || number >= ChapterRecognition.largestChapterNumber) {
    return null;
  }
  return (season: season, number: number);
}

/// "7" for 7.0, "7.5" as it is.
String chapterNumberText(double number) =>
    number == number.truncate() ? '${number.truncate()}' : '$number';

/// The sources that have a title, to compare before moving to one. With a
/// [trackSearch] it adds the title and links that entry instead; where [pick]
/// is set it only says which one was chosen.
class ChangeSourceScreen extends ConsumerStatefulWidget {
  const ChangeSourceScreen({
    required this.manga,
    this.trackSearch,
    this.pick = false,
    super.key,
  });

  final Manga manga;
  final TrackSearch? trackSearch;
  final bool pick;

  @override
  ConsumerState<ChangeSourceScreen> createState() => _ChangeSourceScreenState();
}

class _ChangeSourceScreenState extends ConsumerState<ChangeSourceScreen> {
  /// The title as it is searched for, without the source's dub mark.
  late final String _title = withoutDub(
    widget.manga.name ?? widget.manga.author ?? '',
  );
  late final _field = TextEditingController(text: _title);

  late final bool _pinnedOnly = ref.read(onlyIncludePinnedSourceStateProvider);
  late final List<Source> _installed = sourceRepository.getUsableByItemType(
    widget.manga.itemType,
  );
  late final List<Source> _sources = [
    for (final source in _installed)
      if ((!_pinnedOnly || (source.isPinned ?? false)) &&
          (!(source.isNsfw ?? false) || ref.read(showNSFWStateProvider)))
        source,
  ];

  late final ChapterPlace? _place = widget.trackSearch == null
      ? placeOfTitle(widget.manga)
      : null;

  late final _matches = SourceMatches(
    ref: ref,
    manga: widget.manga,
    sources: _sources,
    place: _place,
  );

  /// The sure matches as they stand on screen. Once a finger has been on the
  /// list, a new one goes below, so that none moves under it.
  final _order = <int?>[];
  bool _touched = false;
  bool _showNothing = false;
  bool? _showOthers;

  @override
  void initState() {
    super.initState();
    _matches.search();
  }

  @override
  void dispose() {
    _matches.dispose();
    _field.dispose();
    super.dispose();
  }

  void _search(String typed) {
    final name = typed.trim();
    _order.clear();
    _touched = false;
    _showNothing = false;
    _showOthers = null;
    _matches.search(typed: name.isEmpty || name == _title ? null : name);
  }

  List<SourceMatch> _sureInOrder() {
    final sure = [
      for (final match in _matches.found)
        if (match.sure) match,
    ]..sort(compareSourceMatches);
    if (!_touched) _order.clear();
    for (final match in sure) {
      if (!_order.contains(match.source.id)) _order.add(match.source.id);
    }
    return [
      for (final id in _order) ...sure.where((match) => match.source.id == id),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.trackSearch == null ? l10n.migrate : l10n.add_to_library,
        ),
      ),
      body: _sources.isEmpty
          ? NoSourcesState(
              itemType: widget.manga.itemType,
              installed: _installed.length,
              pinnedOnly: _pinnedOnly,
            )
          : Listener(
              onPointerDown: (_) => _touched = true,
              child: ListenableBuilder(
                listenable: _matches,
                builder: (context, _) {
                  final sure = _sureInOrder();
                  final top = sure.isEmpty
                      ? null
                      : sure.reduce(
                          (a, b) => compareSourceMatches(b, a) < 0 ? b : a,
                        );
                  final others = [
                    for (final match in _matches.found)
                      if (!match.sure) match,
                  ]..sort((a, b) => b.score.compareTo(a.score));
                  final done = _matches.searching.isEmpty;
                  final showOthers = _showOthers ?? (done && sure.isEmpty);
                  return ListView(
                    padding: pageInsets(context),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          ShioriSpace.s16,
                          ShioriSpace.s4,
                          ShioriSpace.s16,
                          ShioriSpace.s4,
                        ),
                        child: ShioriSearchField(
                          hint: l10n.search,
                          controller: _field,
                          onSubmitted: _search,
                        ),
                      ),
                      if (_place case final place?)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            ShioriSpace.s16,
                            ShioriSpace.s12,
                            ShioriSpace.s16,
                            ShioriSpace.s8,
                          ),
                          child: Semantics(
                            header: true,
                            child: Text(
                              widget.manga.itemType == ItemType.anime
                                  ? l10n.change_at_episode(
                                      chapterNumberText(place.number),
                                    )
                                  : l10n.change_at_chapter(
                                      chapterNumberText(place.number),
                                    ),
                              style: tokens.text.section.copyWith(
                                color: tokens.color.fg,
                              ),
                            ),
                          ),
                        ),
                      for (final (i, match) in sure.indexed)
                        _row(
                          match,
                          best: match == top && _isBest(match),
                          first: i == 0,
                        ),
                      if (!done) _stillSearching(),
                      for (final (source, error) in _matches.failed)
                        _failure(source, error),
                      if (others.isNotEmpty) ...[
                        FoldRow(
                          title: l10n.change_other_titles(others.length),
                          open: showOthers,
                          onTap: () =>
                              setState(() => _showOthers = !showOthers),
                        ),
                        if (showOthers)
                          for (final match in others) _row(match),
                      ],
                      if (_matches.nothing.isNotEmpty) ...[
                        FoldRow(
                          title: l10n.sources_with_no_results(
                            _matches.nothing.length,
                          ),
                          open: _showNothing,
                          onTap: () =>
                              setState(() => _showNothing = !_showNothing),
                        ),
                        if (_showNothing)
                          for (final source in _matches.nothing)
                            ShioriListRow(
                              title: source.name ?? '',
                              subtitle: languageName(context, source.lang!),
                            ),
                      ],
                      if (done && _matches.found.isEmpty)
                        ShioriEmptyState(
                          compact: true,
                          mood: ShioriMood.searching,
                          title: l10n.no_titles_match,
                          message: l10n.change_try_another_name,
                        ),
                    ],
                  );
                },
              ),
            ),
    );
  }

  bool _isBest(SourceMatch match) {
    final chapters = match.chapters;
    return chapters != null && chapters.has && chapters.count > 0;
  }

  Widget _row(SourceMatch match, {bool best = false, bool first = false}) {
    final l10n = context.l10n;
    final chapters = match.chapters;
    final newest = chapters?.newest;
    return SourceMatchRow(
      key: ValueKey(match.source.id),
      source: match.source,
      title: match.title,
      best: best,
      autofocus: isTv && first,
      lines: [
        if (chapters != null)
          [
            countOfChapters(l10n, widget.manga.itemType, chapters.count),
            if (newest != null)
              l10n.change_newest(
                dateFormat('$newest', ref: ref, context: context),
              ),
          ].join(' · ')
        else
          match.title.name ?? l10n.mass_migration_unknown_title,
      ],
      has: chapters == null || _place == null ? null : chapters.has,
      verdict: chapters == null ? null : _verdict(chapters),
      onTap: () => _open(match),
    );
  }

  String? _verdict(SourceChapters chapters) {
    final l10n = context.l10n;
    final episodes = widget.manga.itemType == ItemType.anime;
    final place = _place;
    if (place == null) return null;
    final number = chapterNumberText(place.number);
    if (chapters.has) {
      return episodes
          ? l10n.change_has_episode(number)
          : l10n.change_has_chapter(number);
    }
    final ranges = chapters.ranges;
    final within = ranges.any(
      (r) => place.number >= r.$1 && place.number <= r.$2,
    );
    if (ranges.isEmpty || ranges.length > 3 || within) {
      return episodes
          ? l10n.change_lacks_episode(number)
          : l10n.change_lacks_chapter(number);
    }
    final runs = [
      for (final (first, last) in ranges)
        first == last ? '$first' : '$first–$last',
    ];
    return l10n.change_only(
      runs.length == 1
          ? runs.single
          : l10n.change_and(
              runs.sublist(0, runs.length - 1).join(', '),
              runs.last,
            ),
    );
  }

  Widget _stillSearching() {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final waiting = _matches.searching;
    final name = waiting.first.name ?? '';
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.density.rowHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
        child: Row(
          spacing: ShioriSpace.s12,
          children: [
            // As wide as a cover, so that its words start under the others.
            const SizedBox(
              width: 48,
              child: Center(child: ShioriLoading.inline()),
            ),
            Expanded(
              child: Text(
                waiting.length == 1
                    ? l10n.change_searching_one(name)
                    : l10n.change_searching(name, waiting.length - 1),
                style: tokens.text.row.copyWith(color: tokens.color.fgMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _failure(Source source, Object error) {
    final l10n = context.l10n;
    return AfterSiteCheck(
      url: checkOf(error),
      again: () => _matches.retry(source),
      child: ShioriListRow(
        key: ValueKey('failed ${source.id}'),
        title: l10n.failed_not_answering(source.name ?? ''),
        titleMaxLines: 2,
        subtitle: failureInWords(error),
        trailing: ShioriButton.quiet(
          label: l10n.retry,
          onPressed: () => _matches.retry(source),
        ),
      ),
    );
  }

  void _open(SourceMatch match) {
    final l10n = context.l10n;
    final adds = widget.trackSearch != null;
    unawaited(
      showSourceCompareDialog(
        context,
        manga: widget.manga,
        source: match.source,
        results: match.results,
        title: adds ? l10n.track_library_add_confirm : l10n.migrate_confirm,
        confirmLabel: adds
            ? l10n.add
            : widget.pick
            ? l10n.ok
            : l10n.migrate,
        compare: !adds,
        needsChapters: !adds,
        onConfirm: (dialog, picked, preview) async {
          if (adds) return _add(dialog, match.source, picked);
          if (!widget.pick) {
            await migrateLibraryItem(
              ref: ref,
              oldManga: widget.manga,
              selectedManga: picked,
              preview: preview,
              destinationSource: match.source,
            );
          }
          if (dialog.mounted) Navigator.pop(dialog);
          if (mounted) {
            Navigator.pop<PickedSource>(context, (
              source: match.source,
              title: picked,
              preview: preview,
            ));
          }
        },
      ),
    );
  }

  Future<void> _add(BuildContext dialog, Source source, MManga found) async {
    final manga = await mangaRepository.findOrCreate(
      Manga(
        name: found.name,
        artist: found.artist,
        author: found.author,
        description: found.description,
        imageUrl: found.imageUrl,
        link: found.link,
        genre: found.genre,
        status: found.status ?? Status.unknown,
        source: source.name,
        lang: source.lang,
        itemType: widget.manga.itemType,
        sourceId: source.id,
      ),
      lang: source.lang,
    );
    final trackers = ref.read(trackerLinksProvider)
      ..found(manga.id!, widget.trackSearch!);
    if (!dialog.mounted) return;
    Navigator.pop(dialog);
    if (!mounted) return;
    void leave() => Navigator.pop(context);
    if (manga.favorite ?? false) {
      final container = ProviderScope.containerOf(context, listen: false);
      unawaited(
        trackers.linkFound(
          manga,
          offer: (link) => markReadOffer(container, manga, link),
        ),
      );
    } else {
      await addToLibraryFlow(context, ref, manga, onMigrated: leave);
    }
    if (mounted && (manga.favorite ?? false)) leave();
  }
}
