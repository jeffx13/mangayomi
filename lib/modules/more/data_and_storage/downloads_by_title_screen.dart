import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/library_removal.dart';

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/storage_usage.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/modules/widgets/selection_app_bar.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/router/router.dart' show createRoute;
import 'package:mangayomi/services/downloads_by_title.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/pinyin.dart';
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
int? _bytes(Iterable<Chapter> chapters, Map<int, List<FoundFile>> found) {
  if (chapters.any((c) => !found.containsKey(c.id))) return null;
  return downloadBytes([for (final c in chapters) found[c.id]!]);
}

String _size(Iterable<Chapter> chapters, Map<int, List<FoundFile>> found) =>
    _bytes(chapters, found)?.formattedFileSize() ?? '…';

/// What is downloaded here, as one row that leads to it; nothing while there
/// is none.
class DownloadsOnDevice extends ConsumerWidget {
  const DownloadsOnDevice({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:titles, :found) = ref.watch(downloadsByTitleProvider);
    final chapters = [for (final title in titles ?? const []) ...title.chapters]
        .cast<Chapter>();
    if (chapters.isEmpty) return const SizedBox.shrink();
    return ShioriSettingRow(
      icon: Symbols.folder_rounded,
      title: context.l10n.downloads_on_device(
        deviceWord(context),
        chapters.length,
        _size(chapters, found),
      ),
      arrow: true,
      onTap: () => context.push('/downloadsByTitle'),
    );
  }
}

/// [deleteDownloadsWithUndo], after which the size of what is left is read anew.
void _delete(BuildContext context, List<Chapter> chapters) {
  final container = ProviderScope.containerOf(context, listen: false);
  deleteDownloadsWithUndo(
    chapters,
    settled: () => container.invalidate(downloadsSizeProvider),
  );
}

/// "Delete what is read and watched", of [chapters]: how many and how much.
class _DeleteRead extends ConsumerWidget {
  const _DeleteRead({required this.chapters, required this.found});

  final List<Chapter> chapters;
  final Map<int, List<FoundFile>> found;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final read = chapters.where(isDoneWith).toList();
    return ShioriSettingRow(
      icon: Symbols.delete_sweep_rounded,
      title: l10n.delete_read_downloads,
      value: read.isEmpty
          ? l10n.n_downloads(0)
          : '${l10n.n_downloads(read.length)} · ${_size(read, found)}',
      arrow: false,
      destructive: read.isNotEmpty,
      enabled: read.isNotEmpty,
      onTap: () => _delete(context, read),
    );
  }
}

/// Every title with downloads, what each takes and all of them together.
class DownloadsByTitleScreen extends ConsumerStatefulWidget {
  const DownloadsByTitleScreen({super.key});

  @override
  ConsumerState<DownloadsByTitleScreen> createState() =>
      _DownloadsByTitleScreenState();
}

class _DownloadsByTitleScreenState
    extends ConsumerState<DownloadsByTitleScreen> {
  bool _byName = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (:titles, :found) = ref.watch(downloadsByTitleProvider);
    final sorted = [...?titles];
    int name(DownloadedTitle a, DownloadedTitle b) => compareNatural(
      nameToSortBy(a.manga.name ?? ''),
      nameToSortBy(b.manga.name ?? ''),
    );
    if (_byName) {
      sorted.sort(name);
    } else {
      final sizes = {
        for (final title in sorted)
          title.manga.id!: _bytes(title.chapters, found) ?? -1,
      };
      sorted.sort((a, b) {
        final larger = sizes[b.manga.id!]!.compareTo(sizes[a.manga.id!]!);
        return larger != 0 ? larger : name(a, b);
      });
    }
    final all = [for (final title in sorted) ...title.chapters];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.downloads_by_title),
        actions: [
          ShioriMenuButton(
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
        ],
      ),
      body: titles == null
          ? const Center(child: ShioriLoading())
          : sorted.isEmpty
          ? ShioriEmptyState(mood: ShioriMood.asleep, title: l10n.no_downloads)
          : ListView.builder(
              padding: pageBottomInsets(context),
              itemCount: sorted.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ShioriSectionHeader(
                        title:
                            '${l10n.n_downloads(all.length)} · '
                            '${_size(all, found)}',
                      ),
                      _DeleteRead(chapters: all, found: found),
                      const Divider(),
                    ],
                  );
                }
                final (:manga, :chapters) = sorted[index - 1];
                return ShioriListRow(
                  key: ValueKey(manga.id),
                  leading: ShioriThumbnail(
                    height: 64,
                    child: Image(
                      image: resolveCoverImage(manga, ref, line: true),
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                  title: manga.name ?? '',
                  titleMaxLines: 2,
                  subtitle:
                      '${countOfChapters(context.l10n, manga.itemType, chapters.length)} · '
                      '${_size(chapters, found)}',
                  onTap: () => Navigator.of(
                    context,
                  ).push(createRoute(page: DownloadedTitleScreen(manga.id!))),
                );
              },
            ),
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
    _delete(context, chapters);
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
                              ' · ${_size(chapters, found)}',
                        ),
                        OffWhileSelecting(
                          selecting: selecting,
                          child: _DeleteRead(chapters: chapters, found: found),
                        ),
                        const Divider(),
                      ],
                    );
                  }
                  final chapter = chapters[index - 1];
                  final id = chapter.id!;
                  final read = chapter.isRead ?? false;
                  final picked = _selected.contains(id);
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
                      _size([chapter], found),
                      if (read)
                        title.manga.itemType == ItemType.anime
                            ? l10n.watched_count
                            : l10n.read_count,
                    ].join(' · '),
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
                        : IconButton(
                            tooltip: l10n.delete,
                            icon: const Icon(Symbols.delete_rounded),
                            onPressed: () => _deleteSelected([chapter]),
                          ),
                  );
                },
              ),
      ),
    );
  }
}
