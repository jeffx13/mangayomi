/// A part of an episode that a viewer may not want to see every time.
enum SkipPart { opening, ending, recap }

/// The show AniSkip is asked about, by its id on MyAnimeList.
typedef SkipShow = ({int malId, String title});

/// A series or [film] that is no anime, by its id at IMDb.
typedef SkipSeries = ({String imdb, String title, bool film});

/// Where a [part] is. A [mixed] one only the viewer skips: the story goes on
/// under the song.
typedef SkipSpan = ({SkipPart part, Duration start, Duration end, bool mixed});

/// The parts AniSkip's [answer] has for an episode of [length]; a song on its
/// own goes before one over the story.
List<SkipSpan> readSkipTimes(Object? answer, Duration length) {
  if (answer case {'found': false}) return const [];
  if (answer is! Map || answer['results'] is! List) {
    throw FormatException('Not a list of skip times', '$answer');
  }
  final spans = <SkipPart, SkipSpan>{};
  for (final (type, part, mixed) in const [
    ('op', SkipPart.opening, false),
    ('ed', SkipPart.ending, false),
    ('recap', SkipPart.recap, false),
    ('mixed-op', SkipPart.opening, true),
    ('mixed-ed', SkipPart.ending, true),
  ]) {
    for (final result in answer['results'] as List) {
      if (result
          case {
            'skipType': final String its,
            'interval': {'startTime': final num from, 'endTime': final num to},
          }
          when its == type) {
        final start = Duration(milliseconds: (from * 1000).round());
        var end = Duration(milliseconds: (to * 1000).round());
        if (end > length) end = length;
        if (start >= end) continue;
        spans[part] ??= (part: part, start: start, end: end, mixed: mixed);
      }
    }
  }
  return [...spans.values];
}

/// The parts of an episode of [length] by what viewers marked, first of all
/// what TheIntroDB says in [agreed], then IntroDB's [marked]. A [film] was
/// marked in the length it is known by: a longer cut ends as much later.
List<SkipSpan> readMarkedTimes(
  Object? agreed,
  Object? marked,
  Duration length, {
  Duration? film,
}) {
  // Films are known by whole minutes, and some copies begin with a logo more.
  final known = film != null && length - film > const Duration(minutes: 2)
      ? film
      : length;
  final spans = <SkipPart, SkipSpan>{};
  void add(SkipPart part, Object? from, Object? to) {
    Duration? at(Object? ms) =>
        ms is num ? Duration(milliseconds: ms.round()) : null;
    final start = at(from) ?? Duration.zero;
    var end = at(to) ?? known;
    if (end > known) end = known;
    // Else it was marked in another cut, or another show.
    final fits = part == SkipPart.ending
        ? start * 2 >= known
        : end * 2 <= known;
    if (!fits || end - start < const Duration(seconds: 5)) return;
    final later = part == SkipPart.ending ? length - known : Duration.zero;
    spans[part] ??= (
      part: part,
      start: start + later,
      end: end + later,
      mixed: false,
    );
  }

  if (agreed is Map) {
    for (final (name, part) in const [
      ('intro', SkipPart.opening),
      ('credits', SkipPart.ending),
      ('recap', SkipPart.recap),
    ]) {
      for (final said in agreed[name] as List? ?? const []) {
        if (said is Map) add(part, said['start_ms'], said['end_ms']);
      }
    }
  }
  if (marked is Map) {
    for (final (name, part) in const [
      ('intro', SkipPart.opening),
      ('outro', SkipPart.ending),
      ('recap', SkipPart.recap),
    ]) {
      if (marked[name] case final Map said) {
        add(part, said['start_ms'], said['end_ms']);
      }
    }
  }
  return [...spans.values];
}

/// What was [found] for an episode, else the show's own [opening] and [ending].
/// A clip that one of the show's own would be half of keeps it.
List<SkipSpan> episodeSkips(
  List<SkipSpan> found,
  Duration length, {
  (Duration, Duration)? opening,
  Duration? ending,
  Duration endingTail = Duration.zero,
}) {
  SkipSpan? own(SkipPart part, Duration start, Duration takes) =>
      takes <= Duration.zero ||
          takes * 2 >= length ||
          start + takes > length ||
          found.any((s) => s.part == part)
      ? null
      : (part: part, start: start, end: start + takes, mixed: false);
  return [
    ...found,
    if (opening case (final start, final takes))
      ?own(SkipPart.opening, start, takes),
    if (ending != null)
      ?own(SkipPart.ending, length - ending, ending - endingTail),
  ];
}

/// Whether nothing worth staying for follows [span] in an episode of [length].
bool runsToEnd(SkipSpan span, Duration length) =>
    span.part == SkipPart.ending &&
    length - span.end <= const Duration(seconds: 5);

/// Says what to skip as one episode plays. A part is skipped by itself only
/// once: gone back into, it plays.
class SkipGuide {
  List<SkipSpan> spans = const [];
  final _passed = <SkipPart>{};
  SkipPart? _leaving;
  SkipPart? _staying;

  SkipSpan? _at(Duration position) {
    for (final span in spans) {
      if (position >= span.start && position < span.end) return span;
    }
    return null;
  }

  /// The part at [position] to skip now, being [automatic], or else the one
  /// to offer. Neither while the player is still on its way out of a part.
  ({SkipSpan? skip, SkipSpan? offer}) follow(
    Duration position, {
    required bool automatic,
  }) {
    final span = _at(position);
    if (span?.part != _leaving) _leaving = null;
    if (span?.part != _staying) _staying = null;
    if (span == null || _leaving != null) return (skip: null, offer: null);
    return automatic &&
            !span.mixed &&
            span.part != _staying &&
            !_passed.contains(span.part)
        ? (skip: span, offer: null)
        : (skip: null, offer: span);
  }

  /// [span] is being skipped.
  void leave(SkipSpan span) {
    _passed.add(span.part);
    _leaving = span.part;
  }

  /// [part] is no longer skipped by itself in this episode.
  void keep(SkipPart part) => _passed.add(part);

  /// Stays in the part at [position], whose times were just set there, until
  /// it is left.
  void stayAt(Duration position) => _staying = _at(position)?.part;

  /// Where an episode of [length] is over: at the start of an ending that is
  /// to be skipped by itself and that nothing follows.
  Duration endOf(Duration length, {required bool automatic}) {
    if (!automatic || _passed.contains(SkipPart.ending)) return length;
    for (final span in spans) {
      if (!span.mixed && runsToEnd(span, length)) return span.start;
    }
    return length;
  }
}

/// Where a part that goes from [start] to [end] is once the viewer marks [at]
/// as its beginning or, with [isStart] false, its end. [markedStart] and
/// [markedEnd] are what was marked before in this file; an end marked before
/// the start puts the two right.
(Duration, Duration) markedSpan({
  required Duration start,
  required Duration end,
  required Duration at,
  required Duration length,
  required bool isStart,
  Duration? markedStart,
  Duration? markedEnd,
}) {
  (Duration, Duration) sorted(Duration a, Duration b) =>
      a <= b ? (a, b) : (b, a);
  if (isStart) {
    if (markedEnd != null) return sorted(at, markedEnd);
    // The part keeps how long it was, or an ending where it stops.
    final stops = at + (end - start);
    if (end >= length || stops > length) return (at, at < end ? end : length);
    return (at, stops);
  }
  if (markedStart == null && at <= start) {
    // Nothing says where it begins: it keeps how long it was.
    final from = at - (end - start);
    return (from.isNegative ? Duration.zero : from, at);
  }
  return sorted(markedStart ?? start, at);
}
