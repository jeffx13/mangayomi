import 'dart:collection';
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

/// Gives the comments of [shown], which are in time order, their lanes for the
/// whole episode, so that a moment looks the same however the viewer got to
/// it. One that finds no lane free, or [most] (no limit at 0) on screen, is
/// left out.
///
/// A scrolling one crosses the [width] in [scrollSecs] however long it is, so
/// a longer one is faster: it waits until it cannot reach the one before it in
/// its lane.
List<PlacedDanmaku> placeDanmaku(
  List<Danmaku> shown, {
  required double width,
  required int lanes,
  required double scrollSecs,
  required int most,
  required double Function(Danmaku d) widthOf,
}) {
  final placed = <PlacedDanmaku>[];
  // The last one to scroll into each lane: when, and which part of its way
  // brings it all in.
  final came = List.filled(lanes, double.negativeInfinity);
  final part = List.filled(lanes, 0.0);
  // Until when each lane is stood in.
  final top = List.filled(lanes, double.negativeInfinity);
  final bottom = List.filled(lanes, double.negativeInfinity);
  // When those on screen leave it.
  final scrolling = Queue<double>(), standing = Queue<double>();

  for (final d in shown) {
    for (final leaving in [scrolling, standing]) {
      while (leaving.isNotEmpty && leaving.first <= d.time) {
        leaving.removeFirst();
      }
    }
    if (most > 0 && scrolling.length + standing.length >= most) continue;

    final own = widthOf(d);
    // Standing, one wider than the picture would be cut off at both ends.
    final scrolls = d.scrolls || own > width;
    final ownPart = own / (width + own);
    final until = d.mode == 4 ? bottom : top;
    bool free(int lane) => scrolls
        ? d.time - came[lane] >= scrollSecs * max(part[lane], ownPart)
        : until[lane] <= d.time;
    // The two lowest lanes are the subtitles'.
    var lane = !scrolls && d.mode == 4 ? 2 : 0;
    while (lane < lanes && !free(lane)) {
      lane++;
    }
    if (lane >= lanes) continue;

    if (scrolls) {
      came[lane] = d.time;
      part[lane] = ownPart;
      scrolling.add(d.time + scrollSecs);
    } else {
      until[lane] = d.time + danmakuStandSecs;
      standing.add(until[lane]);
    }
    placed.add(PlacedDanmaku(d, lane, scrolls: scrolls));
  }
  return placed;
}

/// The video's time, in seconds, between the player's reports of it, which
/// come a few dozen times a second and not quite evenly.
class VideoClock {
  double now = 0;
  double? _heard;

  /// The player says where the video is.
  void hear(double seconds) => _heard = seconds;

  /// [passed] seconds of video went by; none while it stands still. A report
  /// since then pulls the clock into step too gently to be seen, or after a
  /// seek sets it. Standing still, one about a frame off is passed over: it
  /// would twitch the picture just as it stops.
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
