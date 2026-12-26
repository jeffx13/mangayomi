import 'package:mangayomi/models/history_filters.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/activity/activity_download.dart';
import 'package:mangayomi/modules/activity/activity_filters.dart';
import 'package:mangayomi/modules/activity/activity_selection.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:mangayomi/modules/updates/widgets/update_menu.dart';
import 'package:mangayomi/modules/updates/widgets/updates_line.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/providers/history_filters_state_provider.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/update.dart';

import 'dart:async';

import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/services/reader/next_chapter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/widgets/custom_sliver_grouped_list_view.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/installed_sources_provider.dart';
import 'package:mangayomi/modules/updates/providers/updates_last_seen_provider.dart';
import 'package:mangayomi/modules/updates/widgets/new_chapters_offer.dart';
import 'package:mangayomi/modules/updates/widgets/series_updates.dart';
import 'package:mangayomi/modules/updates/widgets/update_chapter_list_tile_widget.dart';
import 'package:mangayomi/modules/history/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/widgets/library_update_runner.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/today_provider.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:shiori/shiori.dart';
import 'package:go_router/go_router.dart';

Future<void> updateKind(
  WidgetRef ref,
  BuildContext context,
  ItemType kind,
) async {
  final titles = await mangaRepository.getFavoritesNonLocalArchiveByItemType(
    kind,
  );
  if (!context.mounted) return;
  await updateLibrary(
    ref: ref,
    context: context,
    mangaList: titles,
    itemType: kind,
    wholeLibrary: true,
  );
}

Future<void> confirmClearUpdates(BuildContext context, ItemType kind) async {
  final l10n = context.l10n;
  final confirmed = await showShioriConfirm(
    context,
    title: l10n.remove_everything,
    message: l10n.remove_updates_msg(kind.localized(l10n)),
    confirmLabel: l10n.remove,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!confirmed) return;
  final ids = await updateRepository.getIdsByItemType(kind);
  if (ids.isNotEmpty) await updateRepository.deleteAll(ids);
}

/// [shown], unless only another kind has news since [since].
ItemType kindWithNews(List<ItemType> kinds, ItemType shown, int since) {
  final unseen = listedUpdates(
    updateRepository.getUnreadExcludingHiddenItemTypes(
      hideManga: !kinds.contains(ItemType.manga),
      hideAnime: !kinds.contains(ItemType.anime),
      hideNovel: !kinds.contains(ItemType.novel),
      since: since,
    ),
  );
  ItemType? newest;
  var newestAt = 0;
  for (final update in unseen) {
    update.chapter.loadSync();
    final manga = update.chapter.value?.manga;
    manga?.loadSync();
    final kind = manga?.value?.itemType;
    final at = int.tryParse(update.date ?? '') ?? 0;
    if (kind == null || at <= since) continue;
    if (kind == shown) return shown;
    if (at > newestAt) {
      newest = kind;
      newestAt = at;
    }
  }
  return newest ?? shown;
}

/// The next unread, older ones too; a new title starts at the oldest [found].
Chapter chapterToRead(
  Manga manga,
  List<Chapter> found, {
  required bool incognito,
}) {
  final next = openingChapterFor(manga, incognito: incognito, unreadOnly: true);
  if (next != null) return next;
  final inOrder = inReadingOrder(manga, found);
  return inOrder.firstWhere(
    (c) => !(c.isRead ?? false),
    orElse: () => inOrder.first,
  );
}

final unreadUpdateCountProvider = StreamProvider.autoDispose
    .family<int, ItemType>((ref, kind) {
      ref.watch(updatesRuleProvider);
      return updateRepository
          .watchUnreadByItemType(kind)
          .asyncMap(listedUpdatesInPassing)
          .map((updates) => updates.length)
          .distinct();
    });

/// Of the titles with updates, for the filter.
Set<String> updateSources(ItemType kind) => {
  for (final manga
      in mangaRepository
          .getAllByIds(updateRepository.mangaIdsByItemType(kind).toList())
          .nonNulls)
    if (manga.source?.isNotEmpty ?? false) manga.source!,
};

/// Those of [updates] that [filters] keep.
Iterable<Update> filterUpdates(List<Update> updates, HistoryFilters filters) {
  if (!filters.isOn) return updates;
  final sources = filters.sources.isEmpty
      ? null
      : {
          for (final manga
              in mangaRepository
                  .getAllByIds({for (final u in updates) ?u.mangaId}.toList())
                  .nonNulls)
            if (filters.sources.contains(manga.source)) manga.id,
        };
  // Lazy: a chapter is only read for as far as the list reaches.
  return updates.where((u) {
    if (sources != null && !sources.contains(u.mangaId)) return false;
    if (filters.unfinished == 0) return true;
    if (!u.chapter.isLoaded) u.chapter.loadSync();
    final chapter = u.chapter.value;
    return chapter != null && !(chapter.isRead ?? false);
  });
}

class UpdateTab extends ConsumerStatefulWidget {
  final String query;
  final ItemType itemType;

  final VoidCallback onRefresh;
  final ValueChanged<int>? onSelectionChanged;
  const UpdateTab({
    required this.itemType,
    required this.query,
    required this.onRefresh,
    this.onSelectionChanged,
    super.key,
  });

  @override
  ConsumerState<UpdateTab> createState() => UpdateTabState();
}

/// Its selection is of chapters, by id.
class UpdateTabState extends ConsumerState<UpdateTab> with ActivitySelection {
  @override
  ValueChanged<int>? get onSelectionChanged => widget.onSelectionChanged;

  /// Not listed any more; [_waiting] of them are deleted only once the message
  /// with Undo is gone, or the screen.
  final _removed = <int>{};
  final _waiting = <int>{};
  void Function()? _keep;

  /// What the list last had, the filters applied.
  Iterable<Update> _all = const [];

  /// Each row loads its chapter and is never pruned.
  var _shown = _page;
  static const _page = 500;

  /// Kept: a library update writes its list again and again.
  final _toRead = <int, (String, Chapter)>{};
  var _stale = false;
  var _visible = true;

  late final List<StreamSubscription<void>> _changes;

  @override
  void initState() {
    super.initState();
    // A reader saves its place all the time: nothing is worked out until back.
    void forget(void _) {
      _stale = true;
      if (mounted && _visible) setState(() {});
    }

    _changes = [
      historyRepository.watchLazy().listen(forget),
      chapterRepository.watchReadChanges().listen(forget),
    ];
  }

  @override
  void dispose() {
    _keep?.call();
    if (_waiting.isNotEmpty) _deleteRemoved();
    for (final changes in _changes) {
      changes.cancel();
    }
    super.dispose();
  }

  Chapter _next(Manga manga, List<Chapter> found, String asked) {
    final from =
        '$asked ${[for (final c in found) '${c.id}${c.isRead}'].join(' ')}';
    final known = _toRead[manga.id!];
    if (known != null && known.$1 == from) return known.$2;
    final next = chapterToRead(
      manga,
      found,
      incognito: ref.read(incognitoModeStateProvider),
    );
    _toRead[manga.id!] = (from, next);
    return next;
  }

  String _dayOf(Update update) => dateFormat(
    update.date!,
    context: context,
    ref: ref,
    forHistoryValue: true,
    useRelativeTimesTamps: false,
  );

  /// Also those further down than the list reaches yet.
  List<Chapter> _unreadOf(Iterable<Update> all, String day) => chapterRepository
      .getAllByIds([
        for (final update in all)
          if (_dayOf(update) == day) ?(update.chapter..loadSync()).value?.id,
      ])
      .nonNulls
      .where((c) => !(c.isRead ?? false))
      .toList();

  Chapter? _chapterOf(Update update) => (update.chapter..loadSync()).value;

  @override
  void selectAll() =>
      setSelection([for (final update in _all) ?_chapterOf(update)?.id]);

  @override
  List<ShioriBarAction> selectionActions(BuildContext context) {
    final l10n = context.l10n;
    final chapters = chapterRepository
        .getAllByIds(selected.toList())
        .nonNulls
        .toList();
    final read = bulkChapterTargetReadState(chapters);
    final bookmarked =
        chapters.isNotEmpty && chapters.every((c) => c.isBookmarked ?? false);
    void done() => clearSelection();
    return [
      ShioriBarAction(
        id: 'read',
        icon: Icon(
          read ? Symbols.done_all_rounded : Symbols.remove_done_rounded,
        ),
        label: widget.itemType.markShort(l10n, read: read),
        tooltip: widget.itemType.markAs(l10n, read: read),
        onPressed: () {
          done();
          markUpdates(this.context, widget.itemType, chapters, read: read);
        },
      ),
      ShioriBarAction(
        id: 'download',
        icon: const Icon(Symbols.download_rounded),
        label: l10n.download,
        onPressed: () {
          done();
          downloadFromSources(this.context, ref, chapters);
        },
      ),
      ShioriBarAction(
        id: 'bookmark',
        icon: Icon(
          bookmarked
              ? Symbols.bookmark_remove_rounded
              : Symbols.bookmark_add_rounded,
        ),
        label: bookmarked ? l10n.remove_bookmark : l10n.bookmark,
        onPressed: () {
          done();
          for (final chapter in chapters) {
            chapter.setBookmarked(!bookmarked);
            chapterRepository.setBookmarked(chapter.id!, !bookmarked);
          }
          setState(() {});
        },
      ),
      ShioriBarAction(
        id: 'remove',
        icon: const Icon(Symbols.delete_rounded),
        label: l10n.remove,
        onPressed: () {
          final ids = [
            for (final update in _all)
              if (selected.contains(_chapterOf(update)?.id)) update.id!,
          ];
          done();
          _remove(l10n, ids);
        },
      ),
    ];
  }

  /// Easy to undo, so nothing asks first.
  void _remove(AppLocalizations l10n, List<int> ids) {
    if (ids.isEmpty) return;
    _keep?.call();
    setState(() => _removed.addAll(ids));
    _waiting.addAll(ids);
    _keep = toastWithUndo(
      l10n.updates_removed(_waiting.length),
      act: _deleteRemoved,
      undo: () {
        _keep = null;
        final back = {..._waiting};
        _waiting.clear();
        if (mounted) setState(() => _removed.removeAll(back));
      },
    );
  }

  /// Kept in [_removed], so that they stay away until the list says so too.
  Future<void> _deleteRemoved() {
    _keep = null;
    final ids = [..._waiting];
    _waiting.clear();
    return updateRepository.deleteAll(ids);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    _visible = TickerMode.valuesOf(context).enabled;
    // For the headings, anew each day.
    ref.watch(todayProvider);
    if (_stale && _visible) {
      _stale = false;
      _toRead.clear();
    }
    final provider = getAllUpdateStreamProvider(
      itemType: widget.itemType,
      search: widget.query,
    );
    final update = ref.watch(provider);
    final sources =
        ref.watch(installedSourcesProvider).asData?.value ?? const <Source>[];
    final asked =
        '${ref.watch(incognitoModeStateProvider)} '
        '${ref.watch(updatesRuleProvider)}';
    final filters = ref.watch(
      updatesFiltersProvider.select(
        (all) => all[widget.itemType] ?? const HistoryFilters(),
      ),
    );
    final head = [
      SliverToBoxAdapter(
        child: OffWhileSelecting(
          selecting: selected.isNotEmpty,
          child: Column(
            children: [
              NewChaptersOffer(kind: widget.itemType),
              UpdatesLine(kind: widget.itemType, onCheck: widget.onRefresh),
            ],
          ),
        ),
      ),
      if (filters.isOn)
        SliverToBoxAdapter(
          child: ActivityFilterChips(
            filters,
            updates: true,
            onChanged: (next) => ref
                .read(updatesFiltersProvider.notifier)
                .set(widget.itemType, next),
          ),
        ),
    ];
    return update.when(
      data: (every) {
        final all = filterUpdates(
          _removed.isEmpty
              ? every
              : [
                  for (final u in every)
                    if (!_removed.contains(u.id)) u,
                ],
          filters,
        );
        final entries = all.take(_shown).toList();
        final more = all.skip(_shown).isNotEmpty;
        _all = all;
        // Resolve chapter/manga once here instead of per row in itemBuilder.
        final chapterByUpdateId = <int, Chapter>{};
        for (final e in entries) {
          if (!e.chapter.isLoaded) e.chapter.loadSync();
          final c = e.chapter.value;
          if (c != null) chapterByUpdateId[e.id!] = c;
        }
        final mangaIds = chapterByUpdateId.values
            .map((c) => c.mangaId)
            .whereType<int>()
            .toSet()
            .toList();
        final mangaById = {
          for (final m in mangaRepository.getAllByIds(mangaIds).nonNulls)
            m.id!: m,
        };

        // A deleted chapter or title would leave a grey hole in release.
        final resolved = entries.where((e) {
          final chapter = chapterByUpdateId[e.id];
          return chapter != null && mangaById.containsKey(chapter.mangaId);
        }).toList();

        final groups = groupUpdatesBySeries(
          resolved,
          mangaIdOf: (u) => chapterByUpdateId[u.id]?.mangaId,
          dayOf: _dayOf,
        );
        if (resolved.isNotEmpty) {
          return RefreshIndicator(
            onRefresh: () async => widget.onRefresh(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                ...head,
                CustomSliverGroupedListView<SeriesDayUpdates, String>(
                  // One row per series and day.
                  elements: groups,
                  groupBy: (element) => element.day,
                  groupSeparatorBuilder: (String groupByValue) {
                    final unread = [
                      for (final g in groups)
                        if (g.day == groupByValue)
                          for (final u in g.updates)
                            if (chapterByUpdateId[u.id] case final chapter?
                                when !(chapter.isRead ?? false))
                              chapter,
                    ];
                    // Only those whose source is there to ask.
                    final day = [
                      for (final c in unread)
                        if (hasInstalledSource(sources, mangaById[c.mangaId]!))
                          c,
                    ];
                    // Progress is written twice a second: only this rebuilds.
                    return Consumer(
                      builder: (context, ref, _) {
                        final downloaded =
                            ref
                                .watch(downloadedChapterIdsProvider)
                                .asData
                                ?.value ??
                            const <int>{};
                        final canDownload =
                            !isTv &&
                            ref.watch(
                              pendingDownloadsProvider.select(
                                (pending) => day.any(
                                  (c) =>
                                      !downloaded.contains(c.id) &&
                                      needsDownload(
                                        pending.asData?.value[c.id],
                                      ),
                                ),
                              ),
                            );
                        final header = ShioriSectionHeader(
                          overline: true,
                          title: dateFormat(
                            null,
                            context: context,
                            stringDate: groupByValue,
                            ref: ref,
                          ),
                          actionLabel: canDownload ? l10n.download_all : null,
                          onAction: canDownload
                              ? () => downloadFromSources(
                                  this.context,
                                  ref,
                                  _unreadOf(all, groupByValue),
                                )
                              : null,
                          trailing: unread.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: widget.itemType == ItemType.anime
                                      ? l10n.mark_all_as_seen
                                      : l10n.mark_all_as_read,
                                  onPressed: () => markUpdates(
                                    this.context,
                                    widget.itemType,
                                    _unreadOf(all, groupByValue),
                                    read: true,
                                  ),
                                  icon: const Icon(Symbols.done_all_rounded),
                                ),
                        );
                        return OffWhileSelecting(
                          selecting: selected.isNotEmpty,
                          child: header,
                        );
                      },
                    );
                  },
                  itemBuilder: (context, element) {
                    final manga = mangaById[element.mangaId]!;
                    final chapters = [
                      for (final u in element.updates) chapterByUpdateId[u.id]!,
                    ];
                    final next = _next(manga, chapters, asked);
                    // A television's held OK opens a menu instead.
                    final picks = isTv ? null : UpdatePicks(selected, toggle);
                    if (chapters.length == 1) {
                      return UpdateChapterListTileWidget(
                        chapter: chapters.single,
                        manga: manga,
                        opens: next,
                        picks: picks,
                      );
                    }
                    return SeriesUpdatesTile(
                      key: ValueKey('${element.mangaId}-${element.day}'),
                      manga: manga,
                      chapters: chapters,
                      opens: next,
                      picks: picks,
                    );
                  },
                  itemComparator: (item1, item2) =>
                      item1.latest.compareTo(item2.latest),
                  order: GroupedListOrder.DESC,
                ),
                if (more)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(ShioriSpace.s16),
                      child: Center(
                        child: ShioriButton.secondary(
                          label: l10n.load_more,
                          icon: Symbols.expand_more_rounded,
                          onPressed: () => setState(() => _shown += _page),
                        ),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: pageBottomInsets(context),
                  sliver: const SliverToBoxAdapter(child: SizedBox()),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => widget.onRefresh(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              ...head,
              SliverFillRemaining(
                hasScrollBody: false,
                // Or the tabs' bar lies over the button under the lines above.
                child: Padding(
                  padding: pageBottomInsets(context),
                  // A search or a filter with no matches isn't an empty list.
                  child: filters.isOn && every.isNotEmpty
                      ? ShioriEmptyState(
                          mood: ShioriMood.searching,
                          title: l10n.no_result,
                          actionLabel: l10n.reset,
                          onAction: () => ref
                              .read(updatesFiltersProvider.notifier)
                              .set(widget.itemType, const HistoryFilters()),
                        )
                      : widget.query.isNotEmpty
                      ? ShioriEmptyState(
                          mood: ShioriMood.searching,
                          title: l10n.no_result,
                          actionLabel: l10n.creator_search_all,
                          onAction: () => context.push(
                            '/globalSearch',
                            extra: (widget.query, widget.itemType),
                          ),
                        )
                      : ShioriEmptyState(
                          mood: ShioriMood.asleep,
                          title: l10n.no_recent_updates,
                        ),
                ),
              ),
            ],
          ),
        );
      },
      error: (Object error, StackTrace stackTrace) {
        return ErrorState(
          detail: error,
          onRetry: () => ref.invalidate(provider),
        );
      },
      loading: () {
        return ShioriLoadingRegion(
          label: context.l10n.loading,
          child: CustomScrollView(
            physics: const NeverScrollableScrollPhysics(),
            slivers: [
              ...head,
              SliverList.list(
                children: [
                  for (var i = 0; i < 8; i++) const ShioriSkeletonRow(),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
