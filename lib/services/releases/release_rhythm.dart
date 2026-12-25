import 'dart:math';
import 'dart:typed_data';

/// Learned from a year of real releases.
class ReleaseHabits {
  const ReleaseHabits._({
    required this.late,
    required this.early,
    required this.skip,
    required this.manner,
    required this.off,
    required this.turn,
    required this.classes,
  });

  /// From airing times on AniList.
  static const shows = ReleaseHabits._(
    late: [
      [.99938, .00046, .00008, .00004, .00003, .00001],
      [.89245, .06205, .02482, .01241, .00496, .00331],
      [.82959, .06817, .04338, .02789, .01859, .01238],
    ],
    early: .0006,
    skip: [.0137, .294, .49],
    manner: [.979, .007, .014],
    off: .0027,
    turn: .002,
    classes: [
      .9434, .0139, .0023, .0023, .0024, .0024, .0123, //
      .0069, .0025, .0023, .007, .0023,
    ],
  );

  /// From chapters on MangaDex.
  static const books = ReleaseHabits._(
    late: [
      [.91797, .06152, .01094, .00547, .00273, .00137],
      [.88944, .08834, .01212, .00606, .00242, .00162],
      [.26666, .35773, .15935, .10244, .06829, .04553],
    ],
    early: .03,
    skip: [.5903, .15, .1715],
    manner: [.249, .347, .404],
    off: .1285,
    turn: .0506,
    classes: [
      .1358, .0052, .0048, .0049, .0057, .0082, .0466, //
      .0339, .0091, .0125, .033, .7002,
    ],
  );

  /// By manner: odds of coming 0 to 5 days late, and of a day left out.
  final List<List<double>> late;
  final List<double> skip;
  final List<double> manner;

  /// The odds of a release a day ahead of its day.
  final double early;

  /// The odds of a gap no rhythm explains, and of a change of rhythm.
  final double off, turn;

  /// Weights: 1 to 7 weekdays, 2 to 4 weekly, monthly, every so many days.
  final List<double> classes;

  double _behind(int manner, int days) =>
      days < 0 ? early : late[manner][days] * (1 - early);
}

/// Monday is 1; every so many weeks, or a day of the month.
typedef ReleasePattern = ({Set<int> weekdays, int every, int? monthDay});

/// The odds that a release was the last one.
const _over = .02;

/// A gap longer than this counts as this long.
const _far = 400;

/// The gaps in days of the loose rhythms, and how much they vary.
const _means = [
  1.5, 2.5, 4.0, 6.0, 8.0, 11.0, 15.0, 21.0, 30.0, 42.0, 60.0, 90.0, 150.0, //
  250.0,
];
const _spreads = [.12, .3, .6, 1.0];

/// Weekdays, 2 to 4 weekly and monthly in three manners, then loose ones.
const _weekly = 127;
const _spanned = _weekly + 14 + 21 + 28;
const _dated = _spanned + 31;
const _rhythms = _dated * 3 + 14 * 4;

/// 1970 began on a Thursday; Monday is 0.
int _weekday(int day) => (day + 3) % 7;

/// A hidden Markov model: [_rhythms] rhythms a title may turn between.
class ReleaseRhythm {
  /// [days] are counted from 1970, each once, the first release first.
  ReleaseRhythm(this.days, ReleaseHabits habits)
    : _odds = _Odds.of(habits),
      _weights = Float64List(_rhythms) {
    for (var r = 0; r < _rhythms; r++) {
      _weights[r] = _odds.before[r] * _odds.falls(r, days.first);
    }
    _evenOut();
    for (var i = 1; i < days.length; i++) {
      _follow(days[i - 1], min(days[i] - days[i - 1], _far));
    }
  }

  final List<int> days;
  final _Odds _odds;

  final Float64List _weights;

  void _follow(int from, int gap) {
    final ReleaseHabits(:off, :turn) = _odds.habits;
    for (var r = 0; r < _rhythms; r++) {
      _weights[r] =
          ((1 - turn) * _weights[r] + turn * _odds.before[r]) *
          ((1 - off) * _odds.gap(r, from, gap) + off * _odds.any[gap]);
    }
    _evenOut();
  }

  void _evenOut() {
    final sum = _weights.fold(0.0, (sum, weight) => sum + weight);
    for (var r = 0; r < _rhythms; r++) {
      _weights[r] /= sum;
    }
  }

  /// [running] is the chance that anything more comes at all.
  ({List<double> chances, double running}) ahead(int today, int count) {
    final ReleaseHabits(:off, :turn) = _odds.habits;
    final last = days.last;
    final since = max(today - last, 1);
    final chances = List.filled(count, 0.0);
    if (since > _far) return (chances: chances, running: 0);

    var likely = [
      for (var r = 0; r < _rhythms; r++)
        (r, (1 - turn) * _weights[r] + turn * _odds.before[r]),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    likely = likely.take(60).toList();
    final kept = likely.fold(0.0, (sum, rhythm) => sum + rhythm.$2);

    var came = 0.0;
    for (var gap = 1; gap < since; gap++) {
      came += off * _odds.any[gap];
      for (final (r, weight) in likely) {
        came += (1 - off) * weight / kept * _odds.gap(r, last, gap);
      }
    }
    final silent = max(1 - came, 1e-12);
    final running = silent * (1 - _over) / (silent * (1 - _over) + _over);

    // Another one after it: the same rhythm, and not the end.
    final onward = (1 - off) * (1 - turn) * (1 - _over);
    final own = Float64List(count);
    for (final (r, weight) in likely) {
      for (var i = 0; i < count; i++) {
        final gap = today + i - last;
        var chance = gap < 1 || gap > _far
            ? 0.0
            : running /
                  silent *
                  (1 - off) *
                  weight /
                  kept *
                  _odds.gap(r, last, gap);
        for (var j = 0; j < i; j++) {
          if (own[j] > 1e-4) {
            chance += own[j] * onward * _odds.gap(r, today + j, i - j);
          }
        }
        chances[i] += own[i] = chance;
      }
    }
    for (var i = 0; i < count; i++) {
      final gap = today + i - last;
      if (gap >= 1 && gap <= _far) {
        chances[i] += running / silent * off * _odds.any[gap];
      }
    }
    return (chances: chances, running: running);
  }

  /// The days it keeps to, where one pattern is likelier than all others.
  late final ReleasePattern? pattern = switch (_likeliest) {
    null => null,
    final set when set < _weekly => (
      weekdays: {
        for (var day = 0; day < 7; day++)
          if ((set + 1) >> day & 1 == 1) day + 1,
      },
      every: 1,
      monthDay: null,
    ),
    final day when day < _spanned => (
      weekdays: {_phaseOf(day).$2 % 7 + 1},
      every: _phaseOf(day).$1 ~/ 7,
      monthDay: null,
    ),
    final day => (weekdays: const {}, every: 1, monthDay: day - _spanned + 1),
  };

  late final int? _likeliest = () {
    for (var p = 0; p < _dated; p++) {
      if (_weights[p * 3] + _weights[p * 3 + 1] + _weights[p * 3 + 2] > .5) {
        return p;
      }
    }
    return null;
  }();

  bool keeps(int day) => switch (_likeliest) {
    null => false,
    final p => _isMeant(p, day),
  };
}

bool _isMeant(int p, int day) {
  if (p < _weekly) return (p + 1) >> _weekday(day) & 1 == 1;
  if (p >= _spanned) return _slotOf(_monthOf(day), p - _spanned + 1) == day;
  final (span, phase) = _phaseOf(p);
  return (day + 3) % span == phase;
}

(int, int) _phaseOf(int p) {
  final phase = p - _weekly;
  return phase < 14
      ? (14, phase)
      : phase < 35
      ? (21, phase - 14)
      : (28, phase - 35);
}

final _monthStarts = [
  for (var month = 0; month < 200 * 12; month++)
    DateTime.utc(1970, 1 + month).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay,
];

int _monthOf(int day) {
  final guess = day ~/ 30.44;
  return _monthStarts[guess] > day
      ? guess - 1
      : _monthStarts[guess + 1] <= day
      ? guess + 1
      : guess;
}

/// The [date]th of [month], or its last day.
int _slotOf(int month, int date) =>
    min(_monthStarts[month] + date, _monthStarts[month + 1]) - 1;

class _Odds {
  _Odds._(this.habits);

  static final _made = <ReleaseHabits, _Odds>{};
  factory _Odds.of(ReleaseHabits habits) => _made[habits] ??= _Odds._(habits);

  final ReleaseHabits habits;

  /// The odds of each rhythm before anything is known of a title.
  late final Float64List before = () {
    const sizes = [7, 21, 35, 35, 21, 7, 1, 14, 21, 28, 31, 14 * 4];
    final odds = Float64List(_rhythms);
    for (var r = 0; r < _rhythms; r++) {
      final p = r ~/ 3;
      final kind = r >= _dated * 3
          ? 11
          : p < _weekly
          ? _bits(p + 1) - 1
          : p < _spanned
          ? 5 + _phaseOf(p).$1 ~/ 7
          : 10;
      odds[r] =
          habits.classes[kind] /
          sizes[kind] *
          (kind == 11 ? 1 : habits.manner[r % 3]);
    }
    return odds;
  }();

  /// A gap of any length, the shorter the likelier.
  late final Float64List any = _whole([
    0,
    for (var gap = 1; gap <= _far; gap++) 1 / (gap + 2),
  ]);

  double falls(int r, int day) {
    if (r >= _dated * 3) return 1;
    final p = r ~/ 3;
    var odds = 0.0;
    for (var behind = -1; behind <= 5; behind++) {
      if (_isMeant(p, day - behind)) odds += habits._behind(r % 3, behind);
    }
    return odds *
        (p < _weekly
            ? 7 / _bits(p + 1)
            : p < _spanned
            ? _phaseOf(p).$1
            : 30.44);
  }

  double gap(int r, int from, int gap) {
    if (r >= _dated * 3) return _loose[r - _dated * 3][gap];
    final p = r ~/ 3;
    final manner = r % 3;
    if (p < _weekly) return _onWeekdays(p + 1, manner, from, gap);
    // [turns] counts those after it up to the one [gap] days on.
    final int days, turns;
    if (p < _spanned) {
      final (span, phase) = _phaseOf(p);
      final since = (from + 4 - phase) % span + gap;
      turns = since ~/ span;
      days = since % span - 1;
    } else {
      final date = p - _spanned + 1;
      var month = _monthOf(from + gap + 1);
      if (_slotOf(month, date) > from + gap + 1) month--;
      var meant = _monthOf(from + 1);
      if (_slotOf(meant, date) > from + 1) meant--;
      turns = month - meant;
      days = from + gap - _slotOf(month, date);
    }
    if (turns < 1 || days > 5) return 0;
    return habits._behind(manner, days) *
        (1 - habits.skip[manner]) *
        _skipped[manner][turns - 1];
  }

  /// By set of weekdays, manner and gap, after a release on a Monday.
  late final _sets = [
    for (var set = 1; set <= _weekly; set++)
      for (var manner = 0; manner < 3; manner++) _setOdds(set, manner),
  ];

  /// From the second week on, each leaves out each of the set's days once more.
  double _onWeekdays(int set, int manner, int from, int gap) {
    final day = _weekday(from);
    final turned = (set >> day | set << 7 - day) & 127;
    final odds = _sets[(turned - 1) * 3 + manner];
    if (gap < 14) return odds[gap];
    return odds[gap % 7 + 7] * _skipped[manner][_bits(set) * (gap ~/ 7 - 1)];
  }

  late final _skipped = [
    for (final skip in habits.skip)
      Float64List.fromList([
        for (var days = 0; days <= _far; days++) pow(skip, days).toDouble(),
      ]),
  ];

  Float64List _setOdds(int set, int manner) {
    final skip = habits.skip[manner];
    // A release may have been meant for any day from 5 before to 1 after.
    final slots = [
      for (var day = -5; day < 16; day++)
        if (set >> day % 7 & 1 == 1) day,
    ];
    final odds = Float64List(14);
    for (final (i, meant) in slots.indexed) {
      if (meant > 1) break;
      var chance = habits._behind(manner, -meant) * (1 - skip);
      for (final slot in slots.skip(i + 1)) {
        for (var behind = -1; behind <= 5; behind++) {
          final gap = slot + behind;
          if (gap >= 1 && gap < 14) {
            odds[gap] += chance * habits._behind(manner, behind);
          }
        }
        chance *= skip;
      }
    }
    var sum = 0.0;
    final week = 1 - _skipped[manner][_bits(set)];
    for (var gap = 1; gap < 14; gap++) {
      sum += gap < 7 ? odds[gap] : odds[gap] / week;
    }
    for (var gap = 1; gap < 14; gap++) {
      odds[gap] /= sum;
    }
    return odds;
  }

  /// About so many days, give or take: lognormal, by the day.
  static final _loose = [
    for (final mean in _means)
      for (final spread in _spreads)
        _whole([
          0,
          for (var gap = 1; gap <= _far; gap++)
            max(
              1e-12,
              _normal((log(gap + .5) - log(mean)) / spread) -
                  _normal((log(gap - .5) - log(mean)) / spread),
            ),
        ]),
  ];
}

int _bits(int set) {
  var bits = 0;
  for (; set > 0; set &= set - 1) {
    bits++;
  }
  return bits;
}

Float64List _whole(List<double> odds) {
  final sum = odds.fold(0.0, (sum, chance) => sum + chance);
  return Float64List.fromList([for (final chance in odds) chance / sum]);
}

/// Abramowitz and Stegun 7.1.26, to seven digits.
double _normal(double x) {
  final z = x.abs() / sqrt2;
  final t = 1 / (1 + .3275911 * z);
  final tail =
      t *
      (.254829592 +
          t *
              (-.284496736 +
                  t * (1.421413741 + t * (-1.453152027 + t * 1.061405429)))) *
      exp(-z * z) /
      2;
  return x < 0 ? tail : 1 - tail;
}
