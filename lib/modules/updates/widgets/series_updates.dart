import 'package:mangayomi/modules/widgets/cover_hero.dart';
import 'package:mangayomi/modules/updates/widgets/update_menu.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/updates/widgets/update_chapter_list_tile_widget.dart';
import 'package:mangayomi/modules/widgets/deferred_cover_image.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/modules/widgets/tv_row_button.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

class SeriesDayUpdates {
  SeriesDayUpdates({
    required this.mangaId,
    required this.day,
    required this.updates,
  });

  final int mangaId;

  final String day;

  /// Newest first.
  final List<Update> updates;

  /// When the newest of them arrived, for ordering within the day.
  String get latest => updates.first.date ?? '';
}

List<SeriesDayUpdates> groupUpdatesBySeries(
  List<Update> updates, {
  required int? Function(Update) mangaIdOf,
  required String Function(Update) dayOf,
}) {
  final groups = <(int, String), List<Update>>{};
  for (final u in updates) {
    final mangaId = mangaIdOf(u);
    if (mangaId == null) continue;
    (groups[(mangaId, dayOf(u))] ??= []).add(u);
  }
  int when(Update u) => int.tryParse(u.date ?? '') ?? 0;
  // One refresh dates all it finds alike, and stores them in story order.
  int newestFirst(Update a, Update b) {
    final byDate = when(b).compareTo(when(a));
    return byDate != 0 ? byDate : (b.id ?? 0).compareTo(a.id ?? 0);
  }

  return [
    for (final MapEntry(key: (mangaId, day), value: list) in groups.entries)
      SeriesDayUpdates(
        mangaId: mangaId,
        day: day,
        updates: list..sort(newestFirst),
      ),
  ];
}

List<Chapter> inReadingOrder(Manga manga, Iterable<Chapter> chapters) {
  final places = {
    for (final (i, c) in manga.chaptersInOrder().indexed) c.id: i,
  };
  return chapters.sortedBy<num>((c) => places[c.id] ?? places.length);
}

class SeriesUpdatesTile extends ConsumerStatefulWidget {
  const SeriesUpdatesTile({
    super.key,
    required this.manga,
    required this.chapters,
    required this.opens,
    this.picks,
  });

  final Manga manga;

  /// Newest first.
  final List<Chapter> chapters;

  final Chapter opens;

  /// Null on a television, where a held line opens its menu.
  final UpdatePicks? picks;

  @override
  ConsumerState<SeriesUpdatesTile> createState() => _SeriesUpdatesTileState();
}

class _SeriesUpdatesTileState extends ConsumerState<SeriesUpdatesTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final manga = widget.manga;
    final chapters = widget.chapters;
    final opens = widget.opens;
    final height = context.shiori.density.rowHeight - ShioriSpace.s8;
    final unread = chapters.any((c) => !(c.isRead ?? false));
    void read() => (opens..manga.value = manga).pushToReaderView(
      context,
      ignoreIsRead: true,
    );
    void menu() => showUpdateMenu(context, manga, chapters);
    final picks = widget.picks;
    final picking = picks?.on ?? false;
    final ids = [for (final c in chapters) c.id!];
    final picked = picking && picks!.picked.containsAll(ids);
    void pick() => picks?.toggle(ids);
    final image = resolveCoverImage(manga, ref, line: true);
    ShioriListRow row({
      VoidCallback? onTap,
      VoidCallback? onHold,
      VoidCallback? onCover,
    }) => ShioriListRow(
      leading: CoverFlight(
        mangaId: manga.id,
        image: image,
        builder: (context, fly, leaving) => ShioriThumbnail(
          height: height,
          semanticLabel: onCover == null ? null : manga.name,
          onTap: onCover == null
              ? null
              : () {
                  leaving();
                  onCover();
                },
          child: fly(
            DeferredCoverImage(
              width: height * coverAspect,
              height: height,
              builder: (context) => RetriedCover(image),
            ),
          ),
        ),
      ),
      title: manga.name!,
      subtitle: [
        l10n.n_new(chapters.length),
        if (!(opens.isRead ?? false))
          l10n.next_named(nameOfChapter(opens, manga, l10n))
        else
          nameOfChapter(chapters.first, manga, l10n),
      ].join(' · '),
      dimmed: !unread,
      selected: picked,
      onTap: onTap,
      onLongPress: onHold,
      onSecondaryTap: onHold,
    );
    final arrow = Semantics(
      expanded: _open,
      child: IconButton(
        tooltip: _open
            ? material.expandedIconTapHint
            : material.collapsedIconTapHint,
        onPressed: () => setState(() => _open = !_open),
        icon: AnimatedRotation(
          turns: _open ? 0.5 : 0,
          duration: ShioriMotion.of(context, ShioriMotion.fast),
          child: const Icon(Symbols.expand_more_rounded),
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isTv)
          TvListRow(
            children: [
              Expanded(
                child: TvRowButton(
                  onTap: read,
                  onLongPress: menu,
                  child: row(),
                ),
              ),
              arrow,
            ],
          )
        else
          ColoredBox(
            color: picked ? context.shiori.color.chosen : Colors.transparent,
            child: Row(
              children: [
                Expanded(
                  child: row(
                    onTap: picking ? pick : read,
                    onHold: pick,
                    onCover: picking
                        ? null
                        : () => context.push(
                            '/manga-reader/detail',
                            extra: manga.id,
                          ),
                  ),
                ),
                if (picking) PickMark(picked: picked),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: ShioriSpace.s8,
                  ),
                  child: arrow,
                ),
              ],
            ),
          ),
        AnimatedSize(
          duration: ShioriMotion.of(context, ShioriMotion.standard),
          curve: ShioriMotion.standardCurve,
          alignment: Alignment.topCenter,
          child: _open
              ? Column(
                  children: [
                    for (final chapter in inReadingOrder(manga, chapters))
                      UpdateChapterListTileWidget(
                        chapter: chapter,
                        manga: manga,
                        underTitle: true,
                        picks: picks,
                      ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
