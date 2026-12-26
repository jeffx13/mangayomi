import 'package:mangayomi/modules/widgets/swipe_to_delete.dart';

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history_filters.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/activity/activity_cover.dart';
import 'package:mangayomi/modules/activity/activity_download.dart';
import 'package:mangayomi/modules/activity/activity_selection.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:mangayomi/modules/updates/widgets/update_menu.dart';
import 'package:mangayomi/modules/history/history_entry.dart';
import 'package:mangayomi/modules/history/history_feed.dart';
import 'package:mangayomi/modules/activity/activity_filters.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/modules/widgets/tv_row_button.dart';
import 'package:mangayomi/providers/history_filters_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/sync_progress_provider.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/providers/today_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/services/reader/chapter_progress.dart';
import 'package:mangayomi/services/reader/next_chapter.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

Future<void> confirmClearHistory(BuildContext context, ItemType kind) async {
  final l10n = context.l10n;
  final confirmed = await showShioriConfirm(
    context,
    title: l10n.remove_everything,
    message: l10n.remove_history_msg(kind.localized(l10n)),
    confirmLabel: l10n.remove,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!confirmed) return;
  await historyRepository.deleteAll(
    await historyRepository.getIdsByItemType(kind),
  );
}

class HistoryTab extends ConsumerStatefulWidget {
  const HistoryTab({
    required this.itemType,
    required this.query,
    this.onSelectionChanged,
    super.key,
  });

  final String query;
  final ItemType itemType;
  final ValueChanged<int>? onSelectionChanged;

  @override
  ConsumerState<HistoryTab> createState() => HistoryTabState();
}

class HistoryTabState extends ConsumerState<HistoryTab> with ActivitySelection {
  @override
  ValueChanged<int>? get onSelectionChanged => widget.onSelectionChanged;

  /// Deleted only once the message with Undo is gone, or the screen.
  final _removed = <int>{};

  /// Those that Undo still brings back, and what keeps them from their end.
  var _undoable = <int, String?>{};
  void Function()? _keep;

  HistoryFeed? _feed;
  var _stale = false;
  var _visible = true;
  var _count = historyPageSize;
  var _readQuery = '';
  HistoryFilters _readFilters = const HistoryFilters();

  /// Where the finished chapters listed lead, by the line's id.
  final _next = <int, Chapter>{};

  late final StreamSubscription<void> _changes;
  StreamSubscription<void>? _reads;
  List<int> _watched = const [];

  @override
  void initState() {
    super.initState();
    _changes = historyRepository.watchLazy().listen((_) => _changed());
  }

  @override
  void dispose() {
    _keep?.call();
    if (_undoable.isNotEmpty) _deleteRemoved();
    _changes.cancel();
    _reads?.cancel();
    super.dispose();
  }

  // A reader saves its place all the time: nothing is read until back in sight.
  void _changed() {
    _stale = true;
    if (mounted && _visible) setState(() {});
  }

  HistoryFeed _read(HistoryFilters filters, {int? count}) => readHistory(
    widget.itemType,
    search: widget.query,
    filters: filters,
    count: count ?? _count,
    without: _removed,
  );

  HistoryFeed _current(HistoryFilters filters) {
    final feed = _feed;
    if (feed != null &&
        !(_stale && _visible) &&
        _readQuery == widget.query &&
        identical(_readFilters, filters)) {
      return feed;
    }
    _stale = false;
    // Another question is answered from its first page.
    if (_readQuery != widget.query || !identical(_readFilters, filters)) {
      _count = historyPageSize;
    }
    _readQuery = widget.query;
    _readFilters = filters;
    _next.clear();
    final read = _feed = _read(filters);
    final titles = {for (final line in read.lines) line.manga.id!}.toList()
      ..sort();
    if (!const ListEquality<int>().equals(titles, _watched)) {
      _watched = titles;
      _reads?.cancel();
      _reads = titles.isEmpty
          ? null
          : chapterRepository
                .watchReadChangesOf(titles)
                .listen((_) => _changed());
    }
    return read;
  }

  List<HistoryLine> _picked() => [
    for (final line in _read(_readFilters, count: 1 << 30).lines)
      if (selected.contains(line.history.id)) line,
  ];

  @override
  void selectAll() => setSelection([
    for (final line in _read(_readFilters, count: 1 << 30).lines)
      line.history.id!,
  ]);

  /// What a tap on [line] opens.
  Chapter _opens(HistoryLine line) {
    final (:history, :chapter, :manga) = line;
    return isFinished(manga.itemType, chapter)
        ? _next[history.id!] ??= pickUpAfter(
            manga,
            chapter..manga.value = manga,
          )
        : chapter;
  }

  @override
  List<ShioriBarAction> selectionActions(BuildContext context) {
    final l10n = context.l10n;
    final lines = _picked();
    // Marked as the line names them; what a finished one leads to is unseen.
    final named = [
      for (final line in lines) line.chapter..manga.value = line.manga,
    ];
    final read = bulkChapterTargetReadState(named);
    return [
      ShioriBarAction(
        id: 'read',
        icon: Icon(
          read ? Symbols.done_all_rounded : Symbols.remove_done_rounded,
        ),
        label: widget.itemType.markShort(l10n, read: read),
        tooltip: widget.itemType.markAs(l10n, read: read),
        onPressed: () {
          clearSelection();
          markUpdates(this.context, widget.itemType, named, read: read);
        },
      ),
      ShioriBarAction(
        id: 'download',
        icon: const Icon(Symbols.download_rounded),
        label: l10n.download,
        onPressed: () {
          clearSelection();
          downloadFromSources(this.context, ref, [
            for (final line in lines) _opens(line)..manga.value = line.manga,
          ]);
        },
      ),
      ShioriBarAction(
        id: 'remove',
        icon: const Icon(Symbols.delete_rounded),
        label: l10n.remove,
        onPressed: () {
          final ids = selected.toList();
          clearSelection();
          _remove(context.l10n, ids);
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    _visible = TickerMode.valuesOf(context).enabled;
    // For the headings, anew each day.
    ref.watch(todayProvider);
    final filters = ref.watch(
      historyFiltersProvider.select(
        (all) => all[widget.itemType] ?? const HistoryFilters(),
      ),
    );
    final feed = _current(filters);
    final sync = ref.watch(synchingProvider(syncId: 1));
    final list = _list(context, l10n, filters, feed);
    return Column(
      children: [
        if (sync.stuck(DateTime.now())) _syncTrouble(context, l10n, sync),
        if (filters.isOn)
          ActivityFilterChips(
            filters,
            onChanged: (next) => ref
                .read(historyFiltersProvider.notifier)
                .set(widget.itemType, next),
          ),
        Expanded(
          child: sync.syncOn && sync.isConnected
              ? RefreshIndicator(onRefresh: _syncNow, child: list)
              : list,
        ),
      ],
    );
  }

  Widget _syncTrouble(
    BuildContext context,
    AppLocalizations l10n,
    SyncPreference sync,
  ) => ShioriSettingRow(
    icon: Symbols.sync_problem_rounded,
    title: l10n.history_sync_trouble(
      dateFormat(
        '${sync.failingSince}',
        ref: ref,
        context: context,
        useRelativeTimesTamps: false,
      ),
    ),
    arrow: true,
    onTap: () => context.push(
      SettingsPage.backup.route,
      extra: const SettingsTarget(tab: SettingsTab.sync),
    ),
  );

  Future<void> _syncNow() async {
    if (ref.read(syncProgressProvider(syncId: 1)).active) return;
    await ref
        .read(syncServerProvider(syncId: 1).notifier)
        .startSync(context.l10n, false);
  }

  /// Scrolls even with nothing in it, so that it can still be pulled down.
  Widget _empty(Widget child) => CustomScrollView(
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: [SliverFillRemaining(hasScrollBody: false, child: child)],
  );

  Widget _list(
    BuildContext context,
    AppLocalizations l10n,
    HistoryFilters filters,
    HistoryFeed feed,
  ) {
    if (feed.lines.isEmpty) {
      // A search or a filter with no matches isn't an empty history.
      if (filters.isOn && feed.any) {
        return _empty(
          ShioriEmptyState(
            mood: ShioriMood.searching,
            title: l10n.no_result,
            actionLabel: l10n.reset,
            onAction: () => ref
                .read(historyFiltersProvider.notifier)
                .set(widget.itemType, const HistoryFilters()),
          ),
        );
      }
      if (widget.query.isNotEmpty) {
        return _empty(
          ShioriEmptyState(
            mood: ShioriMood.searching,
            title: l10n.no_result,
            actionLabel: l10n.creator_search_all,
            onAction: () => context.push(
              '/globalSearch',
              extra: (widget.query, widget.itemType),
            ),
          ),
        );
      }
      return _empty(
        ShioriEmptyState(
          mood: ShioriMood.asleep,
          title: widget.itemType == ItemType.anime
              ? l10n.nothing_watched_recently
              : l10n.nothing_read_recently,
          actionLabel: l10n.library,
          onAction: () => context.go(libraryRouteFor(widget.itemType)),
        ),
      );
    }
    final items = <Object>[];
    DateTime? day;
    for (final line in feed.lines) {
      final at = DateTime.fromMillisecondsSinceEpoch(
        int.parse(line.history.date!),
      );
      final date = DateTime(at.year, at.month, at.day);
      if (date != day) items.add(day = date);
      items.add(line);
    }
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: pageBottomInsets(context),
          sliver: SliverList.builder(
            itemCount: items.length + (feed.more ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == items.length) return _more();
              return switch (items[index]) {
                final DateTime date => ShioriSectionHeader(
                  overline: true,
                  title: dateFormat(
                    null,
                    context: context,
                    stringDate: '$date',
                    ref: ref,
                  ),
                ),
                final line => _line(context, l10n, line as HistoryLine),
              };
            },
          ),
        ),
      ],
    );
  }

  Widget _more() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !(_feed?.more ?? false)) return;
      setState(() {
        _count = _feed!.lines.length + historyPageSize;
        _feed = null;
      });
    });
    return const Padding(
      padding: EdgeInsets.all(ShioriSpace.s16),
      child: Center(child: ShioriLoading.inline()),
    );
  }

  Widget _line(BuildContext context, AppLocalizations l10n, HistoryLine line) {
    final (:history, :chapter, :manga) = line;
    final id = history.id!;
    final next = _opens(line);
    void open() => (next..manga.value = manga).pushToReaderView(
      context,
      ignoreIsRead: true,
    );
    final selecting = selected.isNotEmpty;
    final picked = selected.contains(id);
    Widget row({
      VoidCallback? onTap,
      VoidCallback? onLongPress,
      VoidCallback? onCover,
    }) => ShioriListRow(
      leading: ActivityCover(manga, chosen: picked, onTap: onCover),
      title: manga.name!,
      // Or the season at a long name's end is lost.
      titleMaxLines: 2,
      subtitle: historyLine(manga, chapter, next, l10n),
      subtitleEnd: ' · ${dateFormatHour(history.date!, context)}',
      selected: picked,
      onTap: onTap,
      onLongPress: onLongPress,
      onSecondaryTap: onLongPress,
    );
    if (isTv) {
      // A held OK, or the remote's menu button, offers what a swipe does.
      void menu() => _menu(l10n, manga, id);
      return CallbackShortcuts(
        key: ValueKey(id),
        bindings: {const SingleActivator(LogicalKeyboardKey.contextMenu): menu},
        child: TvListRow(
          children: [
            Expanded(
              child: TvRowButton(onTap: open, onLongPress: menu, child: row()),
            ),
          ],
        ),
      );
    }
    return SwipeToDelete(
      key: ValueKey(id),
      enabled: !selecting,
      onDelete: () => _remove(l10n, [id]),
      child: row(
        onTap: selecting ? () => toggle([id]) : open,
        onLongPress: () => toggle([id]),
        onCover: selecting
            ? null
            : () => context.push('/manga-reader/detail', extra: manga.id),
      ),
    );
  }

  void _menu(AppLocalizations l10n, Manga manga, int id) =>
      showShioriSheet<void>(
        context,
        title: manga.name,
        builder: (context) => ShioriSettingRow(
          autofocus: true,
          icon: Symbols.delete_rounded,
          title: l10n.remove,
          onTap: () {
            Navigator.pop(context);
            _remove(l10n, [id]);
          },
        ),
      );

  /// Easy to undo, so nothing asks first.
  void _remove(AppLocalizations l10n, List<int> ids) {
    if (ids.isEmpty) return;
    _keep?.call();
    _undoable = {..._undoable, ...historyRepository.datesOf(ids)};
    final all = [..._undoable.keys];
    setState(() {
      _removed.addAll(ids);
      _feed = null;
    });
    _keep = toastWithUndo(
      l10n.history_lines_removed(all.length),
      act: _deleteRemoved,
      undo: () {
        _keep = null;
        _undoable = {};
        _removed.removeAll(all);
        _changed();
      },
    );
  }

  Future<void> _deleteRemoved() async {
    _keep = null;
    final removed = _undoable;
    _undoable = {};
    final readSince = await historyRepository.deleteUnchanged(removed);
    if (readSince.isEmpty) return;
    _removed.removeAll(readSince);
    _changed();
  }
}
