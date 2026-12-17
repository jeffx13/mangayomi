import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/modules/calendar/models/upcoming_ui_model.dart';
import 'package:mangayomi/modules/calendar/providers/calendar_provider.dart';
import 'package:mangayomi/modules/calendar/widgets/upcoming_calendar.dart';
import 'package:mangayomi/modules/calendar/widgets/upcoming_item.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/widgets/progress_center.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/fetch_interval.dart';
import 'package:mangayomi/utils/item_type_filters.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  /// The media shown first; without one, what was last read or watched.
  final ItemType? itemType;
  const CalendarScreen({super.key, this.itemType});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late ItemType? itemType;
  late List<ItemType> _visibleTypes;

  /// Currently displayed year/month on the calendar.
  late DateTime _selectedYearMonth;

  /// Scrolls to a day's heading by index, built or not.
  final _scrollController = ScrollController();
  final _listController = ListController();
  List<Manga>? _upcomingOf;
  _UpcomingData? _upcoming;

  @override
  void initState() {
    super.initState();
    // Anime-only TV layout shows just anime. Force it rather than intersecting
    // with visibleItemTypes, which can be empty if the Anime library is hidden.
    _visibleTypes = ref.read(animeOnlyTvModeProvider)
        ? const [ItemType.anime]
        : visibleItemTypes(ref.read(hideItemsStateProvider));
    final initialItemType =
        widget.itemType ??
        historyRepository.getLatestHistory()?.itemType ??
        ItemType.manga;
    if (_visibleTypes.contains(initialItemType)) {
      itemType = initialItemType;
    } else {
      itemType = _visibleTypes.isNotEmpty ? _visibleTypes.first : null;
    }
    final now = DateTime.now();
    _selectedYearMonth = DateTime(now.year, now.month);
  }

  @override
  void dispose() {
    _listController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = ref.watch(getCalendarStreamProvider(itemType: itemType));

    final page = Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendar),
        actions: [
          IconButton(
            icon: const Icon(Symbols.help_rounded),
            tooltip: l10n.help,
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => ShioriDialog(
                  title: l10n.calendar,
                  content: Text(l10n.calendar_info),
                  actions: [
                    ShioriButton(
                      label: MaterialLocalizations.of(ctx).okButtonLabel,
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: data.when(
        data: (mangaList) {
          // Once per list: changing the month or type rebuilds, and the dates
          // used to be recomputed each time.
          if (!identical(mangaList, _upcomingOf)) {
            _upcomingOf = mangaList;
            _upcoming = _buildUpcomingData(mangaList);
          }
          final upcomingData = _upcoming!;
          final items = upcomingData.items;
          final events = upcomingData.events;

          return _buildContent(items, events);
        },
        error: (error, stackTrace) => ErrorState(detail: error.toString()),
        loading: () => const ProgressCenter(),
      ),
    );
    return scrollsByClock(_scrollController, page: page);
  }

  Widget _buildContent(List<UpcomingUIModel> items, Map<DateTime, int> events) {
    final l10n = context.l10n;

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        // Item type selector
        if (_visibleTypes.length > 1)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ShioriSpace.s16,
                vertical: ShioriSpace.s8,
              ),
              // The same switcher as the library's media.
              child: ShioriSegmentedControl<ItemType>(
                segments: [
                  for (final type in _visibleTypes)
                    ShioriSegment(value: type, label: type.localized(l10n)),
                ],
                selected: itemType ?? _visibleTypes.first,
                onSelected: (type) => setState(() => itemType = type),
              ),
            ),
          ),

        SliverToBoxAdapter(
          child: UpcomingCalendar(
            selectedYearMonth: _selectedYearMonth,
            events: events,
            setSelectedYearMonth: (yearMonth) {
              setState(() {
                _selectedYearMonth = yearMonth;
              });
            },
            onClickDay: (date) => _scrollToDate(date),
          ),
        ),

        const SliverToBoxAdapter(child: SizedBox(height: ShioriSpace.s8)),

        // All upcoming items (date headers + manga tiles)
        if (items.isEmpty)
          SliverToBoxAdapter(
            child: ShioriEmptyState(
              icon: Symbols.event_busy_rounded,
              title: l10n.calendar_no_data,
              compact: true,
            ),
          )
        else
          SuperSliverList.builder(
            listController: _listController,
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return switch (item) {
                UpcomingHeader(:final date, :final mangaCount) => _DateHeading(
                  date: date,
                  mangaCount: mangaCount,
                ),
                UpcomingEntry(:final manga) => UpcomingItem(
                  manga: manga,
                  onTap: () =>
                      context.push('/manga-reader/detail', extra: manga.id),
                ),
              };
            },
          ),

        SliverToBoxAdapter(
          child: SizedBox(
            height: ShioriSpace.s16 + pageBottomInsets(context).bottom,
          ),
        ),
      ],
    );
  }

  void _scrollToDate(DateTime date) {
    final index = _upcoming?.headerIndexes[date];
    if (index == null) return;
    _listController.animateToItem(
      index: index,
      scrollController: _scrollController,
      alignment: 0,
      duration: (_) => ShioriMotion.of(context, ShioriMotion.enter),
      curve: (_) => ShioriMotion.enterCurve,
    );
  }

  /// Builds the upcoming UI model list, events map, and header indexes
  /// from the raw manga list.
  _UpcomingData _buildUpcomingData(List<Manga> mangaList) {
    // 1. Compute expected next update date for each manga
    final List<({Manga manga, DateTime expectedDate})> mangaWithDates = [];
    for (final manga in mangaList) {
      final expectedDate = _computeExpectedDate(manga);
      if (expectedDate != null) {
        mangaWithDates.add((manga: manga, expectedDate: expectedDate));
      }
    }

    // 2. Sort by date ascending
    mangaWithDates.sort((a, b) => a.expectedDate.compareTo(b.expectedDate));

    // 3. Group by date and build UI models with headers
    final List<UpcomingUIModel> items = [];
    final Map<DateTime, int> events = {};
    final Map<DateTime, int> headerIndexes = {};

    DateTime? lastDate;
    int countForGroup = 0;
    int headerIndex = -1;

    for (final entry in mangaWithDates) {
      final date = DateTime(
        entry.expectedDate.year,
        entry.expectedDate.month,
        entry.expectedDate.day,
      );

      if (lastDate == null || date != lastDate) {
        // Finalize count for previous group
        if (headerIndex >= 0) {
          final prevHeader = items[headerIndex] as UpcomingHeader;
          items[headerIndex] = UpcomingHeader(
            date: prevHeader.date,
            mangaCount: countForGroup,
          );
          events[prevHeader.date] = countForGroup;
        }

        // Start new group
        headerIndex = items.length;
        headerIndexes[date] = headerIndex;
        items.add(UpcomingHeader(date: date, mangaCount: 0));
        countForGroup = 0;
        lastDate = date;
      }

      items.add(UpcomingEntry(manga: entry.manga));
      countForGroup++;
    }

    // Finalize last group
    if (headerIndex >= 0 && headerIndex < items.length) {
      final lastHeader = items[headerIndex] as UpcomingHeader;
      items[headerIndex] = UpcomingHeader(
        date: lastHeader.date,
        mangaCount: countForGroup,
      );
      events[lastHeader.date] = countForGroup;
    }

    return _UpcomingData(
      items: items,
      events: events,
      headerIndexes: headerIndexes,
    );
  }

  /// Computes the expected next update date for a manga.
  DateTime? _computeExpectedDate(Manga manga) {
    if (manga.smartUpdateDays == null || manga.smartUpdateDays! <= 0) {
      return null;
    }
    return FetchInterval.computeExpectedDate(
      lastReleaseMs: lastReleaseOf(manga),
      interval: manga.smartUpdateDays,
    );
  }
}

/// When [manga] last had a new chapter: the newest upload date, or for a
/// source that gives none, when a library update last found one, or when the
/// title was added.
int? lastReleaseOf(Manga manga) {
  final upload = int.tryParse(
    chapterRepository.findLatestByMangaId(manga.id)?.dateUpload ?? '',
  );
  if (upload != null && upload > 0) return upload;
  return updateRepository
          .getAllByMangaId(manga.id)
          .map((u) => int.tryParse(u.date ?? '') ?? 0)
          .maxOrNull ??
      manga.dateAdded;
}

/// Internal data class for computed upcoming state.
class _UpcomingData {
  final List<UpcomingUIModel> items;
  final Map<DateTime, int> events;
  final Map<DateTime, int> headerIndexes;

  const _UpcomingData({
    required this.items,
    required this.events,
    required this.headerIndexes,
  });
}

/// Date heading with relative date text + count badge.
class _DateHeading extends ConsumerWidget {
  final DateTime date;
  final int mangaCount;

  const _DateHeading({required this.date, required this.mangaCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A day's group as the history and the updates title theirs.
    return ShioriSectionHeader(
      overline: true,
      title: dateFormat(
        date.millisecondsSinceEpoch.toString(),
        context: context,
        ref: ref,
        useRelativeTimesTamps: true,
        showInDaysFuture: true,
      ),
      count: mangaCount,
    );
  }
}
