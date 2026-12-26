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
import 'package:mangayomi/modules/updates/updates_tab.dart';

/// Something a title gets on a day, or [came] on it: [number], or the numbers
/// from it to [last].
typedef _Entry = ({
  Manga manga,
  int? number,
  int? last,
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
          // A new day works them out again, with the last ones still shown.
          skipLoadingOnReload: true,
          data: (titles) => titles.isEmpty
              ? ShioriEmptyState(
                  mood: ShioriMood.asleep,
                  title: l10n.nothing_upcoming,
                  message: l10n.calendar_info,
                  actionLabel: l10n.update_library,
                  onAction: () => updateKind(ref, context, widget.itemType),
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
    for (final (manga: _, :outlook, :out, outFrom: _) in titles) {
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
      if (title.out != null) out.add(_out(title));
      final came = _came(title, today);
      if (came != null) (byDay[today] ??= []).add(came);
      // What came today is not to come today as well.
      final from = came == null ? today : today + 1;
      final next = title.outlook.ahead.firstWhereOrNull(
        (release) =>
            dayNumber(release.at) >= from &&
            (title.out == null || release.at.isAfter(title.out!.at)),
      );
      if (next == null) {
        if (title.out == null) undated.add(title);
      } else {
        final day = dayNumber(next.at);
        (byDay[day] ??= []).add(
          _toCome(title.manga, [
            // It and what follows on its day, at the same time or later.
            ...title.outlook.ahead
                .skipWhile((release) => release != next)
                .takeWhile((release) => dayNumber(release.at) == day),
          ], _passed(title)),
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
      final (:manga, :outlook, out: waited, outFrom: _) = title;
      if (day == today && waited != null) out.add(_out(title));
      if (_came(title, day) case final entry?) {
        entries.add(entry);
        continue;
      }
      final coming = [
        for (final release in outlook.ahead)
          if (dayNumber(release.at) == day &&
              (day != today || waited == null || release.at.isAfter(waited.at)))
            release,
      ];
      if (coming.isNotEmpty) {
        entries.add(_toCome(manga, coming, _passed(title)));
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

  _Entry? _came(Upcoming title, int day) {
    final history = title.outlook.history;
    final at = history.days.indexOf(day);
    if (at < 0) return null;
    final (:first, :last) = history.numbers[at];
    final several = first != null && last != null && first < last;
    return (
      manga: title.manga,
      number: several ? first : last,
      last: several ? last : null,
      time: null,
      chance: 1,
      came: true,
      out: false,
    );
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

  /// [releases] are those of one day, the first first.
  _Entry _toCome(Manga manga, List<Release> releases, int passed) {
    final first = releases.first;
    final number = first.number;
    final last = releases.last.number;
    return (
      manga: manga,
      number: number == null ? null : number + passed,
      last: number == null || last == null || last <= number
          ? null
          : last + passed,
      time: first.timed ? first.at : null,
      chance: first.chance,
      came: false,
      out: false,
    );
  }

  _Entry _out(Upcoming title) {
    final last = title.out!.number;
    final first = title.outFrom ?? last;
    return (
      manga: title.manga,
      number: first,
      last: first == null || last == null || last <= first ? null : last,
      time: null,
      chance: 1,
      came: false,
      out: true,
    );
  }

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
    final (:manga, :number, :last, :time, :chance, :came, :out) = entry;
    final l10n = context.l10n;
    final tokens = context.shiori;
    final release = switch ((manga.itemType, number)) {
      (ItemType.anime, final first?) when last != null =>
        l10n.upcoming_episodes(first, last),
      (_, final first?) when last != null => l10n.upcoming_chapters(
        first,
        last,
      ),
      (ItemType.anime, null) => l10n.upcoming_episode,
      (ItemType.anime, final number?) => l10n.watch_order_episode(number),
      (_, null) => l10n.upcoming_chapter,
      (_, final number?) => l10n.chapter_numbered(number),
    };
    // Said in words where there is no time for the sign to stand before.
    final around = chance < .75 && time == null;
    final when = [
      if (chance < 1 && !around) '≈',
      if (time != null) timeOfDay(context, time),
    ].join('\u00a0');
    // Beside large text the time would leave the name no room.
    final below = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return ShioriListRow(
      key: ValueKey((manga.id, out, came)),
      leading: ActivityCover(manga),
      title: manga.name ?? '',
      subtitle: around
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
