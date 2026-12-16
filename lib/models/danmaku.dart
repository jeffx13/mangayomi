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

  /// Bilibili's 1-11 rating; higher is less likely to be spam. Null when the
  /// site has no rating (an extension's 0 means the same), which Hide spam
  /// never hides.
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
}

/// The viewer's danmaku settings, with AoWave's names, ranges and defaults.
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

/// The comments the overlay shows from [all], in time order, by AoWave's
/// rules: hidden types, overlong text, low ratings and repeats within 5 s
/// are dropped, and above 10000 the lowest rated go first, spread evenly
/// over the episode.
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

/// Walks a time-sorted comment list along the video's clock: each call to
/// [advance] hands over the comments that came due, and a seek, or a gap in
/// the clock's events, starts over with those on screen at the new time.
class DanmakuCursor {
  static const _unsynced = -1e9;

  List<Danmaku> _shown = const [];
  int _next = 0;
  double _last = _unsynced;
  double _delay = 0;

  /// Seconds the comments show later than their own times (earlier when
  /// negative); changing it starts over at the next [advance].
  double get delay => _delay;
  set delay(double seconds) {
    if (seconds == _delay) return;
    _delay = seconds;
    unsync();
  }

  /// Swaps the list, keeping the place the clock is at.
  void setShown(List<Danmaku> shown) {
    _shown = shown;
    _next = _firstAfter(_last);
  }

  /// The next [advance] resyncs, whatever the clock says.
  void unsync() => _last = _unsynced;

  /// [clock] is the video's position in seconds. [clear] runs on a resync;
  /// [add] runs for each due comment, with the share of its [scrollSecs] (or
  /// [staticSecs], for one that stands still) that has passed, unless [cap]
  /// is above 0 and [onScreen] is at it.
  void advance(
    double clock, {
    required double scrollSecs,
    required double staticSecs,
    required int cap,
    required int Function() onScreen,
    required void Function() clear,
    required void Function(Danmaku d, double elapsed) add,
  }) {
    final now = clock - _delay;
    if (now < _last || now - _last > 2) {
      clear();
      _next = _firstAfter(now - max(scrollSecs, staticSecs));
    }
    for (; _next < _shown.length && _shown[_next].time <= now; _next++) {
      final d = _shown[_next];
      final elapsed = (now - d.time) / (d.scrolls ? scrollSecs : staticSecs);
      if (elapsed >= 1 || (cap > 0 && onScreen() >= cap)) continue;
      add(d, elapsed);
    }
    _last = now;
  }

  int _firstAfter(double seconds) {
    var lo = 0, hi = _shown.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (_shown[mid].time <= seconds) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }
}
