import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';
import 'package:mangayomi/services/releases/title_outlook.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

Future<void> showReleaseDays(BuildContext context, Manga manga) =>
    showShioriSheet<void>(
      context,
      title: manga.itemType == ItemType.anime
          ? context.l10n.when_new_episodes
          : context.l10n.when_new_chapters,
      builder: (context) => _ReleaseDays(manga),
    );

enum _By { app, person, nobody }

class _ReleaseDays extends ConsumerStatefulWidget {
  const _ReleaseDays(this.manga);

  final Manga manga;

  @override
  ConsumerState<_ReleaseDays> createState() => _ReleaseDaysState();
}

class _ReleaseDaysState extends ConsumerState<_ReleaseDays> {
  late final ReleaseOutlook _workedOut = outlookOfTitle(
    widget.manga,
    web:
        widget.manga.itemType == ItemType.anime &&
        ref.read(webEpisodeInfoStateProvider),
    byHand: false,
  );

  late final ReleasePlan? _before = widget.manga.ownReleases;
  late var _by = switch (_before) {
    null => _By.app,
    ReleasePlan(days: Set(isEmpty: true)) => _By.nobody,
    _ => _By.person,
  };

  late final _days = {...?_before?.days};
  late int? _minute = _before?.minute;
  late int _every = _before?.every ?? 1;

  void _choose(_By? by) {
    if (by == null) return;
    setState(() {
      _by = by;
      if (by == _By.person && _days.isEmpty) _startFromWorkedOut();
    });
    _save();
  }

  void _startFromWorkedOut() {
    final (:pattern, :history) = (
      pattern: _workedOut.pattern,
      history: _workedOut.history,
    );
    final next = _workedOut.next;
    _days.addAll(pattern?.weekdays ?? const {});
    _every = pattern?.every ?? 1;
    if (_days.isEmpty) {
      final day = next == null
          ? history.days.lastOrNull ?? dayNumber(DateTime.now())
          : dayNumber(next.at);
      _days.add(dateOfDay(day).weekday);
    }
    if (next != null && next.timed) {
      _minute = next.at.hour * 60 + next.at.minute;
    }
  }

  void _save() {
    // Without a day none is kept until there is one.
    if (_by == _By.person && _days.isEmpty) return;
    final plan = switch (_by) {
      _By.app => null,
      _By.nobody => ReleasePlan.nothingMore,
      _By.person => ReleasePlan(
        _days,
        minute: _minute,
        every: _every,
        from: dayNumber(DateTime.now()),
      ),
    };
    unawaited(mangaRepository.setReleasePlan(widget.manga.id!, plan?.encode()));
  }

  Future<void> _pickTime() async {
    final minute = _minute ?? 18 * 60;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    if (time == null || !mounted) return;
    setState(() => _minute = time.hour * 60 + time.minute);
    _save();
  }

  Future<void> _pickOften() async {
    final l10n = context.l10n;
    final every = await showShioriChoice<int>(
      context,
      title: l10n.release_how_often,
      selected: _every,
      options: [
        for (var weeks = 1; weeks <= 4; weeks++)
          ShioriChoice(weeks, l10n.every_n_weeks(weeks)),
      ],
    );
    if (every == null || !mounted) return;
    setState(() => _every = every);
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final minute = _minute;
    return RadioGroup<_By>(
      groupValue: _by,
      onChanged: _choose,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _option(
            _By.app,
            l10n.release_worked_out,
            about: workedOutInWords(context, _workedOut, widget.manga),
          ),
          _option(_By.person, l10n.release_chosen),
          AnimatedSize(
            duration: ShioriMotion.of(context, ShioriMotion.standard),
            curve: ShioriMotion.standardCurve,
            alignment: Alignment.topCenter,
            child: _by != _By.person
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ShioriSpace.s48 + ShioriSpace.s8,
                    ),
                    child: Column(
                      children: [
                        _weekdays(context),
                        ShioriSettingRow(
                          title: l10n.release_time,
                          value: minute == null
                              ? l10n.release_any_time
                              : timeOfDay(context, dateOfDay(0, minute)),
                          trailing: minute == null
                              ? null
                              : IconButton(
                                  tooltip: l10n.release_any_time,
                                  alignment: AlignmentDirectional.centerEnd,
                                  padding: EdgeInsets.zero,
                                  iconSize: context.shiori.scaled(20),
                                  color: context.shiori.color.fgMuted,
                                  icon: const Icon(Symbols.close_rounded),
                                  onPressed: () {
                                    setState(() => _minute = null);
                                    _save();
                                  },
                                ),
                          onTap: _pickTime,
                        ),
                        ShioriSettingRow(
                          title: l10n.release_how_often,
                          value: l10n.every_n_weeks(_every),
                          onTap: _pickOften,
                        ),
                      ],
                    ),
                  ),
          ),
          _option(_By.nobody, l10n.release_none, about: l10n.release_none_info),
          Padding(
            padding: const EdgeInsets.all(ShioriSpace.s16),
            child: ShioriButton(
              expand: true,
              label: l10n.done,
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _option(_By by, String title, {String? about}) => RadioListTile<_By>(
    value: by,
    title: Text(title),
    subtitle: about == null ? null : Text(about),
    minTileHeight: context.shiori.density.rowHeight,
  );

  Widget _weekdays(BuildContext context) {
    final tokens = context.shiori;
    // Sunday comes first in these lists.
    final letters = MaterialLocalizations.of(context).narrowWeekdays;
    final names = DateFormat.EEEE(currentLocale(context).toLanguageTag())
        .dateSymbols
        .STANDALONEWEEKDAYS;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s4,
      ),
      child: Row(
        spacing: ShioriSpace.s4,
        children: [
          for (var day = 1; day <= 7; day++)
            Expanded(
              child: _Weekday(
                letter: letters[day % 7],
                name: names[day % 7],
                chosen: _days.contains(day),
                size: tokens.density.minTarget,
                onTap: () {
                  setState(() {
                    if (!_days.remove(day)) _days.add(day);
                  });
                  _save();
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Weekday extends StatelessWidget {
  const _Weekday({
    required this.letter,
    required this.name,
    required this.chosen,
    required this.size,
    required this.onTap,
  });

  final String letter, name;
  final bool chosen;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    return Semantics(
      button: true,
      selected: chosen,
      label: name,
      excludeSemantics: true,
      child: Material(
        color: chosen ? c.accent : Colors.transparent,
        shape: CircleBorder(
          side: chosen ? BorderSide.none : BorderSide(color: c.hairline),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            height: size,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  letter,
                  style: tokens.text.row.copyWith(
                    fontWeight: FontWeight.w600,
                    color: chosen ? c.onAccent : c.fgMuted,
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

/// "Saturdays at 11:00 AM, from Bangumi's calendar." and what is next, or what
/// a guess goes by.
String workedOutInWords(
  BuildContext context,
  ReleaseOutlook outlook,
  Manga manga,
) {
  final l10n = context.l10n;
  final ReleaseOutlook(:ahead, :pattern, :over) = outlook;
  if (over) return l10n.release_seems_over;
  final locale = dateLocale(context);
  final names = DateFormat.EEEE(currentLocale(context).toLanguageTag())
      .dateSymbols
      .WEEKDAYS;
  // "Mondays and Fridays".
  String weekly(Iterable<int> weekdays) {
    final days = [
      for (final day in weekdays) l10n.release_weekly(names[day % 7]),
    ];
    return toBeginningOfSentenceCase(
      days.length == 1
          ? days.single
          : l10n.with_and(
              days.take(days.length - 1).reduce(l10n.with_comma),
              days.last,
            ),
      locale,
    );
  }

  final next = outlook.next;
  if (next != null && next.by != ReleaseWord.guess) {
    final source = switch (next.by) {
      ReleaseWord.bangumi => l10n.release_calendar('Bangumi'),
      ReleaseWord.aniList => l10n.release_calendar('AniList'),
      _ => manga.source ?? '',
    };
    final weekdays = {for (final release in ahead) release.at.weekday};
    // One date alone tells of no weekday.
    var days = ahead.length > 1 && weekdays.length == 1
        ? weekly(weekdays)
        : null;
    String timed(String day, Release release) => release.timed
        ? l10n.release_at_time(day, timeOfDay(context, release.at))
        : day;
    String on(Release release) {
      final day = _monthDay(context, release.at);
      return days == null ? timed(day, release) : day;
    }

    final coming = [
      for (final release in ahead.take(2))
        switch (release.number) {
          final number? => l10n.release_number_on(number, on(release)),
          null => on(release),
        },
    ].reduce(l10n.with_comma);
    if (days != null) days = timed(days, next);
    final from = days == null
        ? l10n.release_from_only(source)
        : l10n.release_from(days, source);
    return '$from\n${l10n.release_next(coming)}';
  }
  if (pattern == null) {
    return outlook.history.days.isEmpty
        ? l10n.no_dates_known
        : '${l10n.no_fixed_day} · ${howOftenItComes(context, outlook)}';
  }
  final (:weekdays, :every, :monthDay) = pattern;
  var words = monthDay != null
      ? l10n.release_every_month(monthDay)
      : every > 1
      ? l10n.release_every_weeks(every, names[weekdays.single % 7])
      : weekly(weekdays);
  if (outlook.history.minute case final minute?) {
    words = l10n.with_comma(
      words,
      l10n.release_about(timeOfDay(context, dateOfDay(0, minute))),
    );
  }
  return manga.itemType == ItemType.anime
      ? l10n.release_guessed_episodes(words, outlook.kept, outlook.of)
      : l10n.release_guessed_chapters(words, outlook.kept, outlook.of);
}

/// "26 December", with the year where that is not plain.
String _monthDay(BuildContext context, DateTime date) {
  final locale = dateLocale(context);
  return (date.difference(DateTime.now()).inDays.abs() < 180
          ? DateFormat.MMMMd(locale)
          : DateFormat.yMMMMd(locale))
      .format(date);
}

String howOftenItComes(BuildContext context, ReleaseOutlook outlook) {
  final l10n = context.l10n;
  final last = outlook.history.days.lastOrNull;
  if (last == null) return l10n.no_dates_known;
  final date = dateOfDay(last);
  final locale = dateLocale(context);
  final on = l10n.last_on(
    date.year == DateTime.now().year
        ? DateFormat.MMMMd(locale).format(date)
        : DateFormat.yMMMMd(locale).format(date),
  );
  final often = switch (outlook.everyDays) {
    null => null,
    final days when days < 14 && days % 7 != 0 => l10n.about_every_n_days(days),
    final days when days < 60 => l10n.about_every_n_weeks((days / 7).round()),
    final days => l10n.about_every_n_months((days / 30.4).round()),
  };
  return often == null
      ? toBeginningOfSentenceCase(on, locale)
      : l10n.with_comma(often, on);
}
