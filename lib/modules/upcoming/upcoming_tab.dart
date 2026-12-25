import 'dart:math';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/activity/activity_cover.dart';
import 'package:mangayomi/modules/upcoming/find_episode_sheet.dart';
import 'package:mangayomi/modules/upcoming/release_calendar.dart';
import 'package:mangayomi/modules/upcoming/release_days_sheet.dart';
import 'package:mangayomi/modules/upcoming/upcoming_provider.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/today_provider.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Something a title gets on a day, or [came] on it.
typedef _Entry = ({
  Manga manga,
  int? number,
  DateTime? time,
  double chance,
  bool came,
  bool out,
});

class UpcomingTab extends ConsumerStatefulWidget {
  const UpcomingTab({required this.itemType, super.key});

  final ItemType itemType;

  @override
  ConsumerState<UpcomingTab> createState() => _UpcomingTabState();
}

class _UpcomingTabState extends ConsumerState<UpcomingTab> {
  /// Counted from 1970.
  int? _day;
  bool _monthOpen = false;
  bool _undatedOpen = false;

  double _pulled = 0;

  bool _onScroll(ScrollNotification notice) {
    if (_monthOpen || notice.metrics.axis != Axis.vertical) return false;
    _pulled = switch (notice) {
      ScrollUpdateNotification(dragDetails: _?) => -notice.metrics.pixels,
      OverscrollNotification(dragDetails: _?, :final overscroll) =>
        _pulled - overscroll,
      _ => 0,
    };
    if (_pulled > ShioriSpace.s48) setState(() => _monthOpen = true);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final provider = upcomingProvider(widget.itemType);
    return ref
        .watch(provider)
        .when(
          data: (titles) => titles.isEmpty
              ? ShioriEmptyState(
                  mood: ShioriMood.asleep,
                  title: l10n.nothing_upcoming,
                  message: l10n.calendar_info,
                )
              : _list(context, titles),
          error: (error, _) => ErrorState(
            detail: error,
            onRetry: () => ref.invalidate(provider),
          ),
          loading: () => ShioriLoadingRegion(
            label: l10n.loading,
            child: ListView(
              physics: const NeverScrollableScrollPhysics(),
              children: [for (var i = 0; i < 8; i++) const ShioriSkeletonRow()],
            ),
          ),
        );
  }

  Widget _list(BuildContext context, List<Upcoming> titles) {
    final today = dayNumber(ref.watch(todayProvider));
    final counts = <int, int>{};
    void count(int day) => counts[day] = (counts[day] ?? 0) + 1;
    for (final (manga: _, :outlook, :out) in titles) {
      // One waited for is listed today, which a time over today already counts.
      if (out != null && dayNumber(out.at) != today) count(today);
      outlook.history.days.where((day) => day <= today).forEach(count);
      for (final release in outlook.ahead) {
        count(dayNumber(release.at));
      }
    }
    final rows = _day == null
        ? _allDays(context, titles, today)
        : _oneDay(context, titles, _day!, today);
    return NotificationListener(
      onNotification: _onScroll,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: pageInsets(context),
            sliver: SliverList.builder(
              itemCount: rows.length + 1,
              itemBuilder: (context, i) => i > 0
                  ? rows[i - 1]()
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: ReleaseCalendar(
                          today: today,
                          counts: counts,
                          chosen: _day,
                          onChosen: (day) => setState(() => _day = day),
                          open: _monthOpen,
                          onOpen: (open) => setState(() => _monthOpen = open),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Titles without a next day come last.
  List<Widget Function()> _allDays(
    BuildContext context,
    List<Upcoming> titles,
    int today,
  ) {
    final byDay = <int, List<_Entry>>{};
    final undated = <Upcoming>[];
    final out = <_Entry>[];
    for (final title in titles) {
      if (title.out case final release?) out.add(_out(title.manga, release));
      final next = title.outlook.ahead.firstWhereOrNull(
        (release) =>
            dayNumber(release.at) >= today &&
            (title.out == null || release.at.isAfter(title.out!.at)),
      );
      if (next == null) {
        if (title.out == null) undated.add(title);
      } else {
        (byDay[dayNumber(next.at)] ??= []).add(
          _toCome(title.manga, next, _passed(title)),
        );
      }
    }
    // Those out but not here head today.
    if (out.isNotEmpty) byDay[today] ??= [];
    return [
      for (final day in byDay.keys.sorted((a, b) => a.compareTo(b))) ...[
        () => ShioriSectionHeader(
          overline: true,
          title: _dayName(context, day, today),
        ),
        if (day == today)
          for (final entry in _inOrder(out)) () => _row(context, entry),
        for (final entry in _inOrder(byDay[day]!)) () => _row(context, entry),
      ],
      if (undated.isNotEmpty) ...[
        () => _undatedLine(context, undated.length),
        if (_undatedOpen)
          for (final title in undated.sortedBy(
            (title) => title.manga.name?.toLowerCase() ?? '',
          ))
            () => _undatedRow(context, title),
      ],
    ];
  }

  List<Widget Function()> _oneDay(
    BuildContext context,
    List<Upcoming> titles,
    int day,
    int today,
  ) {
    final l10n = context.l10n;
    final entries = <_Entry>[];
    final out = <_Entry>[];
    for (final title in titles) {
      final (:manga, :outlook, out: waited) = title;
      if (day == today && waited != null) out.add(_out(manga, waited));
      final came = outlook.history.days.indexOf(day);
      if (came >= 0) {
        entries.add((
          manga: manga,
          number: outlook.history.numbers[came],
          time: null,
          chance: 1,
          came: true,
          out: false,
        ));
      } else if (outlook.ahead.firstWhereOrNull(
            (release) =>
                dayNumber(release.at) == day &&
                (day != today ||
                    waited == null ||
                    release.at.isAfter(waited.at)),
          )
          case final release?) {
        entries.add(_toCome(manga, release, _passed(title)));
      }
    }
    return [
      () => ShioriSectionHeader(
        overline: true,
        title: _dayName(context, day, today),
        actionLabel: l10n.show_all_days,
        onAction: () => setState(() => _day = null),
      ),
      for (final entry in _inOrder(out)) () => _row(context, entry),
      if (entries.isEmpty && out.isEmpty)
        () => Padding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          child: Text(l10n.nothing_that_day, style: context.shiori.caption),
        ),
      for (final entry in _inOrder(entries)) () => _row(context, entry),
    ];
  }

  /// What a count from today is short of, having passed the one still waited
  /// for.
  int _passed(Upcoming title) {
    final out = title.out;
    if (out == null) return 0;
    final next = title.outlook.ahead.firstWhereOrNull(
      (release) => release.at.isAfter(out.at),
    );
    return switch ((out.number, next?.number)) {
      (final out?, final next?) => max(0, out + 1 - next),
      _ => 0,
    };
  }

  _Entry _toCome(Manga manga, Release release, int passed) => (
    manga: manga,
    number: release.number == null ? null : release.number! + passed,
    time: release.timed ? release.at : null,
    chance: release.chance,
    came: false,
    out: false,
  );

  _Entry _out(Manga manga, Release release) => (
    manga: manga,
    number: release.number,
    time: null,
    chance: 1,
    came: false,
    out: true,
  );

  /// Times first, then the sure ones, then by name.
  List<_Entry> _inOrder(List<_Entry> entries) => entries.sorted((a, b) {
    int minute(_Entry entry) => switch (entry.time) {
      final at? => at.hour * 60 + at.minute,
      null => 24 * 60,
    };
    final time = minute(a).compareTo(minute(b));
    if (time != 0) return time;
    final chance = b.chance.compareTo(a.chance);
    if (chance != 0) return chance;
    return (a.manga.name ?? '').compareTo(b.manga.name ?? '');
  });

  String _dayName(BuildContext context, int day, int today) {
    if (day == today) return context.l10n.today;
    if (day == today + 1) return context.l10n.tomorrow;
    return longDate(context, dateOfDay(day));
  }

  Widget _row(BuildContext context, _Entry entry) {
    final (:manga, :number, :time, :chance, :came, :out) = entry;
    final l10n = context.l10n;
    final tokens = context.shiori;
    final release = switch ((manga.itemType, number)) {
      (ItemType.anime, null) => l10n.upcoming_episode,
      (ItemType.anime, final number?) => l10n.watch_order_episode(number),
      (_, null) => l10n.upcoming_chapter,
      (_, final number?) => l10n.chapter_numbered(number),
    };
    final when = [
      if (chance < 1) '≈',
      if (time != null) timeOfDay(context, time),
    ].join('\u00a0');
    // Beside large text the time would leave the name no room.
    final below = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return ShioriListRow(
      key: ValueKey((manga.id, out)),
      leading: ActivityCover(manga),
      title: manga.name ?? '',
      subtitle: chance < .75
          ? l10n.with_comma(release, l10n.around_this_day)
          : release,
      detail: out
          ? l10n.release_out_not_at(manga.source ?? '')
          : below
          ? when
          : null,
      trailing: when.isEmpty || below
          ? null
          : Text(
              when,
              style: tokens.text.row.copyWith(
                color: chance < 1 ? tokens.color.fgMuted : tokens.color.fg,
                fontWeight: chance < 1 ? null : FontWeight.w600,
              ),
            ),
      dimmed: came,
      // Without a number there is nothing to look for.
      onTap: () => out && number != null
          ? showFindEpisode(context, manga, number)
          : _open(context, manga),
      onLongPress: () => showReleaseDays(context, manga),
      onSecondaryTap: () => showReleaseDays(context, manga),
    );
  }

  Widget _undatedLine(BuildContext context, int count) {
    final tokens = context.shiori;
    return Padding(
      padding: const EdgeInsets.only(top: ShioriSpace.s8),
      child: Semantics(
        expanded: _undatedOpen,
        child: ListTile(
          title: Text(
            '${context.l10n.no_fixed_day} · $count',
            style: tokens.text.row.copyWith(color: tokens.color.fgMuted),
          ),
          trailing: AnimatedRotation(
            turns: _undatedOpen ? .5 : 0,
            duration: ShioriMotion.of(context, ShioriMotion.fast),
            child: const Icon(Symbols.expand_more_rounded),
          ),
          minTileHeight: tokens.density.rowHeight,
          onTap: () => setState(() => _undatedOpen = !_undatedOpen),
        ),
      ),
    );
  }

  Widget _undatedRow(BuildContext context, Upcoming title) {
    final manga = title.manga;
    return ShioriListRow(
      key: ValueKey(manga.id),
      leading: ActivityCover(manga),
      title: manga.name ?? '',
      subtitle: howOftenItComes(context, title.outlook),
      onTap: () => _open(context, manga),
      onLongPress: () => showReleaseDays(context, manga),
      onSecondaryTap: () => showReleaseDays(context, manga),
    );
  }

  void _open(BuildContext context, Manga manga) =>
      context.push('/manga-reader/detail', extra: manga.id);
}
