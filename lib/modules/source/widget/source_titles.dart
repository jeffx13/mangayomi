import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/source/widget/manga_home_image_card.dart';
import 'package:mangayomi/modules/widgets/gridview_widget.dart';
import 'package:mangayomi/modules/widgets/listview_widget.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// The titles of a source, as a grid or a list, with [footer] at their end.
class SourceTitles extends StatelessWidget {
  const SourceTitles({
    super.key,
    required this.source,
    required this.titles,
    required this.count,
    required this.known,
    required this.displayType,
    required this.controller,
    required this.autofocusFirst,
    required this.footer,
    this.found,
  });

  final Source source;
  final List<MManga> titles;
  final int count;

  /// The app's own row for the title at an index, where it has one.
  final Manga? Function(int index) known;
  final DisplayType displayType;
  final ScrollController controller;

  /// TV: whether the first cover takes the focus.
  final bool autofocusFirst;
  final Widget footer;

  /// The tracker's entry these were searched for, if they were.
  final TrackSearch? found;

  @override
  Widget build(BuildContext context) {
    final isComfortableGrid = displayType == DisplayType.comfortableGrid;
    return Padding(
      padding: const EdgeInsets.only(top: ShioriSpace.s12),
      child: Column(
        children: [
          Flexible(
            child: displayType == DisplayType.list
                ? SuperListViewWidget(
                    controller: controller,
                    itemCount: count + 1,
                    itemBuilder: (context, index) {
                      if (index == count) {
                        return footer;
                      }
                      return MangaHomeImageCardListTile(
                        itemType: source.itemType,
                        manga: titles[index],
                        source: source,
                        libraryManga: known(index),
                        found: found,
                      );
                    },
                  )
                : Consumer(
                    builder: (context, ref, child) {
                      final gridSize = ref.watch(
                        libraryGridSizeStateProvider(itemType: source.itemType),
                      );

                      return GridViewWidget(
                        gridSize: gridSize,
                        controller: controller,
                        itemCount: count + 1,
                        childAspectRatio: isComfortableGrid ? 0.642 : 0.69,
                        itemBuilder: (context, index) {
                          if (index == count) {
                            return footer;
                          }
                          return MangaHomeImageCard(
                            autofocus: isTv && index == 0 && autofocusFirst,
                            itemType: source.itemType,
                            manga: titles[index],
                            source: source,
                            isComfortableGrid: isComfortableGrid,
                            libraryManga: known(index),
                            found: found,
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// What follows the last title: a way to the next page, its wait or why it
/// failed.
class SourceListFooter extends StatelessWidget {
  const SourceListFooter({
    super.key,
    required this.error,
    required this.hasMore,
    required this.loading,
    required this.onLoadMore,
  });

  final Object? error;
  final bool hasMore;
  final bool loading;
  final Future<void> Function() onLoadMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (error case final error?) {
      final tokens = context.shiori;
      final check = checkOf(error);
      final advice = check == null
          ? sourceProblem(error).advice(l10n)
          : l10n.site_check_title(siteOf(check));
      return AfterSiteCheck(
        url: check,
        again: onLoadMore,
        says: true,
        child: Padding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          child: Column(
            spacing: ShioriSpace.s8,
            children: [
              if (advice != null)
                Text(
                  advice,
                  textAlign: TextAlign.center,
                  style: tokens.text.body,
                ),
              Text(
                check == null ? failureInWords(error) : l10n.site_check_advice,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
              ),
              if (check == null)
                ShioriButton.secondary(
                  label: l10n.retry,
                  icon: Symbols.refresh_rounded,
                  onPressed: onLoadMore,
                )
              else
                ShioriButton.secondary(
                  label: l10n.site_check_open,
                  onPressed: () => unawaited(siteChecks.open(check)),
                ),
            ],
          ),
        ),
      );
    }
    return !hasMore
        ? Container()
        : loading
        ? const Center(
            child: SizedBox(
              height: 100,
              width: 200,
              child: Center(child: ShioriLoading.inline()),
            ),
          )
        : Padding(
            padding: const EdgeInsets.all(ShioriSpace.s16),
            child: Center(
              child: ShioriButton.secondary(
                label: l10n.load_more,
                icon: Symbols.expand_more_rounded,
                onPressed: () => unawaited(onLoadMore()),
              ),
            ),
          );
  }
}
