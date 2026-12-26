import 'dart:math';

import 'package:collection/collection.dart';

/// A bullet comment, as an extension's `getDanmaku(url)` returns it:
/// `{time, text, mode?, color?, weight?, colorful?}`.
class Danmaku {
  /// Seconds into the episode.
  final double time;
  final String text;

  /// Bilibili's modes: 1-3 scroll, 4 bottom, 5 top, 6 reverse scroll. Higher
  /// ones are positioned or scripted, and are not shown.
  final int mode;

  /// 0xRRGGBB.
  final int color;

  /// Bilibili's 1-11, higher less likely spam. Null (an extension's 0) is never
  /// hidden.
  final int? weight;

  /// A paid gradient comment.
  final bool colorful;

  const Danmaku(
    this.time,
    this.text, {
    this.mode = 1,
    this.color = 0xFFFFFF,
    this.weight,
    this.colorful = false,
  });

  factory Danmaku.fromJson(Map json) => Danmaku(
    (json['time'] as num?)?.toDouble() ?? 0,
    '${json['text'] ?? ''}',
    mode: (json['mode'] as num?)?.toInt() ?? 1,
    color: ((json['color'] as num?)?.toInt() ?? 0xFFFFFF) & 0xFFFFFF,
    weight: switch ((json['weight'] as num?)?.toInt()) {
      0 => null,
      final w => w,
    },
    colorful: json['colorful'] == true,
  );

  Map<String, dynamic> toJson() => {
    'time': time,
    'text': text,
    if (mode != 1) 'mode': mode,
    if (color != 0xFFFFFF) 'color': color,
    if (weight != null) 'weight': weight,
    if (colorful) 'colorful': true,
  };

  bool get scrolls => mode <= 3 || mode == 6;

  /// The same comment at another [time].
  Danmaku at(double time) => Danmaku(
    time,
    text,
    mode: mode,
    color: color,
    weight: weight,
    colorful: colorful,
  );
}

class DanmakuOptions {
  bool enabled = true;
  int opacityPct = 80; // 10-100
  int fontScalePct = 100; // 50-200
  int speedPct = 100; // 25-400
  int areaPct = 85; // 10-100
  int maxOnScreen = 60; // 0-200, 0 for no limit
  int minWeight = 0; // 0-11
  bool bold = false;
  int outline = 1; // 0 none, 1 thin, 2 thick
  bool blockScroll = false;
  bool blockTop = false;
  bool blockBottom = false;
  bool blockColour = false;
  bool blockRepeat = true;

  /// Save a downloaded episode's comments next to it.
  bool download = false;

  DanmakuOptions();

  DanmakuOptions.fromJson(Map<String, dynamic> json) {
    enabled = json['enabled'] ?? enabled;
    opacityPct = json['opacityPct'] ?? opacityPct;
    fontScalePct = json['fontScalePct'] ?? fontScalePct;
    speedPct = json['speedPct'] ?? speedPct;
    areaPct = json['areaPct'] ?? areaPct;
    maxOnScreen = json['maxOnScreen'] ?? maxOnScreen;
    minWeight = json['minWeight'] ?? minWeight;
    bold = json['bold'] ?? bold;
    outline = json['outline'] ?? outline;
    blockScroll = json['blockScroll'] ?? blockScroll;
    blockTop = json['blockTop'] ?? blockTop;
    blockBottom = json['blockBottom'] ?? blockBottom;
    blockColour = json['blockColour'] ?? blockColour;
    blockRepeat = json['blockRepeat'] ?? blockRepeat;
    download = json['download'] ?? download;
  }

  Map<String, dynamic> toJson() => {
    'enabled': enabled,
    'opacityPct': opacityPct,
    'fontScalePct': fontScalePct,
    'speedPct': speedPct,
    'areaPct': areaPct,
    'maxOnScreen': maxOnScreen,
    'minWeight': minWeight,
    'bold': bold,
    'outline': outline,
    'blockScroll': blockScroll,
    'blockTop': blockTop,
    'blockBottom': blockBottom,
    'blockColour': blockColour,
    'blockRepeat': blockRepeat,
    'download': download,
  };
}

const _maxComments = 10000;
const _maxTextLength = 100;
const _repeatWindowSecs = 5.0;
final _controlChars = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');
final _spaces = RegExp(r'\s+');

/// In time order, without hidden types, overlong, low rated and repeats within
/// 5 s. Above 10000 the lowest rated go first, evenly over the episode.
List<Danmaku> filterDanmaku(List<Danmaku> all, DanmakuOptions o) {
  final kept = <Danmaku>[];
  for (final d in all) {
    if (d.mode < 1 || d.mode > 6) continue;
    if ((d.scrolls && o.blockScroll) ||
        (d.mode == 5 && o.blockTop) ||
        (d.mode == 4 && o.blockBottom)) {
      continue;
    }
    final text = d.text
        .replaceAll(_controlChars, '')
        .replaceAll(_spaces, ' ')
        .trim();
    if (text.isEmpty || text.length > _maxTextLength) continue;
    if (d.weight != null && d.weight! < o.minWeight) continue;
    kept.add(
      Danmaku(
        d.time,
        text,
        mode: d.mode,
        color: o.blockColour ? 0xFFFFFF : d.color,
        weight: d.weight,
        colorful: d.colorful && !o.blockColour,
      ),
    );
  }
  // Stable, so that comments of the same second keep the site's order.
  mergeSort(kept, compare: (a, b) => a.time.compareTo(b.time));

  var shown = kept;
  if (o.blockRepeat) {
    final shownAt = <String, double>{};
    shown = [];
    for (final d in kept) {
      final last = shownAt[d.text];
      if (last != null && d.time - last < _repeatWindowSecs) continue;
      shownAt[d.text] = d.time;
      shown.add(d);
    }
  }
  return _capByWeight(shown);
}

List<Danmaku> _capByWeight(List<Danmaku> sorted) {
  if (sorted.length <= _maxComments) return sorted;
  // An unrated comment counts as Bilibili's typical 10.
  int weightOf(Danmaku d) => d.weight ?? 10;
  final count = <int, int>{};
  for (final d in sorted) {
    count.update(weightOf(d), (n) => n + 1, ifAbsent: () => 1);
  }
  final weights = count.keys.toList()..sort((a, b) => b.compareTo(a));
  var above = 0, threshold = weights.last;
  for (final w in weights) {
    if (above + count[w]! >= _maxComments) {
      threshold = w;
      break;
    }
    above += count[w]!;
  }
  final room = _maxComments - above, tied = count[threshold]!;
  final out = <Danmaku>[];
  var seen = 0, taken = 0;
  for (final d in sorted) {
    final w = weightOf(d);
    if (w > threshold) {
      out.add(d);
    } else if (w == threshold) {
      if (taken < room && seen * room ~/ tied >= taken) {
        out.add(d);
        taken++;
      }
      seen++;
    }
  }
  return out;
}

/// How long a comment that stands at the top or bottom shows, in the video's
/// time.
const danmakuStandSecs = 5.0;

/// A comment and the lane it shows in: the rest of its place follows from the
/// video's time.
class PlacedDanmaku {
  const PlacedDanmaku(this.comment, this.lane, {required this.scrolls});

  final Danmaku comment;

  /// Counted from the top, or from the bottom for one that stands there.
  final int lane;

  /// Crosses the picture from right to left; the others stand in its middle.
  final bool scrolls;

  bool get atBottom => !scrolls && comment.mode == 4;
}

/// Lanes are given for the whole episode, so a moment looks the same however it
/// is reached. A longer comment scrolls faster, so it waits to not catch up.
class DanmakuPlacer {
  DanmakuPlacer({
    required this.width,
    required this.lanes,
    required this.scrollSecs,
    required this.most,
    required this.widthOf,
    this.repeats = true,
  }) : _scrolled = List.generate(lanes, (_) => []),
       _top = List.generate(lanes, (_) => []),
       _bottom = List.generate(lanes, (_) => []);

  final double width, scrollSecs;
  final int lanes, most;
  final double Function(Danmaku d) widthOf;

  /// Whether the same text may show twice within a few seconds.
  final bool repeats;

  /// In time order.
  final placed = <PlacedDanmaku>[];

  // In each lane, in time order: when each came, and which part of its way
  // brings it all in; and since when it is stood in.
  final List<List<(double, double)>> _scrolled;
  final List<List<double>> _top, _bottom;
  // When those placed came, apart by how long they stay.
  final _scrolling = <double>[], _standing = <double>[];
  final _seen = <(double, String, int)>{};
  final _said = <String, List<double>>{};

  /// Places what is new among [shown], which is in time order, around what is
  /// already placed: that never moves, whenever the rest arrives.
  void add(List<Danmaku> shown) {
    final fresh = <PlacedDanmaku>[];
    for (final d in shown) {
      if (!_seen.add((d.time, d.text, d.mode))) continue;
      if (!repeats && _repeats(d)) continue;
      final onScreen =
          _within(_scrolling, d.time, scrollSecs) +
          _within(_standing, d.time, danmakuStandSecs);
      if (most > 0 && onScreen >= most) continue;

      final own = widthOf(d);
      // Standing, one wider than the picture would be cut off at both ends.
      final scrolls = d.scrolls || own > width;
      final ownPart = own / (width + own);
      final stood = d.mode == 4 ? _bottom : _top;
      bool free(int lane) {
        if (!scrolls) {
          final times = stood[lane];
          final at = lowerBound(times, d.time);
          return (at == 0 || times[at - 1] + danmakuStandSecs <= d.time) &&
              (at == times.length || d.time + danmakuStandSecs <= times[at]);
        }
        final came = _scrolled[lane];
        final at = _after(came, d.time);
        bool apart((double, double) other) =>
            (d.time - other.$1).abs() >= scrollSecs * max(other.$2, ownPart);
        return (at == 0 || apart(came[at - 1])) &&
            (at == came.length || apart(came[at]));
      }

      // The two lowest lanes are the subtitles'.
      var lane = !scrolls && d.mode == 4 ? 2 : 0;
      while (lane < lanes && !free(lane)) {
        lane++;
      }
      if (lane >= lanes) continue;

      if (scrolls) {
        _scrolled[lane].insert(_after(_scrolled[lane], d.time), (
          d.time,
          ownPart,
        ));
        _insert(_scrolling, d.time);
      } else {
        _insert(stood[lane], d.time);
        _insert(_standing, d.time);
      }
      (_said[d.text] ??= []).add(d.time);
      fresh.add(PlacedDanmaku(d, lane, scrolls: scrolls));
    }
    if (fresh.isEmpty) return;
    final inOrder =
        placed.isEmpty || placed.last.comment.time <= fresh.first.comment.time;
    placed.addAll(fresh);
    if (!inOrder) {
      mergeSort(
        placed,
        compare: (a, b) => a.comment.time.compareTo(b.comment.time),
      );
    }
  }

  bool _repeats(Danmaku d) => (_said[d.text] ?? const []).any(
    (time) => (d.time - time).abs() < _repeatWindowSecs,
  );

  static int _after(List<(double, double)> came, double time) {
    var low = 0, high = came.length;
    while (low < high) {
      final mid = (low + high) >> 1;
      came[mid].$1 <= time ? low = mid + 1 : high = mid;
    }
    return low;
  }

  static void _insert(List<double> times, double time) =>
      times.isEmpty || times.last <= time
      ? times.add(time)
      : times.insert(lowerBound(times, time), time);

  /// How many of [times] are still on screen at [time].
  static int _within(List<double> times, double time, double stays) {
    var from = lowerBound(times, time - stays);
    while (from < times.length && times[from] + stays <= time) {
      from++;
    }
    var to = from;
    while (to < times.length && times[to] <= time) {
      to++;
    }
    return to - from;
  }
}

/// The video's time, in seconds, between the player's reports of it, which
/// come a few dozen times a second and not quite evenly.
class VideoClock {
  double now = 0;
  double? _heard;

  /// The player says where the video is.
  void hear(double seconds) => _heard = seconds;

  /// A report pulls the clock into step unseen, a seek sets it. Standing still,
  /// a difference of about a frame is passed over: it would twitch the picture.
  void step(double passed) {
    now += passed;
    final heard = _heard;
    if (heard == null) return;
    _heard = null;
    final off = heard - now;
    if (off.abs() > (passed > 0 ? 0.5 : 0.1)) {
      now = heard;
    } else if (passed > 0) {
      now += off * 0.05;
    }
  }
}
