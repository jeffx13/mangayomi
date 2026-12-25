import 'package:mangayomi/modules/updates/widgets/update_menu.dart';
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
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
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

class UpdateTab extends ConsumerStatefulWidget {
  final String query;
  final ItemType itemType;

  final VoidCallback onRefresh;
  const UpdateTab({
    required this.itemType,
    required this.query,
    required this.onRefresh,
    super.key,
  });

  @override
  ConsumerState<UpdateTab> createState() => _UpdateTabState();
}

class _UpdateTabState extends ConsumerState<UpdateTab> {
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
  List<Chapter> _unreadOf(List<Update> all, String day) => chapterRepository
      .getAllByIds([
        for (final update in all)
          if (_dayOf(update) == day) ?(update.chapter..loadSync()).value?.id,
      ])
      .nonNulls
      .where((c) => !(c.isRead ?? false))
      .toList();

  void _download(List<Chapter> chapters, List<Source> sources) {
    final titles = {
      for (final manga
          in mangaRepository
              .getAllByIds({for (final c in chapters) c.mangaId!}.toList())
              .nonNulls)
        if (hasInstalledSource(sources, manga)) manga.id,
    };
    queueDownloads(ProviderScope.containerOf(context), [
      for (final c in chapters)
        if (titles.contains(c.mangaId)) c,
    ]);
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
    return update.when(
      data: (all) {
        final entries = all.take(_shown).toList();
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

        int? lastUpdated;
        for (final c in chapterByUpdateId.values) {
          final value = mangaById[c.mangaId]?.lastUpdate;
          if (value != null && (lastUpdated == null || value > lastUpdated)) {
            lastUpdated = value;
          }
        }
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
                const SliverToBoxAdapter(child: NewChaptersOffer()),
                if (lastUpdated != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ShioriSpace.s16,
                        ShioriSpace.s8,
                        ShioriSpace.s16,
                        ShioriSpace.s8,
                      ),
                      child: Text(
                        l10n.library_last_updated(
                          dateFormat(
                            lastUpdated.toString(),
                            ref: ref,
                            context: context,
                            showHOURorMINUTE: true,
                          ),
                        ),
                        style: context.shiori.text.meta.copyWith(
                          color: context.shiori.color.fgMuted,
                        ),
                      ),
                    ),
                  ),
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
                        return ShioriSectionHeader(
                          overline: true,
                          title: dateFormat(
                            null,
                            context: context,
                            stringDate: groupByValue,
                            ref: ref,
                          ),
                          actionLabel: canDownload ? l10n.download_all : null,
                          onAction: canDownload
                              ? () => _download(
                                  _unreadOf(all, groupByValue),
                                  sources,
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
                      },
                    );
                  },
                  itemBuilder: (context, element) {
                    final manga = mangaById[element.mangaId]!;
                    final chapters = [
                      for (final u in element.updates) chapterByUpdateId[u.id]!,
                    ];
                    final next = _next(manga, chapters, asked);
                    if (chapters.length == 1) {
                      return UpdateChapterListTileWidget(
                        chapter: chapters.single,
                        manga: manga,
                        opens: next,
                      );
                    }
                    return SeriesUpdatesTile(
                      key: ValueKey('${element.mangaId}-${element.day}'),
                      manga: manga,
                      chapters: chapters,
                      opens: next,
                    );
                  },
                  itemComparator: (item1, item2) =>
                      item1.latest.compareTo(item2.latest),
                  order: GroupedListOrder.DESC,
                ),
                if (all.length > entries.length)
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
              const SliverToBoxAdapter(child: NewChaptersOffer()),
              SliverFillRemaining(
                hasScrollBody: false,
                // A search with no matches isn't an empty list.
                child: widget.query.isNotEmpty
                    ? ShioriEmptyState(
                        mood: ShioriMood.searching,
                        title: l10n.no_result,
                      )
                    : ShioriEmptyState(
                        mood: ShioriMood.asleep,
                        title: l10n.no_recent_updates,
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
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            children: [for (var i = 0; i < 8; i++) const ShioriSkeletonRow()],
          ),
        );
      },
    );
  }
}
