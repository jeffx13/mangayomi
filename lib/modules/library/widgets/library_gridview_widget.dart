import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/continue_reader_button.dart';
import 'package:mangayomi/modules/library/widgets/library_grid_layout.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';
import 'package:mangayomi/modules/widgets/bottom_text_widget.dart';
import 'package:mangayomi/modules/widgets/cover_hero.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/modules/widgets/text_lines_height.dart';
import 'package:shiori/shiori.dart';

class LibraryGridViewWidget extends ConsumerWidget {
  final bool isCoverOnlyGrid;
  final bool isComfortableGrid;
  final Set<int> mangaIdsList;
  final List<Manga> entriesManga;
  final bool language;
  final bool sourceBadge;
  final bool downloadedChapter;
  final bool continueReaderBtn;
  final bool localSource;
  final ItemType itemType;
  final Settings settings;
  const LibraryGridViewWidget({
    super.key,
    required this.entriesManga,
    required this.isCoverOnlyGrid,
    this.isComfortableGrid = false,
    required this.language,
    this.sourceBadge = false,
    required this.downloadedChapter,
    required this.continueReaderBtn,
    required this.mangaIdsList,
    required this.localSource,
    required this.itemType,
    required this.settings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gridSize = ref.watch(
      libraryGridSizeStateProvider(itemType: itemType),
    );
    return libraryGrid(
      context,
      gridSize: gridSize,
      comfortable: isComfortableGrid,
      itemCount: entriesManga.length,
      itemBuilder: (context, index) {
        final entry = entriesManga[index];
        return Consumer(
          builder: (context, ref, child) {
            return CoverViewWidget(
              // On a TV the first cover takes the focus, not the app bar.
              autofocus: isTv && index == 0,
              tight: !isTv,
              heroTag: entry.id == null ? null : coverHeroTag(entry.id!),
              // The compact grid draws the title inside the cover.
              label: isCoverOnlyGrid ? entry.name : null,
              isLongPressed: mangaIdsList.contains(entry.id),
              isComfortableGrid: isComfortableGrid,
              bottomTextWidget: BottomTextWidget(
                maxLines: isTv ? 1 : 2,
                text: entry.name!,
                isComfortableGrid: isComfortableGrid,
                tight: !isTv,
              ),
              image: resolveCoverImage(entry, ref),
              onTap: () => onTapEntry(
                isLongPressed: ref.read(isLongPressedStateProvider),
                ref: ref,
                context: context,
                entry: entry,
              ),
              onLongPress: () => handleLongOrSecondaryTap(
                ref.read(isLongPressedStateProvider),
                ref,
                entry,
              ),
              onSecondaryTap: () => handleLongOrSecondaryTap(
                ref.read(isLongPressedStateProvider),
                ref,
                entry,
              ),
              children: [
                Stack(
                  children: [
                    PositionedDirectional(
                      top: ShioriSpace.s4,
                      start: ShioriSpace.s4,
                      // Bounded, so the chips wrap in a narrow tile.
                      end: ShioriSpace.s4,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          LibraryBadgeWidget(
                            entry: entry,
                            showLocal: localSource,
                            showDownloaded: downloadedChapter,
                            settings: settings,
                          ),
                          if (sourceBadge && (entry.source ?? '').isNotEmpty)
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 96),
                              child: EntryBadgeChip(label: entry.source!),
                            ),
                        ],
                      ),
                    ),

                    if (language && (entry.lang?.isNotEmpty ?? false))
                      PositionedDirectional(
                        top: ShioriSpace.s4,
                        end: ShioriSpace.s4,
                        child: EntryBadgeChip(label: entry.lang!.toUpperCase()),
                      ),
                  ],
                ),

                if (!isComfortableGrid && !isCoverOnlyGrid)
                  BottomTextWidget(
                    text: entry.name!,
                    tight: !isTv,
                    // Leave room for the Continue button, where there is one.
                    endInset:
                        continueReaderBtn &&
                            entry.unreadChaptersCount(settings) > 0
                        ? 40
                        : 0,
                  ),

                // A 44-point tap area around the 32-point button.
                if (continueReaderBtn)
                  PositionedDirectional(
                    bottom: 2,
                    end: 2,
                    child: ContinueReaderButton(
                      entry: entry,
                      settings: settings,
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// A television keeps a layout of its own.
Widget libraryGrid(
  BuildContext context, {
  required int? gridSize,
  required bool comfortable,
  required int itemCount,
  required NullableIndexedWidgetBuilder itemBuilder,
}) {
  final SliverGridDelegate delegate;
  if (isTv) {
    final aspect = comfortable ? 0.642 : 0.69;
    delegate = gridSize == null || gridSize == 0
        ? SliverGridDelegateWithMaxCrossAxisExtent(
            childAspectRatio: aspect,
            maxCrossAxisExtent: 150,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          )
        : SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: gridSize,
            childAspectRatio: aspect,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          );
  } else {
    // The name under a cover: two lines between two gaps.
    final below = comfortable
        ? textLinesHeight(
                context,
                context.shiori.text.card.copyWith(
                  fontSize: BottomTextWidget.nameSize,
                ),
                2,
              ) +
              ShioriSpace.s8
        : 0.0;
    delegate = LibraryGridDelegate(columns: gridSize, below: below);
  }
  return SliverPadding(
    padding: isTv
        ? const EdgeInsets.all(ShioriSpace.s12)
        : const EdgeInsets.fromLTRB(
            ShioriSpace.s16,
            ShioriSpace.s12,
            ShioriSpace.s16,
            0,
          ),
    sliver: SliverGrid.builder(
      gridDelegate: delegate,
      itemCount: itemCount,
      itemBuilder: itemBuilder,
    ),
  );
}
