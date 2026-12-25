import 'dart:math';

import 'package:collection/collection.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/services/discovery/bangumi_match.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_rhythm.dart';

enum ReleaseWord { person, source, bangumi, aniList, guess }

/// [number] is by the source's count, [timed] says the time of day is known.
typedef Release = ({
  DateTime at,
  bool timed,
  int? number,
  ReleaseWord by,
  double chance,
});

/// How many days are looked ahead: the month in sight and the next.
const outlookDays = 60;

class ReleaseOutlook {
  const ReleaseOutlook({
    this.history = const ReleaseHistory(),
    this.ahead = const [],
    this.over = false,
    this.due,
    this.pattern,
    this.kept = 0,
    this.of = 0,
    this.everyDays,
  });

  final ReleaseHistory history;

  /// A guess is only listed where right at least every other time.
  final List<Release> ahead;

  final bool over;

  final DateTime? due;

  /// The days it was worked out to keep to, and how many of the last ones did.
  final ReleasePattern? pattern;
  final int kept, of;

  final int? everyDays;

  Release? get next => ahead.firstOrNull;
}

/// [plan] wins over the source, then [bangumi], then [airing], then a guess
/// from [history]. [bangumi] is by the title's own numbers; [undated] says it
/// lists an episode without a day.
ReleaseOutlook outlookOf(
  Manga manga, {
  required ReleaseHistory history,
  required DateTime from,
  ReleasePlan? plan,
  Map<int, BangumiDay>? bangumi,
  bool undated = false,
  Airing? airing,
}) {
  final today = dayNumber(from);
  final days = history.days;
  final newest = history.newest;
  // What came on a day is not to come on it.
  final first = max(today, (days.lastOrNull ?? 0) + 1);
  int? count(int i) => newest == null ? null : newest + 1 + i;
  final nothingMore = ReleaseOutlook(history: history, over: true);
  ReleaseOutlook told(
    ReleaseWord by,
    Iterable<({DateTime at, int? number})> releases, {
    required bool timed,
    DateTime? due,
  }) => ReleaseOutlook(
    history: history,
    ahead: [
      for (final (:at, :number) in releases)
        (at: at, timed: timed, number: number, by: by, chance: 1),
    ],
    due: due ?? releases.firstOrNull?.at,
  );

  if (plan != null) {
    if (plan.days.isEmpty) return nothingMore;
    final since = days.lastOrNull ?? plan.from;
    return told(ReleaseWord.person, timed: plan.minute != null, [
      for (final (i, day) in [
        for (var day = first; day < today + outlookDays; day++)
          if (plan.keeps(day, since: since)) day,
      ].indexed)
        (at: dateOfDay(day, plan.minute ?? 0), number: count(i)),
    ]);
  }

  if (manga.nextUpdate case final at?
      when dayNumber(DateTime.fromMillisecondsSinceEpoch(at)) >= today) {
    return told(ReleaseWord.source, timed: false, [
      (at: DateTime.fromMillisecondsSinceEpoch(at), number: count(0)),
    ]);
  }

  ReleaseOutlook? byAniList() {
    if (airing?.show case final show?) {
      final aired = [
        for (final (:episode, :at) in show.ahead)
          (episode: episode, at: DateTime.fromMillisecondsSinceEpoch(at)),
      ];
      // Across seasons, a source may count on where the show begins anew.
      final countsOn =
          newest != null && newest > (aired.firstOrNull?.episode ?? newest) + 1;
      bool isNew(int episode, DateTime at) =>
          countsOn ? dayNumber(at) >= first : episode > (newest ?? 0);
      final ahead = [
        for (final (:episode, :at) in aired)
          if (dayNumber(at) >= today && isNew(episode, at)) (episode, at),
      ];
      // One far behind the show, such as one with dubs, has days of its own.
      if (ahead.isNotEmpty &&
          (countsOn || ahead.first.$1 - (newest ?? ahead.first.$1) <= 4)) {
        final waited = aired.any(
          (e) =>
              isNew(e.episode, e.at) &&
              e.at.isBefore(from) &&
              from.difference(e.at) < const Duration(days: 2),
        );
        return told(
          ReleaseWord.aniList,
          timed: true,
          due: waited ? from : null,
          [
            for (final (i, (episode, at)) in ahead.indexed)
              (at: at, number: countsOn ? count(i) : episode),
          ],
        );
      }
      final total = show.total;
      if (show.over &&
          (newest == null ||
              total == null ||
              newest >= total && newest <= total + 2)) {
        return nothingMore;
      }
    }

    return null;
  }

  if (bangumi != null && bangumi.isNotEmpty) {
    final times = [
      if (airing?.show case final show?)
        for (final (episode: _, :at) in show.ahead)
          DateTime.fromMillisecondsSinceEpoch(at),
    ];
    final known = {
      for (final (:day, name: _) in bangumi.values) dayNumber(day),
    };
    // A day in China has no time: AniList's, within a day of it, is exact.
    ({DateTime at, bool timed}) moment(DateTime day) {
      int apart(DateTime at) => (dayNumber(at) - dayNumber(day)).abs();
      // Not the time of an episode on the day before or after.
      bool own(DateTime at) =>
          apart(at) <= 1 &&
          !known.any((other) => (dayNumber(at) - other).abs() < apart(at));
      final near = minBy(times.where(own), apart);
      return near == null ? (at: day, timed: false) : (at: near, timed: true);
    }

    final missing = [
      for (final number in bangumi.keys.sorted((a, b) => a - b))
        if (number > (newest ?? 0))
          (number: number, moment: moment(bangumi[number]!.day)),
    ];
    final ahead = [
      for (final (:number, :moment) in missing)
        if (dayNumber(moment.at) >= today)
          (
            at: moment.at,
            timed: moment.timed,
            number: number,
            by: ReleaseWord.bangumi,
            chance: 1.0,
          ),
    ];
    final waited = missing.any(
      (e) =>
          (e.moment.timed
              ? e.moment.at.isBefore(from)
              : dayNumber(e.moment.at) < today) &&
          today - dayNumber(e.moment.at) <= 2,
    );
    // One far behind the show, such as one with dubs, has days of its own.
    final farBehind =
        {
          for (final (number: _, :moment) in missing)
            if (dayNumber(moment.at) < today) dayNumber(moment.at),
        }.length >
        4;
    if (!farBehind && (ahead.isNotEmpty || waited)) {
      return ReleaseOutlook(
        history: history,
        ahead: ahead,
        due: waited ? from : ahead.first.at,
      );
    }
    if (!undated && newest != null && newest >= bangumi.keys.max) {
      final other = byAniList();
      return other?.next == null ? nothingMore : other!;
    }
  }

  if (byAniList() case final told?) return told;

  final running = manga.status == Status.ongoing;
  if ((manga.isLocalArchive ?? false) ||
      !running &&
          (days.isEmpty ||
              !const [
                Status.unknown,
                Status.publishingFinished,
              ].contains(manga.status))) {
    return nothingMore;
  }
  if (days.isEmpty || history.atOnce) {
    return ReleaseOutlook(history: history, over: !running);
  }

  final rhythm = ReleaseRhythm(
    days,
    manga.itemType == ItemType.anime
        ? ReleaseHabits.shows
        : ReleaseHabits.books,
  );
  final guess = rhythm.ahead(today, outlookDays);
  final minute = history.minute;
  final expected = [
    for (final (i, chance) in guess.chances.indexed)
      if (chance >= .5) (today + i, chance),
  ];
  var sum = 0.0;
  final likely = guess.chances.indexWhere((chance) => (sum += chance) >= 1 / 3);
  final last = days.reversed.take(23);
  final gaps = [
    for (var i = max(1, days.length - 9); i < days.length; i++)
      days[i] - days[i - 1],
  ]..sort();
  return ReleaseOutlook(
    history: history,
    ahead: [
      for (final (i, (day, chance)) in expected.indexed)
        (
          at: dateOfDay(day, minute ?? 0),
          timed: minute != null,
          number: count(i),
          by: ReleaseWord.guess,
          chance: chance,
        ),
    ],
    over: expected.isEmpty && guess.running < .2,
    due: likely < 0 ? null : dateOfDay(today + likely, minute ?? 0),
    pattern: rhythm.pattern,
    kept: last.where(rhythm.keeps).length,
    of: last.length,
    everyDays: gaps.isEmpty ? null : gaps[gaps.length ~/ 2],
  );
}

/// The stated one, else the first chapter dated over a day ahead.
int? statedNextUpdate(MManga detail, {DateTime? now}) {
  now ??= DateTime.now();
  final today = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
  final stated = detail.nextUpdate;
  if (stated != null && stated >= today) return stated;
  final ahead = now.add(const Duration(days: 1)).millisecondsSinceEpoch;
  return detail.chapters
      ?.map((c) => int.tryParse(c.dateUpload ?? '') ?? 0)
      .where((at) => at > ahead)
      .minOrNull;
}
