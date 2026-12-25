import 'dart:async';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_service.dart';
import 'package:mangayomi/modules/title/add_to_library.dart';
import 'package:mangayomi/modules/title/mark_read_offer.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/modules/widgets/global_search_result_card.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/source_code_errors.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// With a [trackSearch] it adds the title and links that entry instead.
class MigrationResultCard extends ConsumerStatefulWidget {
  final Manga oldManga;
  final MManga manga;
  final Source source;
  final TrackSearch? trackSearch;
  final bool autofocus;

  static const _cover = Size(110, 150);
  // Outside the scale, so the focused cover grows into it.
  static const _around = EdgeInsets.all(ShioriSpace.s8);

  static Size roomFor(BuildContext context) =>
      GlobalSearchResultCard.roomFor(context, _cover, _around);

  const MigrationResultCard({
    super.key,
    required this.oldManga,
    required this.manga,
    required this.source,
    this.trackSearch,
    this.autofocus = false,
  });

  @override
  ConsumerState<MigrationResultCard> createState() =>
      _MigrationResultCardState();
}

class _MigrationResultCardState extends ConsumerState<MigrationResultCard> {
  /// True from the first tap on a dialog's confirm button until its work ends.
  final _busy = ValueNotifier(false);

  @override
  void dispose() {
    _busy.dispose();
    super.dispose();
  }

  /// A failure leaves the dialog open to try again.
  Future<void> _guarded(Future<void> Function() work) async {
    if (_busy.value) return;
    _busy.value = true;
    try {
      await work();
    } catch (e, s) {
      toastError(e, stack: s, source: 'migrate');
    } finally {
      if (mounted) _busy.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return GlobalSearchResultCard(
      manga: widget.manga,
      source: widget.source,
      autofocus: widget.autofocus,
      width: MigrationResultCard._cover.width,
      height: MigrationResultCard._cover.height,
      padding: MigrationResultCard._around,
      onActivate: () => _showMigrateDialog(context, l10n),
    );
  }

  /// Opens before the chapters load, or a slow source looks like a dead tap.
  void _showMigrateDialog(BuildContext context, AppLocalizations l10n) {
    final detail = getDetailProvider(
      url: widget.manga.link!,
      source: widget.source,
    );
    final losesDownloads =
        widget.trackSearch == null && hasDownloadsToLose(widget.oldManga);
    showDialog(
      context: context,
      builder: (ctx) => Consumer(
        builder: (context, ref, child) {
          final preview = ref.watch(detail);
          ref.listen(detail, (_, next) {
            if (next case AsyncError(:final error, :final stackTrace)) {
              SourceCodeErrors.report(
                widget.source,
                'Detail',
                error,
                stackTrace,
              );
            }
          });
          return ShioriDialog(
            title: widget.trackSearch == null
                ? l10n.migrate_confirm
                : l10n.track_library_add_confirm,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: ShioriSpace.s12,
              children: [
                if (losesDownloads) Text(l10n.migrate_deletes_downloads(1)),
                if (widget.trackSearch == null)
                  if (preview case AsyncData(value: final preview))
                    Text(_compared(ctx, preview), style: ctx.shiori.caption),
                switch (preview) {
                  AsyncData(value: final preview) => _chapterList(ctx, preview),
                  AsyncError(:final error) => ErrorState(
                    compact: true,
                    detail: error,
                    onRetry: () => ref.invalidate(detail),
                  ),
                  _ => const SizedBox(
                    height: 120,
                    child: Center(child: ShioriLoading.inline()),
                  ),
                },
              ],
            ),
            actions: [
              ShioriButton.quiet(
                label: l10n.cancel,
                onPressed: () => Navigator.pop(ctx),
              ),
              ValueListenableBuilder(
                valueListenable: _busy,
                builder: (_, busy, _) => ShioriButton(
                  label: widget.trackSearch == null ? l10n.migrate : l10n.add,
                  onPressed: busy
                      ? null
                      : switch (preview) {
                          AsyncData(value: final preview)
                              when widget.trackSearch != null ||
                                  (preview.chapters?.isNotEmpty ?? false) =>
                            widget.trackSearch == null
                                ? () => _guarded(() async {
                                    await _migrateManga(preview);
                                    if (ctx.mounted) {
                                      Navigator.pop(ctx);
                                      Navigator.pop(ctx);
                                    }
                                  })
                                : () => _guarded(() => _addTrackManga(ctx)),
                          _ => null,
                        },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _compared(BuildContext ctx, MManga preview) {
    final l10n = l10nLocalizations(ctx)!;
    final theirs = preview.chapters ?? const [];
    final fetched = fetchedDates(theirs.map((c) => c.dateUpload));
    final dates = [
      for (final chapter in theirs)
        if (!fetched.contains(chapter.dateUpload))
          ?int.tryParse(chapter.dateUpload ?? ''),
    ];
    final count = countOfChapters(
      l10n,
      widget.oldManga.itemType,
      theirs.length,
    );
    final mine = widget.oldManga.chaptersInOrder();
    final readTo = mine.lastIndexWhere((c) => c.isRead ?? false) + 1;
    return [
      dates.isEmpty
          ? l10n.migrate_theirs(count)
          : l10n.migrate_theirs_newest(
              count,
              dateFormat('${dates.max}', ref: ref, context: ctx),
            ),
      readTo == 0
          ? l10n.migrate_yours(mine.length)
          : l10n.migrate_yours_read(mine.length, readTo),
    ].join(' ');
  }

  Widget _chapterList(BuildContext ctx, MManga preview) {
    final l10n = l10nLocalizations(ctx)!;
    if (preview.chapters == null) {
      return Text(countOfChapters(l10n, widget.oldManga.itemType, 0));
    }
    final fetched = fetchedDates(preview.chapters!.map((c) => c.dateUpload));
    return SizedBox(
      height: ctx.height(0.5),
      width: ctx.width(1),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(0),
            sliver: SuperSliverList.builder(
              itemCount: preview.chapters!.length,
              itemBuilder: (context, index) {
                final chapter = preview.chapters![index];
                final date =
                    (chapter.dateUpload?.isNotEmpty ?? false) &&
                        !fetched.contains(chapter.dateUpload)
                    ? dateFormat(
                        chapter.dateUpload!,
                        ref: ref,
                        context: context,
                      )
                    : '';
                return ShioriListRow(
                  title: chapter.name!,
                  subtitle: [
                    if (date.isNotEmpty) date,
                    if (chapter.scanlator?.isNotEmpty ?? false)
                      chapter.scanlator!,
                  ].join(' · '),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addTrackManga(BuildContext dialog) async {
    final found = widget.manga;
    final track = widget.trackSearch!;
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
        source: widget.source.name,
        lang: widget.source.lang,
        itemType: widget.oldManga.itemType,
        sourceId: widget.source.id,
      ),
      lang: widget.source.lang,
    );
    final trackers = ref.read(trackerLinksProvider)..found(manga.id!, track);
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

  Future<void> _migrateManga(MManga preview) async {
    await migrateLibraryItem(
      ref: ref,
      oldManga: widget.oldManga,
      selectedManga: widget.manga,
      preview: preview,
      destinationSource: widget.source,
    );
  }
}
