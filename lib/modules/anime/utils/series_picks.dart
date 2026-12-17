import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/anime/utils/audio_track_label.dart';
import 'package:media_kit/media_kit.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// The mpv property the skip button reads its length from, in seconds.
const introLengthProperty = 'user-data/current-anime/intro-length';

/// The number an mpv property holds, which a script may have set as text and
/// mpv then reads back in quotes.
int? readMpvNumber(String raw) =>
    num.tryParse(raw.trim().replaceAll('"', ''))?.round();

/// A subtitle or audio track picked in one episode, found again in another
/// by its title and language; [off] is no subtitles.
class TrackPick {
  const TrackPick({this.title, this.language, this.off = false});

  TrackPick.subtitle(SubtitleTrack track)
    : this(title: track.title, language: track.language, off: track.id == 'no');

  TrackPick.audio(AudioTrack track)
    : this(title: track.title, language: track.language);

  final String? title;
  final String? language;
  final bool off;

  static TrackPick? fromJson(Object? json) => json is! Map
      ? null
      : TrackPick(
          title: json['title'] as String?,
          language: json['language'] as String?,
          off: json['off'] == true,
        );

  Map<String, dynamic> toJson() => {
    if (off) 'off': true,
    if (title != null) 'title': title,
    if (language != null) 'language': language,
  };
}

/// The viewer's choices while watching a series: its other episodes (Next,
/// Previous, autoplay, or opened again) start with the same quality,
/// subtitles (or none), audio, skip length, comment delay and opening and
/// ending, and, while the app runs, speed and subtitle delay and speed. Another
/// series starts from the settings.
///
/// All but those last are kept in a file between runs ([load]); a change writes
/// it once the code that made it has finished, so a pick undone in the same
/// breath (a fallback after a failed stream) is never written.
class SeriesPicks extends ChangeNotifier {
  SeriesPicks() : _persist = false;
  SeriesPicks._persisted() : _persist = true;

  final bool _persist;

  String? _quality;
  TrackPick? _subtitle;
  TrackPick? _audio;
  int? _introLength;
  double _commentDelaySecs = 0;
  bool _skipOpening = false;
  bool _skipEnding = false;
  int _openingStart = 0;
  int _endingLength = defaultEndingLength;
  SkipShow? _show;

  static const defaultEndingLength = 90;

  double? speed;
  int? subDelayMs;
  double? subSpeed;

  String? get quality => _quality;
  set quality(String? v) => _change(() => _quality = v);

  TrackPick? get subtitle => _subtitle;
  set subtitle(TrackPick? v) => _change(() => _subtitle = v);

  TrackPick? get audio => _audio;
  set audio(TrackPick? v) => _change(() => _audio = v);

  int? get introLength => _introLength;
  set introLength(int? v) => _change(() => _introLength = v);

  /// How much later the comments show than their own times, in seconds;
  /// negative for earlier.
  double get commentDelaySecs => _commentDelaySecs;
  set commentDelaySecs(double v) => _change(() => _commentDelaySecs = v);

  /// Whether episodes AniSkip has no opening for have one at [openingStart],
  /// as long as the skip button goes.
  bool get skipOpening => _skipOpening;
  set skipOpening(bool v) => _change(() => _skipOpening = v);

  /// Where the opening starts, in seconds.
  int get openingStart => _openingStart;
  set openingStart(int v) => _change(() => _openingStart = v);

  /// Whether episodes AniSkip has no ending for end with one of
  /// [endingLength].
  bool get skipEnding => _skipEnding;
  set skipEnding(bool v) => _change(() => _skipEnding = v);

  /// How long before the end the ending starts, in seconds.
  int get endingLength => _endingLength;
  set endingLength(int v) => _change(() => _endingLength = v);

  /// The show to ask AniSkip about, once found or picked.
  SkipShow? get show => _show;
  set show(SkipShow? v) => _change(() => _show = v);

  void _change(void Function() set) {
    set();
    notifyListeners();
    if (_persist) _scheduleSave();
  }

  bool get _isEmpty =>
      _quality == null &&
      _subtitle == null &&
      _audio == null &&
      _introLength == null &&
      _commentDelaySecs == 0 &&
      !_skipOpening &&
      !_skipEnding &&
      _openingStart == 0 &&
      _endingLength == defaultEndingLength &&
      _show == null;

  Map<String, dynamic> _toJson() => {
    'quality': ?_quality,
    if (_subtitle != null) 'subtitle': _subtitle!.toJson(),
    if (_audio != null) 'audio': _audio!.toJson(),
    'introLength': ?_introLength,
    if (_commentDelaySecs != 0) 'commentDelaySecs': _commentDelaySecs,
    if (_skipOpening) 'skipOpening': true,
    if (_skipEnding) 'skipEnding': true,
    if (_openingStart != 0) 'openingStart': _openingStart,
    if (_endingLength != defaultEndingLength) 'endingLength': _endingLength,
    if (_show case final show?)
      'show': {'malId': show.malId, 'title': show.title},
  };

  SeriesPicks._fromJson(Map json) : _persist = true {
    _quality = json['quality'] as String?;
    _subtitle = TrackPick.fromJson(json['subtitle']);
    _audio = TrackPick.fromJson(json['audio']);
    _introLength = (json['introLength'] as num?)?.toInt();
    _commentDelaySecs = (json['commentDelaySecs'] as num?)?.toDouble() ?? 0;
    _skipOpening = json['skipOpening'] == true;
    _skipEnding = json['skipEnding'] == true;
    _openingStart = (json['openingStart'] as num?)?.toInt() ?? 0;
    _endingLength =
        (json['endingLength'] as num?)?.toInt() ?? defaultEndingLength;
    if (json['show'] case {
      'malId': final int malId,
      'title': final String title,
    }) {
      _show = (malId: malId, title: title);
    }
  }

  static final _bySeries = <int, SeriesPicks>{};
  static File? _file;
  static Future<void> _writing = Future.value();
  static bool _saveQueued = false;

  /// The choices for the series [seriesId]; an episode without a series gets
  /// a set that isn't kept.
  static SeriesPicks of(int? seriesId) => seriesId == null
      ? SeriesPicks()
      : _bySeries.putIfAbsent(seriesId, SeriesPicks._persisted);

  /// Reads the kept choices from [file], which later changes write back to;
  /// a missing or unreadable file is no choices.
  static Future<void> load(File file) async {
    _file = file;
    _bySeries.clear();
    try {
      final json = jsonDecode(await file.readAsString());
      if (json is! Map) return;
      for (final MapEntry(:key, :value) in json.entries) {
        final id = int.tryParse('$key');
        if (id == null || value is! Map) continue;
        try {
          _bySeries[id] = SeriesPicks._fromJson(value);
        } on TypeError {
          // One series' entry in the wrong shape leaves the others.
        }
      }
    } on PathNotFoundException {
      return;
    } catch (error, stack) {
      recordError(
        error,
        stack: stack,
        source: 'series_picks',
        level: LogLevel.warning,
      );
    }
  }

  /// Completes once what has changed so far is written.
  @visibleForTesting
  static Future<void> flush() => _writing;

  // One write waits at most, for the one under way: a slider changes its pick
  // many times a second.
  static void _scheduleSave() {
    if (_file == null || _saveQueued) return;
    _saveQueued = true;
    _writing = _writing.then((_) {
      _saveQueued = false;
      return _write();
    });
  }

  // Through a temporary file, so a kill mid-write leaves the last good one.
  static Future<void> _write() async {
    final file = _file!;
    final temporary = File('${file.path}.tmp');
    try {
      await temporary.writeAsString(
        jsonEncode({
          for (final MapEntry(:key, :value) in _bySeries.entries)
            if (!value._isEmpty) '$key': value._toJson(),
        }),
        flush: true,
      );
      await temporary.rename(file.path);
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'series_picks');
    }
  }
}

/// The video in [videos] with the [quality] picked for another episode, or
/// else the first.
vid.Video videoOfQuality(List<vid.Video> videos, String? quality) =>
    videos.firstWhere((v) => v.quality == quality, orElse: () => videos.first);

/// The index in [tracks] (each given as title and language) of the track
/// matching one picked in another episode, [title] in [language]: the same
/// title, else the same language; -1 for none.
int sameTrackIndex(
  List<({String? title, String? language})> tracks,
  String? title,
  String? language,
) {
  final wanted = title?.trim().toLowerCase() ?? '';
  if (wanted.isNotEmpty) {
    final i = tracks.indexWhere((t) => t.title?.trim().toLowerCase() == wanted);
    if (i >= 0) return i;
  }
  for (final name in [language, title]) {
    final i = tracks.indexWhere(
      (t) =>
          audioTrackLanguagesMatch(t.language, name) ||
          audioTrackLanguagesMatch(t.title, name),
    );
    if (i >= 0) return i;
  }
  return -1;
}
