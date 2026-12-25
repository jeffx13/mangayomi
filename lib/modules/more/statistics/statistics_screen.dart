import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/more/statistics/statistics_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/utils/item_type_filters.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';

class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late final List<ItemType> _visibleTabTypes;

  @override
  void initState() {
    super.initState();
    // Not visibleItemTypes: a hidden Anime library would leave a TV no tabs.
    _visibleTabTypes = ref.read(animeOnlyTvModeProvider)
        ? const [ItemType.anime]
        : visibleItemTypes(ref.read(hideItemsStateProvider));
    // The media last read or watched, as the calendar opens on.
    final last = historyRepository.getLatestHistory()?.itemType;
    _tabController = TabController(
      length: _visibleTabTypes.length,
      initialIndex: max(0, _visibleTabTypes.indexWhere((t) => t == last)),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_visibleTabTypes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.statistics)),
        body: ShioriEmptyState(
          mood: ShioriMood.smiling,
          title: context.l10n.no_result,
          compact: true,
        ),
      );
    }
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.statistics),
        bottom: _visibleTabTypes.length < 2
            ? null
            : ShioriTabBar(
                controller: _tabController,
                tabs: _visibleTabTypes.map((type) {
                  return Tab(text: type.localized(l10n));
                }).toList(),
              ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _visibleTabTypes.map((type) {
          // A Builder defers each tab's queries until the tab is shown.
          return Builder(builder: (_) => _buildStatisticsTab(itemType: type));
        }).toList(),
      ),
    );
  }

  Widget _buildStatisticsTab({required ItemType itemType}) {
    final l10n = context.l10n;
    final isAnime = itemType == ItemType.anime;
    final provider = getStatisticsProvider(itemType: itemType);
    return ref
        .watch(provider)
        .when(
          loading: () => ShioriLoadingRegion(
            label: l10n.loading,
            child: ListView(
              physics: const NeverScrollableScrollPhysics(),
              children: [for (var i = 0; i < 6; i++) const ShioriSkeletonRow()],
            ),
          ),
          error: (err, stack) =>
              ErrorState(detail: err, onRetry: () => ref.invalidate(provider)),
          data: (stats) => SingleChildScrollView(
            padding:
                const EdgeInsets.all(ShioriSpace.s16) +
                pageBottomInsets(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionHeader(l10n.entries),
                _buildEntriesCard(stats),
                const SizedBox(height: ShioriSpace.s12),
                _buildSectionHeader(isAnime ? l10n.episodes : l10n.chapters),
                _buildChaptersCard(stats, isAnime: isAnime),
                const SizedBox(height: ShioriSpace.s12),
                _buildSectionHeader(
                  isAnime ? l10n.watching_time : l10n.reading_time,
                ),
                _buildTrackingTimeCard(stats, isAnime: isAnime),
              ],
            ),
          ),
        );
  }

  Widget _buildSectionHeader(String title) {
    return ShioriSectionHeader(
      title: title,
      overline: true,
      padding: const EdgeInsets.only(
        top: ShioriSpace.s16,
        bottom: ShioriSpace.s8,
      ),
    );
  }

  Widget _buildEntriesCard(StatisticsData stats) {
    final l10n = context.l10n;
    final share = stats.totalItems > 0
        ? stats.completedItems / stats.totalItems * 100
        : 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(ShioriSpace.s8),
        child: _figures([
          _buildStatisticColumn(
            value: "${stats.totalItems}",
            label: l10n.in_library,
            icon: Symbols.collections_bookmark_rounded,
          ),
          _buildStatisticColumn(
            value: "${stats.completedItems}",
            label: l10n.completed,
            icon: Symbols.local_library_rounded,
          ),
          _buildStatisticColumn(
            value: "${share.round()}%",
            label: l10n.completion_rate,
            icon: Symbols.percent_rounded,
          ),
        ]),
      ),
    );
  }

  Widget _buildChaptersCard(StatisticsData stats, {required bool isAnime}) {
    final l10n = context.l10n;
    final total = stats.totalChapters;
    final read = stats.readChapters;
    final perTitle = stats.totalItems > 0 ? total / stats.totalItems : 0;
    final readShare = total > 0 ? read / total * 100 : 0;
    return Card(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(ShioriSpace.s8),
            child: _figures([
              _buildStatisticColumn(
                value: "$total",
                label: l10n.total,
                icon: Symbols.format_list_numbered_rounded,
              ),
              _buildStatisticColumn(
                value: "$read",
                // The past, not the button's "Read".
                label: isAnime ? l10n.watched_count : l10n.read_count,
                icon: Symbols.done_all_rounded,
              ),
              _buildStatisticColumn(
                value: "${total - read}",
                label: isAnime ? l10n.unwatched : l10n.unread,
                icon: Symbols.pending_rounded,
              ),
              _buildStatisticColumn(
                value: "${stats.downloadedItems}",
                label: l10n.downloaded,
                icon: Symbols.download_done_rounded,
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s16,
              0,
              ShioriSpace.s16,
              ShioriSpace.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ShioriSpace.s12,
              children: [
                _line(l10n.mean_per_title, perTitle.toStringAsFixed(1)),
                _line(
                  isAnime ? l10n.watched_percentage : l10n.read_percentage,
                  "${readShare.round()}%",
                ),
                ShioriProgressBar(value: readShare / 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The figures side by side, or two to a line under larger text, where
  /// their labels would break inside a word.
  Widget _figures(List<Widget> columns) {
    final perLine = MediaQuery.textScalerOf(context).scale(1) > 1.3
        ? 2
        : columns.length;
    return Column(
      children: [
        for (var i = 0; i < columns.length; i += perLine)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: columns.skip(i).take(perLine).toList(),
          ),
      ],
    );
  }

  Widget _buildStatisticColumn({
    required String value,
    required String label,
    required IconData icon,
  }) {
    final tokens = context.shiori;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s12),
        child: Column(
          spacing: ShioriSpace.s4,
          children: [
            Icon(icon, size: tokens.scaled(18), color: tokens.color.fgMuted),
            Text(
              value,
              style: tokens.text.seriesTitle.copyWith(
                color: tokens.color.fg,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            WholeText(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: tokens.caption,
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    final tokens = context.shiori;
    return Row(
      spacing: ShioriSpace.s12,
      children: [
        Expanded(
          child: Text(
            label,
            style: tokens.text.row.copyWith(color: tokens.color.fg),
          ),
        ),
        Text(
          value,
          style: tokens.text.row.copyWith(
            color: tokens.color.fg,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  Widget _buildTrackingTimeCard(StatisticsData stats, {required bool isAnime}) {
    final l10n = context.l10n;
    final averagePerTitle = stats.totalItems > 0
        ? (stats.libraryReadingTimeSeconds / stats.totalItems).round()
        : 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(ShioriSpace.s8),
        child: _figures([
          _buildStatisticColumn(
            value: durationText(l10n, stats.totalReadingTimeSeconds),
            label: l10n.total,
            icon: isAnime
                ? Symbols.play_circle_rounded
                : Symbols.auto_stories_rounded,
          ),
          _buildStatisticColumn(
            value: durationText(l10n, averagePerTitle),
            label: l10n.mean_per_title,
            icon: Symbols.timer_rounded,
          ),
        ]),
      ),
    );
  }
}
