import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/library_removal.dart';

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/downloads/missing_extras.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/storage_usage.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/modules/widgets/selection_app_bar.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/downloads_by_title.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// The titles with downloads, and the files of their chapters as they are
/// found: null until the titles are read.
typedef DownloadsShown = ({
  List<DownloadedTitle>? titles,
  Map<int, List<FoundFile>> found,
});

final downloadsByTitleProvider =
    NotifierProvider.autoDispose<DownloadsByTitle, DownloadsShown>(
      DownloadsByTitle.new,
    );

class DownloadsByTitle extends Notifier<DownloadsShown> {
  int _run = 0;

  /// Measured a few titles at a time, so sizes show as they come.
  static const _batch = 8;

  @override
  DownloadsShown build() {
    final changes = downloadRepository.watchDownloaded().listen(
      (_) => reload(),
    );
    ref.onDispose(changes.cancel);
    return (titles: null, found: const {});
  }

  Future<void> reload() async {
    final run = ++_run;
    final voice = ref.read(readAloudProvider)?.row.id;
    final titles = downloadedTitles(
      open: {...chapterRepository.openIds(), ?voice},
    );
    state = (
      titles: titles,
      found: {
        for (final title in titles)
          for (final chapter in title.chapters)
            chapter.id!: ?state.found[chapter.id],
      },
    );
    final unmeasured = [
      for (final title in titles)
        if (title.chapters.any((c) => !state.found.containsKey(c.id))) title,
    ];
    for (final batch in unmeasured.slices(_batch)) {
      final found = await measureDownloads(batch);
      if (!ref.mounted || run != _run) return;
      state = (titles: state.titles, found: {...state.found, ...found});
    }
  }
}

/// What [chapters] take, or null while one of them is still being measured.
int? downloadedBytes(
  Iterable<Chapter> chapters,
  Map<int, List<FoundFile>> found,
) {
  if (chapters.any((c) => !found.containsKey(c.id))) return null;
  return downloadBytes([for (final c in chapters) found[c.id]!]);
}

String downloadedSize(
  Iterable<Chapter> chapters,
  Map<int, List<FoundFile>> found,
) => downloadedBytes(chapters, found)?.formattedFileSize() ?? '…';

/// [deleteDownloadsWithUndo], after which the size of what is left is read anew.
void deleteDownloadsAndMeasure(BuildContext context, List<Chapter> chapters) {
  final container = ProviderScope.containerOf(context, listen: false);
  deleteDownloadsWithUndo(
    chapters,
    settled: () => container.invalidate(downloadsSizeProvider),
  );
}

/// Deletes what is read or watched of [chapters], saying how much that is.
class DeleteReadDownloads extends ConsumerWidget {
  const DeleteReadDownloads({
    super.key,
    required this.chapters,
    required this.found,
    this.iconWidth,
  });

  final List<Chapter> chapters;
  final Map<int, List<FoundFile>> found;

  /// The width of the covers it stands above.
  final double? iconWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final read = chapters.where(isDoneWith).toList();
    final episodes = {
      for (final c in chapters) c.manga.value!.itemType == ItemType.anime,
    };
    return ShioriSettingRow(
      leading: SizedBox(
        width: iconWidth,
        child: const Icon(Symbols.auto_delete_rounded),
      ),
      title: switch ((episodes.contains(true), episodes.contains(false))) {
        (true, false) => l10n.delete_watched_downloads,
        (false, true) => l10n.delete_read_only_downloads,
        _ => l10n.delete_read_downloads,
      },
      value: read.isEmpty ? l10n.n_downloads(0) : downloadedSize(read, found),
      arrow: false,
      enabled: read.isNotEmpty,
      onTap: () => deleteDownloadsAndMeasure(context, read),
    );
  }
}

/// The downloaded chapters of one title: one or several can be deleted.
class DownloadedTitleScreen extends ConsumerStatefulWidget {
  const DownloadedTitleScreen(this.mangaId, {super.key});

  final int mangaId;

  @override
  ConsumerState<DownloadedTitleScreen> createState() =>
      _DownloadedTitleScreenState();
}

class _DownloadedTitleScreenState extends ConsumerState<DownloadedTitleScreen> {
  final _selected = <int>{};

  void _toggle(int id) => setState(
    () => _selected.contains(id) ? _selected.remove(id) : _selected.add(id),
  );

  void _select(Iterable<Chapter> chapters) =>
      setState(() => _selected.addAll(chapters.map((c) => c.id!)));

  Future<void> _open(Chapter chapter) async {
    await chapter.pushToReaderView(context, ignoreIsRead: true);
    // Read since, and left out of a list made while it was open.
    if (!mounted) return;
    unawaited(ref.read(downloadsByTitleProvider.notifier).reload());
  }

  void _deleteSelected(List<Chapter> chapters) {
    setState(_selected.clear);
    deleteDownloadsAndMeasure(context, chapters);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (:titles, :found) = ref.watch(downloadsByTitleProvider);
    final title = titles?.firstWhereOrNull((t) => t.manga.id == widget.mangaId);
    final chapters = title?.chapters ?? const <Chapter>[];
    final selected = [
      for (final c in chapters)
        if (_selected.contains(c.id)) c,
    ];
    final selecting = selected.isNotEmpty;
    final byNumber = ref.watch(
      chapterNumberDisplayProvider.select(
        (ids) => ids.contains(widget.mangaId),
      ),
    );
    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(_selected.clear);
      },
      child: Scaffold(
        appBar: selecting
            ? SelectionAppBar(
                count: selected.length,
                onClose: () => setState(_selected.clear),
                onAll: () => _select(chapters),
                onBetween: () => _select(
                  chapters.sublist(
                    chapters.indexOf(selected.first),
                    chapters.indexOf(selected.last),
                  ),
                ),
                onInvert: () => setState(() {
                  for (final c in chapters) {
                    _selected.remove(c.id) || _selected.add(c.id!);
                  }
                }),
              )
            : AppBar(title: Text(title?.manga.name ?? '')),
        bottomNavigationBar: BottomSelectBar(
          isVisible: selecting,
          actions: [
            ShioriBarAction(
              id: 'delete',
              icon: const Icon(Symbols.delete_rounded),
              label: l10n.delete,
              onPressed: () => _deleteSelected(selected),
            ),
          ],
        ),
        body: title == null
            ? ShioriEmptyState(
                mood: ShioriMood.asleep,
                title: l10n.no_downloads,
              )
            : ListView.builder(
                padding: pageBottomInsets(context),
                itemCount: chapters.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ShioriSectionHeader(
                          title:
                              '${countOfChapters(context.l10n, title.manga.itemType, chapters.length)}'
                              ' · ${downloadedSize(chapters, found)}',
                        ),
                        OffWhileSelecting(
                          selecting: selecting,
                          child: DeleteReadDownloads(
                            chapters: chapters,
                            found: found,
                          ),
                        ),
                        const Divider(),
                      ],
                    );
                  }
                  final chapter = chapters[index - 1];
                  final id = chapter.id!;
                  final read = chapter.isRead ?? false;
                  final picked = _selected.contains(id);
                  final missing = missingExtras(l10n, [chapter]);
                  return ShioriListRow(
                    key: ValueKey(id),
                    title: chapterDisplayName(
                      chapter,
                      title.manga,
                      l10n,
                      byNumber: byNumber,
                    ),
                    titleMaxLines: 2,
                    subtitle: [
                      downloadedSize([chapter], found),
                      if (read)
                        title.manga.itemType == ItemType.anime
                            ? l10n.watched_count
                            : l10n.read_count,
                    ].join(' · '),
                    detail: missing,
                    dimmed: read,
                    selected: picked,
                    onTap: () => selecting ? _toggle(id) : _open(chapter),
                    onLongPress: () => _toggle(id),
                    onSecondaryTap: () => _toggle(id),
                    trailing: selecting
                        ? picked
                              ? const Padding(
                                  padding: EdgeInsets.all(ShioriSpace.s12),
                                  child: Icon(
                                    Symbols.check_circle_rounded,
                                    fill: 1,
                                  ),
                                )
                              : null
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Why "Delete what is read" leaves it.
                              if (chapter.isBookmarked ?? false)
                                Icon(
                                  Symbols.bookmark_rounded,
                                  fill: 1,
                                  semanticLabel: l10n.bookmarked,
                                  color: context.shiori.color.accentInk,
                                ),
                              if (missing != null)
                                FetchMissingButton([chapter]),
                              IconButton(
                                tooltip: l10n.delete,
                                icon: const Icon(Symbols.delete_rounded),
                                onPressed: () => _deleteSelected([chapter]),
                              ),
                            ],
                          ),
                  );
                },
              ),
      ),
    );
  }
}
