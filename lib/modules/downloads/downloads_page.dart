import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/downloads/missing_extras.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/modules/more/data_and_storage/downloads_by_title_screen.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_limits.dart';
import 'package:mangayomi/modules/settings/downloads/widgets/download_limit_rows.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/download_live.dart';
import 'package:mangayomi/services/download_manager/download_queue_order.dart';
import 'package:mangayomi/services/downloads_by_title.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/pinyin.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:go_router/go_router.dart';

typedef _Queued = ({Manga manga, String name});

/// What runs and waits on top, what is kept on this device under it.
class DownloadsPage extends ConsumerStatefulWidget {
  const DownloadsPage({super.key});

  @override
  ConsumerState<DownloadsPage> createState() => _DownloadsPageState();
}

class _DownloadsPageState extends ConsumerState<DownloadsPage> {
  /// Title and name by download id, loaded once: progress ticks rebuild the
  /// list many times a second, and each load reads two links.
  final _queued = <int, _Queued>{};

  var _byName = false;

  // Insertion order is the base the manual order is applied to, so rows don't
  // jump as progress ticks.
  late final Stream<List<Download>> _queue = downloadRepository
      .watchPending()
      .map(_withoutOrphans);

  /// [pending] without the downloads whose chapter or series is gone, whose
  /// records are deleted.
  List<Download> _withoutOrphans(List<Download> pending) {
    final orphanIds = <int>[];
    final valid = <Download>[];
    for (final d in pending) {
      if (!_queued.containsKey(d.id)) {
        final chapter = d.chapter.value;
        final manga = chapter?.manga.value;
        if (chapter == null || manga == null) {
          if (d.id != null) orphanIds.add(d.id!);
          continue;
        }
        _queued[d.id!] = (
          manga: manga,
          // "Chapter 59" stays in one line.
          name:
              '${manga.name ?? ''} · '
              '${localizedMessage((l10n) => nameOfChapter(chapter, manga, l10n)).replaceAll(RegExp(r' (?=\d)'), '\u00a0')}',
        );
      }
      valid.add(d);
    }
    if (orphanIds.isNotEmpty) downloadRepository.deleteAll(orphanIds);
    return valid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (:titles, :found) = ref.watch(downloadsByTitleProvider);
    return StreamBuilder(
      stream: _queue,
      builder: (context, snapshot) {
        final entries = snapshot.data == null
            ? null
            : DownloadQueueOrder.sorted(snapshot.data!);
        final queued = entries?.isNotEmpty ?? false;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.downloads),
            leading: isTv
                ? IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    autofocus: true,
                    icon: const BackButtonIcon(),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                : null,
            actions: [
              if (queued)
                ShioriMenuButton(
                  tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
                  items: [
                    if (entries!.any((e) => (e.failed ?? 0) > 0))
                      ShioriMenuItem(
                        label: l10n.clear_failed_downloads,
                        icon: Symbols.clear_all_rounded,
                        onSelected: () => _clearFailed(l10n, entries),
                      ),
                    ShioriMenuItem(
                      label: l10n.cancel_all_downloads,
                      icon: Symbols.cancel_rounded,
                      destructive: true,
                      onSelected: () => _cancelAll(l10n, entries),
                    ),
                  ],
                ),
            ],
          ),
          body: entries == null || titles == null
              ? ShioriLoadingRegion(
                  label: l10n.loading,
                  child: ListView(
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (var i = 0; i < 6; i++) const ShioriSkeletonRow(),
                    ],
                  ),
                )
              : entries.isEmpty && titles.isEmpty
              ? ShioriEmptyState(
                  mood: ShioriMood.asleep,
                  title: l10n.no_downloads,
                  message: l10n.no_downloads_hint,
                  actionLabel: l10n.library,
                  onAction: () => context.go('/MangaLibrary'),
                )
              : CustomScrollView(
                  slivers: [
                    if (entries.isNotEmpty) ..._running(context, entries),
                    if (titles.isNotEmpty)
                      ..._kept(context, entries, titles, found),
                    SliverPadding(padding: pageBottomInsets(context)),
                  ],
                ),
        );
      },
    );
  }

  List<Widget> _running(BuildContext context, List<Download> entries) {
    final l10n = context.l10n;
    return [
      SliverToBoxAdapter(
        // Pause while downloads run; otherwise start every download in the
        // queue again, failed ones included, from the top.
        child: ListenableBuilder(
          listenable: Listenable.merge([
            downloadsPaused,
            scheduledDownloads,
            runningDownloads,
          ]),
          builder: (context, _) {
            final running =
                !downloadsPaused.value && scheduledDownloads.value.isNotEmpty;
            return ShioriSectionHeader(
              title: downloadsPaused.value
                  ? l10n.paused
                  : runningDownloads.value.isEmpty
                  ? l10n.queued
                  : l10n.background_downloading,
              count: entries.length,
              overline: true,
              trailing: IconButton(
                tooltip: running ? l10n.pause : l10n.resume_all_downloads,
                onPressed: running ? pauseDownloads : () => _resumeAll(entries),
                icon: Icon(
                  running ? Symbols.pause_rounded : Symbols.play_arrow_rounded,
                  fill: 1,
                ),
              ),
            );
          },
        ),
      ),
      SliverToBoxAdapter(
        child: ListenableBuilder(
          listenable: _held,
          builder: (context, _) => _limitNote(context, entries),
        ),
      ),
      SliverReorderableList(
        itemCount: entries.length,
        proxyDecorator: (child, _, _) =>
            Material(color: context.shiori.color.ink2, child: child),
        // onReorderItem's newIndex already allows for the lifted item.
        onReorderItem: (oldIndex, newIndex) {
          final ids = entries.map((e) => e.id!).toList();
          final moved = ids.removeAt(oldIndex);
          ids.insert(newIndex, moved);
          // Rebuilt at once so the row stays where it was dropped, and again
          // once the order is saved, which the list is sorted by.
          setState(() {});
          DownloadQueueOrder.setOrder(ids).then((_) {
            if (mounted) setState(() {});
          });
        },
        itemBuilder: (context, index) => ReorderableDelayedDragStartListener(
          key: ValueKey(entries[index].id),
          index: index,
          child: _row(context, entries, entries[index]),
        ),
      ),
    ];
  }

  late final _held = Listenable.merge([downloadHold, scheduledDownloads]);

  /// How many queued by themselves wait for room or their hours.
  int _waiting(List<Download> entries) => downloadHold.value == null
      ? 0
      : entries
            .where(
              (entry) =>
                  entry.byItself == true &&
                  (entry.failed ?? 0) == 0 &&
                  !isDownloadScheduled(entry.id),
            )
            .length;

  /// Why they wait, and what can be done about it.
  Widget _limitNote(BuildContext context, List<Download> entries) {
    final hold = downloadHold.value;
    final waiting = _waiting(entries);
    if (hold == null || waiting == 0) return const SizedBox.shrink();
    final l10n = context.l10n;
    final tokens = context.shiori;
    final settings = settingsRepository.current;
    final (from, to) = downloadHours(settings);
    String clock(int minute) =>
        TimeOfDay(hour: minute ~/ 60, minute: minute % 60).format(context);
    final (:titles, :found) = ref.read(downloadsByTitleProvider);
    final read = [
      for (final title in titles ?? const <DownloadedTitle>[])
        ...title.chapters.where(isDoneWith),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        0,
        ShioriSpace.s16,
        ShioriSpace.s12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ShioriSpace.s8,
        children: [
          Text(switch (hold) {
            DownloadHold.room => l10n.download_room_reached(
              downloadRoom(settings).formattedFileSize(),
              waiting,
            ),
            DownloadHold.hours => l10n.download_hours_waiting(
              clock(from),
              clock(to),
              waiting,
            ),
          }, style: tokens.text.row.copyWith(color: tokens.color.fg)),
          if (hold == DownloadHold.room)
            Wrap(
              spacing: ShioriSpace.s8,
              runSpacing: ShioriSpace.s8,
              children: [
                ShioriButton.secondary(
                  label: l10n.download_room_raise,
                  onPressed: () => pickDownloadRoom(context),
                ),
                if (read.isNotEmpty)
                  ShioriButton.secondary(
                    label:
                        '${l10n.delete_read_downloads} · '
                        '${downloadedSize(read, found)}',
                    maxLines: 3,
                    onPressed: () => deleteDownloadsAndMeasure(context, read),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  /// What the row of [element] says under its name.
  String _said(AppLocalizations l10n, Download element, DownloadLive? live) {
    if (downloadHeldBy(l10n, element.id) case final held?) return held;
    final share = (element.total ?? 0) > 0
        ? (element.succeeded ?? 0) / element.total!
        : 0.0;
    final percent = share > 0 ? '${(share * 100).round()}%' : null;
    if (!runningDownloads.value.contains(element.id)) {
      return percent ?? l10n.queued;
    }
    final kind = _queued[element.id]!.manga.itemType;
    final speed = live?.speed;
    final bytes = live?.bytes;
    final totalBytes = live?.totalBytes;
    final String? amount;
    if (live != null && kind == ItemType.manga && live.total > 0) {
      amount = l10n.page_of(live.done, live.total);
    } else if (bytes != null && totalBytes != null) {
      amount = l10n.done_of_total(
        bytes.formattedFileSize(),
        totalBytes.formattedFileSize(),
      );
    } else {
      amount = percent;
    }
    final said = [
      ?amount,
      if (speed != null) l10n.per_second(speed.round().formattedFileSize()),
    ].join(' · ');
    return said.isEmpty ? l10n.background_downloading : said;
  }

  Widget _row(BuildContext context, List<Download> entries, Download element) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final queued = _queued[element.id]!;
    final failed = (element.failed ?? 0) > 0;
    final share = (element.total ?? 0) > 0
        ? (element.succeeded ?? 0) / element.total!
        : 0.0;
    void menu() => _menu(context, entries, element);
    return InkWell(
      onTap: menu,
      onSecondaryTap: menu,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          ShioriSpace.s16,
          ShioriSpace.s8,
          ShioriSpace.s4,
          ShioriSpace.s8,
        ),
        child: Row(
          spacing: ShioriSpace.s12,
          children: [
            _cover(queued.manga),
            Expanded(
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  downloadWait,
                  downloadsPaused,
                  downloadHold,
                  scheduledDownloads,
                  runningDownloads,
                  downloadLive,
                ]),
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ShioriSpace.s4,
                  children: [
                    Text(
                      queued.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.text.row.copyWith(color: tokens.color.fg),
                    ),
                    if (!failed &&
                        (share > 0 ||
                            runningDownloads.value.contains(element.id)))
                      ShioriProgressBar(value: share, height: 4),
                    Text(
                      failed
                          ? [
                              l10n.download_failed,
                              if ((element.error ?? '').isNotEmpty)
                                element.error!,
                            ].join(' · ')
                          : _said(
                              l10n,
                              element,
                              downloadLive.value[element.id],
                            ),
                      maxLines: failed ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.caption.copyWith(
                        color: failed ? tokens.color.error.foreground : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (failed)
                  IconButton(
                    tooltip: l10n.retry,
                    icon: const Icon(Symbols.refresh_rounded),
                    onPressed: () => _retry(element),
                  ),
                IconButton(
                  tooltip: l10n.cancel,
                  icon: const Icon(Symbols.close_rounded),
                  color: tokens.color.fgMuted,
                  onPressed: () => _cancel(element),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static const _coverWidth = 38.0;

  Widget _cover(Manga manga) => ShioriThumbnail(
    width: _coverWidth,
    height: _coverWidth / coverAspect,
    child: RetriedCover(resolveCoverImage(manga, ref, line: true)),
  );

  List<Widget> _kept(
    BuildContext context,
    List<Download> entries,
    List<DownloadedTitle> titles,
    Map<int, List<FoundFile>> found,
  ) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    int name(DownloadedTitle a, DownloadedTitle b) => compareNatural(
      nameToSortBy(a.manga.name ?? ''),
      nameToSortBy(b.manga.name ?? ''),
    );
    final sizes = {
      for (final title in titles)
        title.manga.id!: downloadedBytes(title.chapters, found) ?? -1,
    };
    final sorted = titles.sorted((a, b) {
      final larger = _byName
          ? 0
          : sizes[b.manga.id!]!.compareTo(sizes[a.manga.id!]!);
      return larger != 0 ? larger : name(a, b);
    });
    final all = [for (final title in sorted) ...title.chapters];
    return [
      SliverToBoxAdapter(
        child: ShioriSectionHeader(
          overline: true,
          title:
              '${l10n.sources_on_device(deviceWord(context))} · '
              '${downloadedSize(all, found)}',
          trailing: ShioriMenuButton(
            tooltip: l10n.sort,
            icon: Symbols.sort_rounded,
            items: [
              ShioriMenuItem(
                label: l10n.sort_largest_first,
                checked: !_byName,
                onSelected: () => setState(() => _byName = false),
              ),
              ShioriMenuItem(
                label: l10n.by_name,
                checked: _byName,
                onSelected: () => setState(() => _byName = true),
              ),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: ListenableBuilder(
          listenable: _held,
          // The note above offers the same.
          builder: (context, _) =>
              downloadHold.value == DownloadHold.room && _waiting(entries) > 0
              ? const SizedBox.shrink()
              : DeleteReadDownloads(
                  chapters: all,
                  found: found,
                  iconWidth: _coverWidth,
                ),
        ),
      ),
      SliverList.builder(
        itemCount: sorted.length,
        itemBuilder: (context, index) {
          final (:manga, :chapters) = sorted[index];
          return ShioriListRow(
            key: ValueKey(manga.id),
            leading: _cover(manga),
            title: manga.name ?? '',
            titleMaxLines: 2,
            subtitle: countOfChapters(l10n, manga.itemType, chapters.length),
            detail: missingExtras(l10n, chapters),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  downloadedSize(chapters, found),
                  style: tokens.text.row.copyWith(
                    color: tokens.color.fgMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (missingExtras(l10n, chapters) != null)
                  FetchMissingButton(chapters),
              ],
            ),
            onTap: () =>
                Navigator.of(context)
                    .push(createRoute(page: DownloadedTitleScreen(manga.id!))),
          );
        },
      ),
    ];
  }

  Future<void> _cancel(Download element) async {
    final chapter = element.chapter.value;
    if (chapter != null) {
      chapter.cancelDownloads(element.id);
    } else {
      // Orphaned download: just delete the record.
      await downloadRepository.delete(element.id!);
    }
  }

  // Only this chapter starts; a paused queue stays paused.
  void _retry(Download element) {
    final chapter = element.chapter.value;
    if (chapter == null) return;
    startDownload(ProviderScope.containerOf(context, listen: false), chapter);
  }

  Future<void> _cancelAll(AppLocalizations l10n, List<Download> entries) async {
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.cancel_all_downloads,
      message: l10n.cancel_all_downloads_msg,
      confirmLabel: l10n.cancel_all_downloads,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed) return;
    for (final e in entries) {
      await _cancel(e);
    }
  }

  Future<void> _clearFailed(
    AppLocalizations l10n,
    List<Download> entries,
  ) async {
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.clear_failed_downloads,
      message: l10n.clear_failed_downloads_msg,
      confirmLabel: l10n.clear_failed_downloads,
      cancelLabel: l10n.cancel,
    );
    if (!confirmed) return;
    for (final e in entries.where((e) => (e.failed ?? 0) > 0)) {
      await _cancel(e);
    }
  }

  Future<void> _resumeAll(List<Download> entries) async {
    for (final entry in entries) {
      final chapter = entry.chapter.value;
      if (chapter != null) await downloadRepository.enqueue(chapter);
    }
    if (!mounted) return;
    BackgroundWork.startedByPerson(BackgroundWorkKind.download);
    resumeDownloads(ProviderScope.containerOf(context, listen: false));
  }

  /// What a row's tap offers.
  void _menu(BuildContext context, List<Download> entries, Download element) {
    final l10n = context.l10n;
    final mangaId = _queued[element.id]!.manga.id;
    bool inSeries(Download e) => _queued[e.id]?.manga.id == mangaId;
    // The gate re-reads this order before each start, so the downloads still
    // waiting follow it at once.
    Future<void> move({required bool series, required bool toTop}) async {
      final seriesIds = {
        for (final e in entries)
          if (inSeries(e)) e.id!,
      };
      await DownloadQueueOrder.setOrder(
        DownloadQueueOrder.move(
          [for (final e in entries) e.id!],
          series ? seriesIds.contains : (id) => id == element.id,
          toTop: toTop,
        ),
      );
      if (mounted) setState(() {});
    }

    showShioriSheet<void>(
      context,
      title: _queued[element.id]!.name,
      builder: (sheet) {
        Widget action(
          IconData icon,
          String label,
          VoidCallback run, {
          bool destructive = false,
          bool autofocus = false,
        }) => ShioriSettingRow(
          icon: icon,
          title: label,
          destructive: destructive,
          autofocus: autofocus && isTv,
          onTap: () {
            Navigator.pop(sheet);
            run();
          },
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if ((element.failed ?? 0) > 0)
              action(
                Symbols.refresh_rounded,
                l10n.retry,
                () => _retry(element),
                autofocus: true,
              ),
            if (element.byItself == true && downloadHold.value != null)
              action(
                Symbols.download_rounded,
                l10n.download_now,
                () => _retry(element),
              ),
            action(
              Symbols.vertical_align_top_rounded,
              l10n.move_to_top,
              () => move(series: false, toTop: true),
              autofocus: (element.failed ?? 0) == 0,
            ),
            action(
              Symbols.keyboard_double_arrow_up_rounded,
              l10n.move_series_to_top,
              () => move(series: true, toTop: true),
            ),
            action(
              Symbols.vertical_align_bottom_rounded,
              l10n.move_to_bottom,
              () => move(series: false, toTop: false),
            ),
            action(
              Symbols.keyboard_double_arrow_down_rounded,
              l10n.move_series_to_bottom,
              () => move(series: true, toTop: false),
            ),
            action(Symbols.close_rounded, l10n.cancel, () => _cancel(element)),
            action(Symbols.cancel_rounded, l10n.cancel_all_for_this_series, () {
              for (final e in entries.where(inSeries).toList()) {
                chapterRepository
                    .findByIdSync(e.chapter.value!.id!)
                    ?.cancelDownloads(e.id!);
              }
            }, destructive: true),
          ],
        );
      },
    );
  }
}
