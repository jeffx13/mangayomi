import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/activity/activity_part.dart';
import 'package:mangayomi/modules/more/widgets/downloaded_only_widget.dart';
import 'package:mangayomi/modules/more/widgets/incognito_mode_widget.dart';
import 'package:mangayomi/modules/more/widgets/list_tile_widget.dart';
import 'package:mangayomi/modules/more/vocabulary/review.dart';
import 'package:mangayomi/modules/more/vocabulary/vocabulary_screen.dart'
    show vocabularyProvider;
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/modules/more/statistics/statistics_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/utils/item_type_filters.dart';
import 'package:mangayomi/router/router.dart';

class MoreScreen extends ConsumerStatefulWidget {
  const MoreScreen({super.key});

  @override
  ConsumerState<MoreScreen> createState() => MoreScreenState();
}

class MoreScreenState extends ConsumerState<MoreScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    final hiddenItems = ref.watch(hideItemsStateProvider);
    // The tab stays mounted, so it counts again on each return.
    ref.listen<String?>(routerCurrentLocationStateProvider, (_, location) {
      if (location != '/more') return;
      ref.invalidate(readingSummaryProvider);
      // A new day brings words due with no row changed.
      setState(() {});
    });
    final wordsDue = reviewQueue(
      ref.watch(vocabularyProvider).value ?? const [],
      DateTime.now(),
    ).waiting.length;
    return Scaffold(
      // Pinned: the list would scroll under the clock.
      appBar: AppBar(
        centerTitle: false,
        backgroundColor: Colors.transparent,
        title: Text(
          l10n.more,
          style: context.shiori.text.screenTitle.copyWith(
            color: context.shiori.color.fg,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: pageInsets(context),
        child: Column(
          children: [
            const SizedBox(height: ShioriSpace.s4),
            const _ReadingSummary(),
            ShioriSettingsGroup(
              title: l10n.group_modes,
              children: const [DownloadedOnlyWidget(), IncognitoModeWidget()],
            ),
            ShioriSettingsGroup(
              title: l10n.library,
              children: [
                // A tab removed from the bar stays reachable from here.
                if (hiddenItems.contains("/updates"))
                  ListTileWidget(
                    onTap: () => context.push('/updates'),
                    icon: Symbols.new_releases_rounded,
                    title: l10n.updates,
                  ),
                if (hiddenItems.contains("/history"))
                  ListTileWidget(
                    onTap: () => context.push('/history'),
                    icon: Symbols.history_rounded,
                    title: l10n.history,
                  ),
                if (hiddenItems.contains("/trackerLibrary"))
                  ListTileWidget(
                    onTap: () => context.push('/trackerLibrary'),
                    icon: Symbols.account_tree_rounded,
                    title: l10n.tracking,
                  ),
                // A TV has no download buttons, so its queue would stay empty.
                if (!isTv)
                  ListTileWidget(
                    onTap: () => context.push('/downloadQueue'),
                    icon: Symbols.download_rounded,
                    title: l10n.download_queue,
                  ),
                ListTileWidget(
                  onTap: () => context.push('/categories', extra: (false, 0)),
                  icon: Symbols.label_rounded,
                  title: l10n.categories,
                ),
                ListTileWidget(
                  onTap: () => context.push('/statistics'),
                  icon: Symbols.query_stats_rounded,
                  title: l10n.statistics,
                ),
                ListTileWidget(
                  onTap: () => context.push('/vocabulary'),
                  icon: Symbols.dictionary_rounded,
                  title: l10n.vocabulary,
                  // A TV's row with something at its end loses its lit band.
                  subtitle: isTv && wordsDue > 0
                      ? l10n.vocabulary_review_today(wordsDue)
                      : null,
                  trailing: !isTv && wordsDue > 0
                      ? ShioriBadge(wordsDue)
                      : null,
                ),
                ListTileWidget(
                  onTap: () => context.push(ActivityPart.upcoming.route),
                  icon: Symbols.calendar_month_rounded,
                  title: l10n.upcoming,
                ),
                // A TV's title page lacks the menu that has it; TV is anime first.
                if (isTv)
                  ListTileWidget(
                    onTap: () => context.push(
                      '/massMigration',
                      extra: (ItemType.anime, null),
                    ),
                    icon: Symbols.swap_horiz_rounded,
                    title: l10n.mass_migration_title,
                  ),
              ],
            ),
            ShioriSettingsGroup(
              title: l10n.group_app,
              children: [
                ListTileWidget(
                  onTap: () => context.push('/settings'),
                  icon: Symbols.settings_rounded,
                  title: l10n.settings,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Counted in the database, never by loading rows.
final readingSummaryProvider =
    FutureProvider.autoDispose<
      ({int series, int read, int watched, int seconds})
    >((ref) async {
      final types = ref.watch(animeOnlyTvModeProvider)
          ? const [ItemType.anime]
          : visibleItemTypes(ref.watch(hideItemsStateProvider));
      var series = 0, read = 0, watched = 0, seconds = 0;
      for (final type in types) {
        series += await mangaRepository.countFavoritesByItemType(type);
        final done = await chapterRepository.countReadByFavoriteItemType(type);
        type == ItemType.anime ? watched += done : read += done;
        seconds += await readingSeconds(type);
      }
      return (series: series, read: read, watched: watched, seconds: seconds);
    });

class _ReadingSummary extends ConsumerWidget {
  const _ReadingSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(readingSummaryProvider);
    final (:series, :read, :watched, :seconds) =
        summary.value ?? (series: 0, read: 0, watched: 0, seconds: 0);
    final l10n = context.l10n;
    final tokens = context.shiori;
    final (doneLabel, timeLabel) = watched == 0
        ? (l10n.chapters_read, l10n.reading_time)
        : read == 0
        ? (l10n.watched_count, l10n.watching_time)
        : (l10n.read_or_seen, l10n.time_spent);
    final stats = [
      ('$series', l10n.series),
      ('${read + watched}', doneLabel),
      (durationText(l10n, seconds), timeLabel),
    ];
    // Its room is kept while it counts, or the list below would jump.
    return Visibility(
      visible: summary.hasValue,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ShioriSpace.s16,
          0,
          ShioriSpace.s16,
          ShioriSpace.s8,
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ShioriSpace.s8,
            children: [
              for (final (value, label) in stats)
                Expanded(
                  child: Material(
                    color: tokens.color.ink2,
                    borderRadius: BorderRadius.circular(ShioriShape.card),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('/statistics'),
                      child: Padding(
                        padding: const EdgeInsets.all(ShioriSpace.s12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              value,
                              style: tokens.text.seriesTitle.copyWith(
                                color: tokens.color.fg,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            Text(
                              label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.caption,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
