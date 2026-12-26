import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/widgets/in_library_badge.dart';
import 'package:mangayomi/modules/widgets/entry_badge_chip.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/tracker_library/tracker_item_card.dart';
import 'package:mangayomi/modules/widgets/bottom_text_widget.dart';
import 'package:mangayomi/modules/widgets/text_lines_height.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';

class TrackerLibraryImageCard extends StatelessWidget {
  static const _width = 110.0;

  /// Where the screen's edge would fall between two covers, a little less, so
  /// that the next one shows and with it that the row goes on.
  static double widthOf(BuildContext context) {
    const gap = ShioriSpace.s12;
    final room = MediaQuery.sizeOf(context).width - ShioriSpace.s16 + gap;
    final shown = room / (_width + gap);
    final whole = shown.floor();
    return whole > 0 && shown - whole < 0.15
        ? room / (whole + 0.25) - gap
        : _width;
  }

  static double coverHeightOf(BuildContext context) =>
      widthOf(context) * 150 / 110;

  final TrackSearch track;
  final ItemType itemType;
  final Track? libraryTrack;

  /// In place of showing the entry.
  final VoidCallback? onTap;

  /// Held by the library, whether or not [libraryTrack] links to it.
  final bool inLibrary;

  const TrackerLibraryImageCard({
    super.key,
    required this.track,
    required this.itemType,
    this.libraryTrack,
    this.onTap,
    this.inLibrary = false,
  });

  /// How tall a card is whose title takes both of its lines.
  static double heightOf(BuildContext context) {
    final text = context.shiori.text;
    return coverHeightOf(context) +
        textLinesHeight(
          context,
          text.card.copyWith(fontSize: text.meta.fontSize),
          2,
        ) +
        ShioriSpace.s4;
  }

  @override
  Widget build(BuildContext context) {
    // A local entry is a series already on the device: it opens there, with
    // nothing to add.
    final isLocal = track.syncId == TrackerProviders.local.syncId;
    final width = widthOf(context);
    final hasData = !isLocal && (inLibrary || libraryTrack?.mangaId != null);
    return Stack(
      children: [
        SizedBox(
          width: width,
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(ShioriShape.cover),
                child: Stack(
                  children: [
                    ColoredBox(
                      color: context.shiori.color.ink2,
                      child: cachedNetworkImage(
                        imageUrl: toImgUrl(track.coverUrl ?? ""),
                        width: width,
                        height: coverHeightOf(context),
                        fit: BoxFit.cover,
                      ),
                    ),
                    // Already in the library: a light veil and a label, so
                    // the cover stays recognisable.
                    if (hasData)
                      const Positioned.fill(
                        child: ColoredBox(color: inLibraryVeil),
                      ),
                    Positioned(
                      top: ShioriSpace.s4,
                      left: ShioriSpace.s4,
                      right: ShioriSpace.s4,
                      child: Wrap(
                        alignment: hasData
                            ? WrapAlignment.spaceBetween
                            : WrapAlignment.end,
                        spacing: ShioriSpace.s4,
                        runSpacing: ShioriSpace.s4,
                        children: [
                          if (hasData) const InLibraryBadge(),
                          if (isLocal)
                            EntryBadgeChip(label: _progress(track))
                          else if (track.scoreLabel case final score?)
                            EntryBadgeChip(label: '★ $score'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              BottomTextWidget(
                fontSize: context.shiori.text.meta.fontSize,
                text: track.title!,
                isLoading: true,
                textColor: context.shiori.color.fg,
                isComfortableGrid: true,
                tight: true,
              ),
            ],
          ),
        ),
        // Above the cover so the focus highlight shows on a TV and
        // Enter opens it.
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(ShioriShape.cover),
              onTap:
                  onTap ??
                  () => isLocal
                      ? context.push(
                          '/manga-reader/detail',
                          extra: track.mediaId,
                        )
                      : _showCard(context, libraryTrack?.mangaId),
            ),
          ),
        ),
      ],
    );
  }

  void _showCard(BuildContext context, int? mangaId) {
    showTrackerItemSheet(
      context,
      track: track,
      itemType: itemType,
      mangaId: mangaId,
    );
  }
}

/// How far a local entry has got: the count read, over the total when known.
String _progress(TrackSearch track) {
  final read = track.lastChapterRead ?? 0;
  final total = track.totalChapter ?? 0;
  return total > 0 ? '$read/$total' : '$read';
}
