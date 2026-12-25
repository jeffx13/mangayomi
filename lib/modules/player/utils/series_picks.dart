import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/server_choice.dart';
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

/// Where a sleep timer was set that has run out, and where it stopped, each in
/// a file of the title.
typedef SleptMark = ({int file, Duration at, int endFile, Duration end});

/// The viewer's choices for a series, which its other episodes start with.
/// Written once the current task ends, so a pick undone at once never is.
class SeriesPicks extends ChangeNotifier {
  SeriesPicks() : _persist = false;
  SeriesPicks._persisted() : _persist = true;

  final bool _persist;

  String? _quality;
  bool? _sound;
  TrackPick? _subtitle;
  TrackPick? _audio;
  int? _audioDelayMs;
  int? _introLength;
  double _commentDelaySecs = 0;
  bool _skipOpening = false;
  bool _skipEnding = false;
  int _openingStart = 0;
  int _endingLength = defaultEndingLength;
  SkipShow? _show;

  static const defaultEndingLength = 90;

  double? _speed;
  int? _subDelayMs;
  double? _subSpeed;

  /// Null for the speed the settings have, as the two below for none.
  double? get speed => _speed;
  set speed(double? v) => _change(() => _speed = v);

  int? get subDelayMs => _subDelayMs;
  set subDelayMs(int? v) => _change(() => _subDelayMs = v);

  double? get subSpeed => _subSpeed;
  set subSpeed(double? v) => _change(() => _subSpeed = v);

  /// Whether the last file played was sound only, so that the next one opens
  /// that way before mpv has said.
  bool? get sound => _sound;
  set sound(bool? v) {
    if (v != _sound) _change(() => _sound = v);
  }

  SleptMark? _slept;

  SleptMark? get slept => _slept;
  set slept(SleptMark? v) => _change(() => _slept = v);

  String? get quality => _quality;
  set quality(String? v) => _change(() => _quality = v);

  TrackPick? get subtitle => _subtitle;
  set subtitle(TrackPick? v) => _change(() => _subtitle = v);

  TrackPick? get audio => _audio;
  set audio(TrackPick? v) => _change(() => _audio = v);

  /// Null for the delay the settings have, which other series start with.
  int? get audioDelayMs => _audioDelayMs;
  set audioDelayMs(int? v) => _change(() => _audioDelayMs = v);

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

  /// The show the viewer picked, which goes before a tracker's and before one
  /// found by name.
  SkipShow? get show => _show;
  set show(SkipShow? v) => _change(() {
    _show = v;
    _foundShow = null;
  });

  /// Subtitle files added by hand, by episode, copied beside the picks.
  final _added = <int, ({String name, String? title, String? language})>{};

  static Directory? get _addedDirectory =>
      _file == null ? null : Directory('${_file!.parent.path}/added_subtitles');

  /// The file added to [episode], if it is still there.
  SubtitleTrack? addedSubtitle(int? episode) {
    final added = _added[episode];
    final directory = _addedDirectory;
    if (added == null || directory == null) return null;
    final file = File('${directory.path}/${added.name}');
    if (!file.existsSync()) return null;
    return SubtitleTrack.uri(
      file.path,
      title: added.title,
      language: added.language,
    );
  }

  /// Keeps [bytes], the file of [track], for [episode].
  Future<void> keepSubtitle(
    int episode,
    List<int> bytes,
    SubtitleTrack track,
  ) async {
    final directory = _addedDirectory;
    if (!_persist || directory == null) return;
    // By its ending mpv knows what it is; an address may have none.
    final ending = RegExp(r'\.(ass|ssa|vtt|sub)$')
        .firstMatch(track.id.split('?').first.toLowerCase())
        ?.group(1);
    final name = '$episode.${ending ?? 'srt'}';
    await directory.create(recursive: true);
    await File('${directory.path}/$name').writeAsBytes(bytes, flush: true);
    _change(
      () => _added[episode] = (
        name: name,
        title: track.title,
        language: track.language,
      ),
    );
  }

  void forgetSubtitle(int? episode) {
    final added = _added[episode];
    final directory = _addedDirectory;
    if (added == null || directory == null) return;
    _change(() => _added.remove(episode));
    try {
      File('${directory.path}/${added.name}').deleteSync();
    } on FileSystemException {
      // Gone already, or held open, which the next file writes over.
    }
  }

  /// The server switched to, until the player closes; never written.
  String? heldServer;

  /// A show kept without saying who chose it, most often found by name: a
  /// linked tracker goes before it.
  SkipShow? get foundShow => _foundShow;
  SkipShow? _foundShow;
  set foundShow(SkipShow? v) {
    if (_show == null && v != _foundShow) _change(() => _foundShow = v);
  }

  void _change(void Function() set) {
    set();
    notifyListeners();
    if (_persist) _scheduleSave();
  }

  bool get _isEmpty =>
      _quality == null &&
      _sound == null &&
      _subtitle == null &&
      _audio == null &&
      _audioDelayMs == null &&
      _speed == null &&
      _slept == null &&
      _subDelayMs == null &&
      _subSpeed == null &&
      _introLength == null &&
      _commentDelaySecs == 0 &&
      !_skipOpening &&
      !_skipEnding &&
      _openingStart == 0 &&
      _endingLength == defaultEndingLength &&
      _show == null &&
      _foundShow == null &&
      _added.isEmpty;

  Map<String, dynamic> _toJson() => {
    'quality': ?_quality,
    'sound': ?_sound,
    if (_subtitle != null) 'subtitle': _subtitle!.toJson(),
    if (_audio != null) 'audio': _audio!.toJson(),
    'audioDelayMs': ?_audioDelayMs,
    'speed': ?_speed,
    if (_slept case final slept?)
      'slept': [
        slept.file,
        slept.at.inMilliseconds,
        slept.endFile,
        slept.end.inMilliseconds,
      ],
    'subDelayMs': ?_subDelayMs,
    'subSpeed': ?_subSpeed,
    'introLength': ?_introLength,
    if (_commentDelaySecs != 0) 'commentDelaySecs': _commentDelaySecs,
    if (_skipOpening) 'skipOpening': true,
    if (_skipEnding) 'skipEnding': true,
    if (_openingStart != 0) 'openingStart': _openingStart,
    if (_endingLength != defaultEndingLength) 'endingLength': _endingLength,
    if (_show ?? _foundShow case final show?)
      'show': {
        'malId': show.malId,
        'title': show.title,
        if (_show != null) 'picked': true,
      },
    if (_added.isNotEmpty)
      'added': {
        for (final MapEntry(:key, :value) in _added.entries)
          '$key': {
            'file': value.name,
            'title': ?value.title,
            'language': ?value.language,
          },
      },
  };

  SeriesPicks._fromJson(Map json) : _persist = true {
    _quality = json['quality'] as String?;
    _sound = json['sound'] as bool?;
    _subtitle = TrackPick.fromJson(json['subtitle']);
    _audio = TrackPick.fromJson(json['audio']);
    _audioDelayMs = (json['audioDelayMs'] as num?)?.toInt();
    _speed = (json['speed'] as num?)?.toDouble();
    if (json['slept'] case [
      final int file,
      final int at,
      final int endFile,
      final int end,
    ]) {
      _slept = (
        file: file,
        at: Duration(milliseconds: at),
        endFile: endFile,
        end: Duration(milliseconds: end),
      );
    }
    _subDelayMs = (json['subDelayMs'] as num?)?.toInt();
    _subSpeed = (json['subSpeed'] as num?)?.toDouble();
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
      if ((json['show'] as Map)['picked'] == true) {
        _show = (malId: malId, title: title);
      } else {
        _foundShow = (malId: malId, title: title);
      }
    }
    if (json['added'] case final Map added) {
      for (final MapEntry(:key, :value) in added.entries) {
        if ((int.tryParse('$key'), value) case (
          final int episode,
          {'file': final String name},
        )) {
          _added[episode] = (
            name: name,
            title: (value as Map)['title'] as String?,
            language: value['language'] as String?,
          );
        }
      }
    }
  }

  static final _bySeries = <int, SeriesPicks>{};

  /// Whether the last file of a source, by its id, was sound only.
  static final _bySource = <int, bool>{};

  /// How a title never played opens before mpv has said what it is.
  static bool? soundFrom(int? sourceId) => _bySource[sourceId];

  static void keepSound(int? sourceId, bool sound) {
    if (sourceId == null || _bySource[sourceId] == sound) return;
    _bySource[sourceId] = sound;
    _scheduleSave();
  }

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
    _bySource.clear();
    try {
      final json = jsonDecode(await file.readAsString());
      if (json is! Map) return;
      if (json['sources'] case final Map sources) {
        for (final MapEntry(:key, :value) in sources.entries) {
          if ((int.tryParse('$key'), value) case (
            final int source,
            final bool sound,
          )) {
            _bySource[source] = sound;
          }
        }
      }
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
          if (_bySource.isNotEmpty)
            'sources': _bySource.map((id, sound) => MapEntry('$id', sound)),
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

/// The video of the picked [quality], else the nearest by server, language
/// and height, else the first. A held [server] goes first.
vid.Video videoOfQuality(
  List<vid.Video> videos,
  String? quality, {
  String? server,
}) {
  final picked = quality == null ? null : videoLabel(quality);
  final held = [
    for (final video in videos)
      if (server != null && serverOf(video.quality) == server) video,
  ];
  vid.Video? find(List<vid.Video> among, bool Function(VideoLabel) like) =>
      among.where((v) => like(videoLabel(v.quality))).firstOrNull;
  bool language(VideoLabel l) => l.language == picked?.language;
  bool picture(VideoLabel l) => language(l) && l.height == picked?.height;
  // A name that says neither is like every other.
  final says = picked?.language != null || picked?.height != null;
  return held.where((v) => v.quality == quality).firstOrNull ??
      find(held, picture) ??
      find(held, language) ??
      held.firstOrNull ??
      videos.where((v) => v.quality == quality).firstOrNull ??
      (says
          ? find(videos, (l) => l.server == picked!.server && picture(l)) ??
                find(videos, picture)
          : null) ??
      videos.first;
}

/// The track of the same title, else of the same language; -1 for none.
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

/// The one of a source's separate sound [tracks] that is [pick], each named by
/// its label; null where none is, or nothing was picked.
vid.Track? pickedSourceAudio(List<vid.Track> tracks, TrackPick? pick) {
  if (pick == null) return null;
  final i = sameTrackIndex(
    [for (final t in tracks) (title: t.label, language: t.label)],
    pick.title,
    pick.language,
  );
  return i < 0 ? null : tracks[i];
}

/// The languages of [wanted], a comma list, the first one first.
Iterable<String> audioLanguagesOf(String wanted) => wanted
    .split(',')
    .map((l) => l.trim().toLowerCase())
    .where((l) => l.isNotEmpty && l != 'auto');

/// The one of a source's separate sound [tracks] labelled with the first of
/// [languages] that one of them has.
vid.Track? preferredSourceAudio(
  List<vid.Track> tracks,
  Iterable<String> languages,
) {
  for (final language in languages) {
    for (final track in tracks) {
      if (audioTrackLanguagesMatch(track.label, language)) return track;
    }
  }
  return null;
}

/// The one of a source's separate sound [tracks] a player starts with: the
/// [pick], else one in a language of [wanted], else the first.
vid.Track? startingSourceAudio(
  List<vid.Track> tracks,
  TrackPick? pick,
  String wanted,
) =>
    pickedSourceAudio(tracks, pick) ??
    preferredSourceAudio(tracks, audioLanguagesOf(wanted)) ??
    tracks.firstOrNull;
