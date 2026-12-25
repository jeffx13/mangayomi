import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/modules/widgets/entry_badge_chip.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/modules/more/data_and_storage/downloads_by_title_screen.dart';
import 'package:mangayomi/modules/widgets/row_handle.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/download_manager/download_queue_order.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/modules/widgets/tv_menu.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/platform_utils.dart';

class DownloadQueueScreen extends ConsumerStatefulWidget {
  const DownloadQueueScreen({super.key});

  @override
  ConsumerState<DownloadQueueScreen> createState() =>
      _DownloadQueueScreenState();
}

class _DownloadQueueScreenState extends ConsumerState<DownloadQueueScreen> {
  /// Series and chapter names by download id, loaded once: progress ticks
  /// rebuild the list many times a second, and each load reads two links.
  final _names = <int, ({String manga, String chapter})>{};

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
      if (_names.containsKey(d.id)) {
        valid.add(d);
        continue;
      }
      final chapter = d.chapter.value;
      final manga = chapter?.manga.value;
      if (chapter == null || manga == null) {
        if (d.id != null) orphanIds.add(d.id!);
      } else {
        _names[d.id!] = (
          manga: manga.name ?? '',
          chapter: localizedMessage(
            (l10n) => nameOfChapter(chapter, manga, l10n),
          ),
        );
        valid.add(d);
      }
    }
    if (orphanIds.isNotEmpty) downloadRepository.deleteAll(orphanIds);
    return valid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return StreamBuilder(
      stream: _queue,
      builder: (context, snapshot) {
        final valid = snapshot.data;
        if (valid == null || valid.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.download_queue),
              leading: isTv
                  ? IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      autofocus: true,
                      icon: const BackButtonIcon(),
                      onPressed: () => Navigator.of(context).pop(),
                    )
                  : null,
            ),
            body: const Column(
              children: [
                DownloadsOnDevice(),
                Expanded(child: _NothingQueued()),
              ],
            ),
          );
        }
        final entries = DownloadQueueOrder.sorted(valid);
        return Scaffold(
          appBar: AppBar(
            title: Row(
              spacing: ShioriSpace.s8,
              children: [
                Flexible(child: WholeText(l10n.download_queue)),
                EntryBadgeChip(label: entries.length.toString()),
              ],
            ),
            actions: [
              // Pause while downloads run; otherwise start every download
              // in the queue again, failed ones included, from the top.
              ListenableBuilder(
                listenable: Listenable.merge([
                  downloadsPaused,
                  scheduledDownloads,
                ]),
                builder: (context, _) {
                  final running =
                      !downloadsPaused.value &&
                      scheduledDownloads.value.isNotEmpty;
                  return IconButton(
                    tooltip: running ? l10n.pause : l10n.resume_all_downloads,
                    onPressed: running
                        ? pauseDownloads
                        : () => _resumeAll(entries),
                    icon: Icon(
                      running
                          ? Symbols.pause_rounded
                          : Symbols.play_arrow_rounded,
                      fill: 1,
                    ),
                  );
                },
              ),
              ShioriMenuButton(
                tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
                items: [
                  if (entries.any((e) => (e.failed ?? 0) > 0))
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
          body: ReorderableListView.builder(
            header: const DownloadsOnDevice(),
            buildDefaultDragHandles: false,
            padding: pageInsets(context),
            itemCount: entries.length,
            // onReorderItem's newIndex already allows for the lifted item.
            onReorderItem: (oldIndex, newIndex) {
              final ids = entries.map((e) => e.id!).toList();
              final moved = ids.removeAt(oldIndex);
              ids.insert(newIndex, moved);
              // Rebuilt at once so the row stays where it was dropped, and
              // again once the order is saved, which the list is sorted by.
              setState(() {});
              DownloadQueueOrder.setOrder(ids).then((_) {
                if (mounted) setState(() {});
              });
            },
            itemBuilder: (context, index) {
              final element = entries[index];
              return _buildRow(context, l10n, entries, element, index);
            },
          ),
        );
      },
    );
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
      final chapter = e.chapter.value;
      if (chapter != null) {
        chapter.cancelDownloads(e.id);
      } else {
        await downloadRepository.delete(e.id!);
      }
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
      final chapter = e.chapter.value;
      if (chapter != null) {
        chapter.cancelDownloads(e.id);
      } else {
        await downloadRepository.delete(e.id!);
      }
    }
  }

  Future<void> _resumeAll(List<Download> entries) async {
    for (final entry in entries) {
      final chapter = entry.chapter.value;
      if (chapter != null) {
        await downloadRepository.enqueue(chapter);
      }
    }
    if (!mounted) return;
    BackgroundWork.startedByPerson(BackgroundWorkKind.download);
    resumeDownloads(ProviderScope.containerOf(context, listen: false));
  }

  Widget _buildRow(
    BuildContext context,
    AppLocalizations l10n,
    List<Download> entries,
    Download element,
    int index,
  ) {
    return ConstrainedBox(
      key: ValueKey(element.id),
      constraints: BoxConstraints(
        minHeight: context.shiori.density.rowHeight + ShioriSpace.s16,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          RowHandle(index),
          const SizedBox(width: ShioriSpace.s16),
          Expanded(
            child: Builder(
              builder: (context) {
                final tokens = context.shiori;
                final failed = (element.failed ?? 0) > 0;
                final total = element.total ?? 0;
                final progress = total > 0
                    ? (element.succeeded ?? 0) / total
                    : 0.0;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Row(
                      spacing: ShioriSpace.s8,
                      children: [
                        Expanded(
                          child: Text(
                            _names[element.id]?.manga ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.text.row.copyWith(
                              color: tokens.color.fg,
                            ),
                          ),
                        ),
                        // A queued download that isn't running is waiting for
                        // the connection or for the paused queue.
                        ListenableBuilder(
                          listenable: Listenable.merge([
                            downloadWait,
                            downloadsPaused,
                            scheduledDownloads,
                          ]),
                          builder: (context, _) => Text(
                            failed
                                ? l10n.download_failed
                                : downloadHeldBy(l10n, element.id) ??
                                      (progress > 0
                                          ? '${(progress * 100).round()}%'
                                          : l10n.queued),
                            style: tokens.text.meta.copyWith(
                              color: failed
                                  ? tokens.color.error.foreground
                                  : tokens.color.fgMuted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      _names[element.id]?.chapter ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.caption,
                    ),
                    const SizedBox(height: ShioriSpace.s4),
                    // Why it failed, in place of its progress.
                    if (failed && (element.error ?? '').isNotEmpty)
                      Text(
                        element.error!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption.copyWith(
                          color: tokens.color.error.foreground,
                        ),
                      )
                    else
                      TweenAnimationBuilder<double>(
                        duration: ShioriMotion.of(
                          context,
                          ShioriMotion.standard,
                        ),
                        curve: ShioriMotion.standardCurve,
                        tween: Tween<double>(begin: 0, end: progress),
                        builder: (context, value, _) => ShioriProgressBar(
                          value: value,
                          height: 4,
                          color: failed
                              ? tokens.color.error.foreground
                              : tokens.color.accent,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(ShioriSpace.s8),
            child: isTv
                // An anchored dropdown is a poor remote target, so pop the same
                // actions in the centre on TV.
                ? IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .moreButtonTooltip,
                    icon: const Icon(Symbols.more_vert_rounded, fill: 1),
                    onPressed: () async {
                      final picked = await showTvMenu(
                        context,
                        title: _names[element.id]?.manga ?? '',
                        options: [
                          for (final action in _actionsFor(element))
                            TvMenuOption(action.label(l10n)),
                        ],
                      );
                      if (picked != null && context.mounted) {
                        _onDownloadAction(
                          _actionsFor(element)[picked],
                          element,
                          entries,
                        );
                      }
                    },
                  )
                : ShioriMenuButton(
                    tooltip: MaterialLocalizations.of(context)
                        .moreButtonTooltip,
                    items: [
                      for (final action in _actionsFor(element)) ...[
                        // Moves first, then the cancels, set apart.
                        if (action == _QueueAction.cancel) null,
                        ShioriMenuItem(
                          label: action.label(l10n),
                          icon: action.icon,
                          destructive: action == _QueueAction.cancelAll,
                          onSelected: () =>
                              _onDownloadAction(action, element, entries),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// The actions in [element]'s menu; Retry only once it failed.
  List<_QueueAction> _actionsFor(Download element) => [
    for (final action in _QueueAction.values)
      if (action != _QueueAction.retry || (element.failed ?? 0) > 0) action,
  ];

  /// The per-download actions, shared by the popup menu off-TV and the centred
  /// TV menu.
  void _onDownloadAction(
    _QueueAction action,
    Download element,
    List<Download> entries,
  ) {
    final mangaId = element.chapter.value?.mangaId;
    bool inSeries(Download e) =>
        mangaId != null && e.chapter.value?.mangaId == mangaId;
    switch (action) {
      case _QueueAction.retry:
        // Only this chapter starts; a paused queue stays paused.
        final chapter = element.chapter.value;
        if (chapter == null) return;
        startDownload(
          ProviderScope.containerOf(context, listen: false),
          chapter,
        );
      case _QueueAction.moveToTop:
      case _QueueAction.moveToBottom:
      case _QueueAction.moveSeriesToTop:
      case _QueueAction.moveSeriesToBottom:
        final series =
            action == _QueueAction.moveSeriesToTop ||
            action == _QueueAction.moveSeriesToBottom;
        final seriesIds = {
          for (final e in entries)
            if (inSeries(e)) e.id!,
        };
        // The gate re-reads this order before each start, so the downloads
        // still waiting follow it at once.
        DownloadQueueOrder.setOrder(
          DownloadQueueOrder.move(
            [for (final e in entries) e.id!],
            series ? seriesIds.contains : (id) => id == element.id,
            toTop:
                action == _QueueAction.moveToTop ||
                action == _QueueAction.moveSeriesToTop,
          ),
        ).then((_) {
          if (mounted) setState(() {});
        });
      case _QueueAction.cancel:
        if (element.chapter.value != null) {
          element.chapter.value!.cancelDownloads(element.id!);
        } else {
          // Orphaned download: just delete the record.
          downloadRepository.delete(element.id!);
        }
      case _QueueAction.cancelAll:
        for (final e in entries.where(inSeries).toList()) {
          final chapter = chapterRepository.findByIdSync(e.chapter.value!.id!);
          chapter?.cancelDownloads(e.id!);
        }
    }
  }
}

class _NothingQueued extends StatelessWidget {
  const _NothingQueued();

  @override
  Widget build(BuildContext context) => ShioriEmptyState(
    mood: ShioriMood.asleep,
    title: context.l10n.no_downloads,
    compact: true,
  );
}

/// What a queued download's menu offers, in menu order.
enum _QueueAction {
  retry(Symbols.refresh_rounded),
  moveToTop(Symbols.vertical_align_top_rounded),
  moveSeriesToTop(Symbols.keyboard_double_arrow_up_rounded),
  moveToBottom(Symbols.vertical_align_bottom_rounded),
  moveSeriesToBottom(Symbols.keyboard_double_arrow_down_rounded),
  cancel(Symbols.close_rounded),
  cancelAll(Symbols.cancel_rounded);

  const _QueueAction(this.icon);

  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    retry => l10n.retry,
    moveToTop => l10n.move_to_top,
    moveSeriesToTop => l10n.move_series_to_top,
    moveToBottom => l10n.move_to_bottom,
    moveSeriesToBottom => l10n.move_series_to_bottom,
    cancel => l10n.cancel,
    cancelAll => l10n.cancel_all_for_this_series,
  };
}
