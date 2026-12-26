import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/sync_state.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/activity/activity_part.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/more/data_and_storage/downloads_by_title_screen.dart';
import 'package:mangayomi/modules/more/statistics/statistics_provider.dart';
import 'package:mangayomi/modules/more/vocabulary/review.dart';
import 'package:mangayomi/modules/more/vocabulary/vocabulary_screen.dart'
    show vocabularyProvider;
import 'package:mangayomi/modules/more/widgets/incognito.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/modules/upcoming/upcoming_provider.dart';
import 'package:mangayomi/modules/widgets/tv_row_button.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/downloaded_only_state_provider.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/providers/today_provider.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/sync_preference_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/utils/item_type_filters.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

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
    final linked = [
      for (final account in ref.watch(_accountsProvider).value ?? const [])
        if (account != TrackerProviders.local.syncId)
          account == TrackerProviders.myAnimeList.syncId
              ? TrackerProviders.myAnimeList.name
              : trackInfos(account).$2,
    ];
    final categories = ref.watch(_categoryCountProvider).value;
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
            const _Modes(),
            const SizedBox(height: ShioriSpace.s8),
            // A TV has no download buttons, so its queue would stay empty.
            if (!isTv) const _DownloadsRow(),
            const _UpcomingRow(),
            _Row(
              icon: Symbols.menu_book_rounded,
              name: l10n.book_dictionary,
              onTap: () => context.push('/dictionary'),
            ),
            _Row(
              icon: Symbols.dictionary_rounded,
              name: l10n.vocabulary,
              // A TV's row with something at its end loses its lit band.
              value: isTv && wordsDue > 0
                  ? l10n.vocabulary_review_today(wordsDue)
                  : null,
              end: !isTv && wordsDue > 0 ? ShioriBadge(wordsDue) : null,
              onTap: () => context.push('/vocabulary'),
            ),
            _Row(
              icon: Symbols.account_tree_rounded,
              name: l10n.tracking,
              value: !ref.watch(_accountsProvider).hasValue
                  ? null
                  : linked.isEmpty
                  ? l10n.not_set_up
                  : linked.join(', '),
              // A tab removed from the bar stays reachable from here.
              onTap: () => context.push(
                linked.isNotEmpty && hiddenItems.contains("/trackerLibrary")
                    ? '/trackerLibrary'
                    : '/manageTrackers',
              ),
            ),
            const _SyncRow(),
            _Row(
              icon: Symbols.label_rounded,
              name: l10n.categories,
              value: categories == null ? null : '$categories',
              onTap: () => context.push('/categories', extra: (false, 0)),
            ),
            _Row(
              icon: Symbols.query_stats_rounded,
              name: l10n.statistics,
              onTap: () => context.push('/statistics'),
            ),
            _Row(
              icon: Symbols.settings_rounded,
              name: l10n.settings,
              onTap: () => context.push('/settings'),
            ),
            if (hiddenItems.contains("/updates"))
              _Row(
                icon: Symbols.new_releases_rounded,
                name: l10n.updates,
                onTap: () => context.push('/updates'),
              ),
            if (hiddenItems.contains("/history"))
              _Row(
                icon: Symbols.history_rounded,
                name: l10n.history,
                onTap: () => context.push('/history'),
              ),
            // A TV's title page lacks the menu that has it; TV is anime first.
            if (isTv)
              _Row(
                icon: Symbols.swap_horiz_rounded,
                name: l10n.mass_migration_title,
                onTap: () => context.push(
                  '/massMigration',
                  extra: (ItemType.anime, null),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One row, with how things stand at its end. It is as high before that is
/// known as after.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.name,
    required this.onTap,
    this.value,
    this.end,
  });

  final IconData icon;
  final String name;
  final String? value;
  final Widget? end;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final body = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(tokens.density.rowHeight, tokens.density.minTarget),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s16,
          vertical: ShioriSpace.s4,
        ),
        child: Row(
          children: [
            Icon(icon, color: tokens.color.fgMuted),
            const SizedBox(width: ShioriSpace.s16),
            Expanded(
              child: Text(
                name,
                style: tokens.text.body.copyWith(
                  color: tokens.color.fg,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (value != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: ShioriSpace.s8,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width / 2,
                  ),
                  child: Text(
                    value!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: tokens.text.row.copyWith(
                      color: tokens.color.fgMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ?end,
          ],
        ),
      ),
    );
    if (isTv) {
      return TvListRow(
        children: [
          Expanded(
            child: TvRowButton(onTap: onTap, child: body),
          ),
        ],
      );
    }
    return InkWell(onTap: onTap, child: body);
  }
}

/// Downloaded only and Incognito, side by side.
class _Modes extends ConsumerWidget {
  const _Modes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final downloadedOnly = ref.watch(downloadedOnlyStateProvider);
    final incognito = ref.watch(incognitoModeStateProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = (box.maxWidth - ShioriSpace.s8) / 2;
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ShioriSpace.s8,
              children: [
                _mode(
                  context,
                  width: width,
                  icon: Symbols.cloud_off_rounded,
                  name: l10n.downloaded_only,
                  says: l10n.downloaded_only_description,
                  on: downloadedOnly,
                  onTap: () => ref
                      .read(downloadedOnlyStateProvider.notifier)
                      .setDownloadedOnly(!downloadedOnly),
                ),
                _mode(
                  context,
                  width: width,
                  icon: Symbols.eyeglasses_rounded,
                  name: l10n.incognito_mode,
                  says: l10n.incognito_mode_description,
                  on: incognito,
                  onTap: () => setIncognito(
                    ProviderScope.containerOf(context),
                    !incognito,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _mode(
    BuildContext context, {
    required double width,
    required IconData icon,
    required String name,
    required String says,
    required bool on,
    required VoidCallback onTap,
  }) {
    final tokens = context.shiori;
    return Expanded(
      child: Tooltip(
        message: says,
        child: Semantics(
          button: true,
          toggled: on,
          child: Material(
            color: on ? tokens.color.chosen : tokens.color.ink2,
            borderRadius: BorderRadius.circular(ShioriShape.card),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: tokens.density.rowHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(ShioriSpace.s12),
                  child: Row(
                    spacing: ShioriSpace.s8,
                    children: [
                      Icon(icon, fill: on ? 1 : 0, color: tokens.color.fg),
                      Expanded(
                        child: WholeText.name(
                          name,
                          style: tokens.text.row.copyWith(
                            color: tokens.color.fg,
                          ),
                          width:
                              width -
                              2 * ShioriSpace.s12 -
                              IconTheme.of(context).size! -
                              ShioriSpace.s8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final _pendingCountProvider = StreamProvider.autoDispose<int>(
  (ref) => downloadRepository.watchPending().map((pending) => pending.length),
);

/// The ids of the trackers signed in to.
final _accountsProvider = StreamProvider.autoDispose<List<int>>(
  (ref) => trackRepository.watchAllWithSyncId().map(
    (accounts) => [for (final account in accounts) account.syncId!],
  ),
);

final _categoryCountProvider = StreamProvider.autoDispose<int>(
  (ref) => categoryRepository.watchAll().map((all) => all.length),
);

final _syncPreferenceProvider = StreamProvider.autoDispose<SyncPreference?>(
  (ref) => syncPreferenceRepository.watchAllWithSyncId().map(
    (all) => all.firstOrNull,
  ),
);

class _DownloadsRow extends ConsumerWidget {
  const _DownloadsRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final left = ref.watch(_pendingCountProvider).value ?? 0;
    final (:titles, :found) = ref.watch(downloadsByTitleProvider);
    final chapters = [
      for (final title in titles ?? const []) ...title.chapters,
    ];
    final value = [
      if (left > 0) l10n.n_left(left),
      if (chapters.isNotEmpty &&
          downloadedBytes(chapters.cast(), found) != null)
        downloadedSize(chapters.cast(), found),
    ].join(' · ');
    return _Row(
      icon: Symbols.download_rounded,
      name: l10n.downloads,
      value: value.isEmpty ? null : value,
      onTap: () => context.push('/downloadQueue'),
    );
  }
}

class _UpcomingRow extends ConsumerWidget {
  const _UpcomingRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = dayNumber(ref.watch(todayProvider));
    var count = 0;
    for (final kind in visibleItemTypes(ref.watch(hideItemsStateProvider))) {
      count += releasesOn(
        ref.watch(upcomingProvider(kind)).value ?? const [],
        today,
      );
    }
    return _Row(
      icon: Symbols.calendar_month_rounded,
      name: l10n.upcoming,
      value: count > 0 ? l10n.n_today(count) : null,
      onTap: () => context.push(ActivityPart.upcoming.route),
    );
  }
}

class _SyncRow extends ConsumerWidget {
  const _SyncRow();

  /// The computer's name, where its address has one.
  static String? _host(SyncPreference preference) {
    if (preference.server == SyncPreference.thisDeviceHost) return null;
    final host = Uri.tryParse(preference.server ?? '')?.host ?? '';
    return host.isEmpty || InternetAddress.tryParse(host) != null
        ? null
        : host.split('.').first;
  }

  String? _value(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stored = ref.watch(_syncPreferenceProvider);
    if (!stored.hasValue) return null;
    final preference = stored.value;
    if (preference == null || !preference.isConnected) return l10n.not_set_up;
    final last = preference.lastSync;
    if (last == null) return l10n.not_synced_yet;
    final at = DateTime.fromMillisecondsSinceEpoch(last);
    final time = DateUtils.isSameDay(at, DateTime.now())
        ? timeOfDay(context, at)
        : dateFormat('$last', ref: ref, context: context);
    // The storage or what a host calls itself, else what its address says.
    final host = syncPartner(preference) ?? _host(preference);
    return host == null ? time : l10n.synced_with(time, host);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Row(
    icon: Symbols.devices_rounded,
    name: context.l10n.syncing,
    value: _value(context, ref),
    onTap: () => context.push(
      SettingsPage.backup.route,
      extra: const SettingsTarget(tab: SettingsTab.sync),
    ),
  );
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
      ('$series', l10n.titles_tile),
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
