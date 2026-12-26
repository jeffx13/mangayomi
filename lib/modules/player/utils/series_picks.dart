import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/services/series_memory.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/server_choice.dart';
import 'package:mangayomi/services/title_choices.dart';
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
  TrackPick? _second;
  int? _secondDelayMs;
  int? _audioDelayMs;
  int? _introLength;
  double _commentDelaySecs = 0;
  bool _skipOpening = false;
  bool _skipEnding = false;
  int _openingStart = 0;
  int _endingLength = defaultEndingLength;
  int _endingTail = 0;
  int? _elsewhere;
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

  /// The second subtitle line; null goes by the language set for learning.
  TrackPick? get second => _second;
  set second(TrackPick? v) => _change(() => _second = v);

  /// The second line's delay where it has a timing of its own.
  int? get secondDelayMs => _secondDelayMs;
  set secondDelayMs(int? v) => _change(() => _secondDelayMs = v);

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
  set endingLength(int v) => _change(() {
    _endingLength = v;
    // An ending that stops before it begins would skip nothing.
    if (v <= _endingTail) _endingTail = 0;
  });

  /// How long before the end the ending stops; 0 where it runs to the end.
  int get endingTail => _endingTail;
  set endingTail(int v) => _change(() => _endingTail = v);

  /// The times marked while watching, which the episode's other mark goes by;
  /// never written.
  ({int? episode, Duration? start, Duration? end})? openingMarks, endingMarks;

  /// The title of another source the next episodes come from, by its id.
  int? get elsewhere => _elsewhere;
  set elsewhere(int? v) {
    if (v != _elsewhere) _change(() => _elsewhere = v);
  }

  /// The title whose episodes come from the one of [id].
  static int? homeOf(int? id) => id == null
      ? null
      : _bySeries.entries
            .where((e) => e.value._elsewhere == id)
            .firstOrNull
            ?.key;

  /// The show the viewer picked, which goes before a tracker's and before one
  /// found by name.
  SkipShow? get show => _show;
  set show(SkipShow? v) => _change(() {
    _show = v;
    _series = null;
    _foundShow = null;
  });

  /// The one picked where it is no anime.
  SkipSeries? get series => _series;
  SkipSeries? _series;
  set series(SkipSeries? v) => _change(() {
    _series = v;
    _show = null;
    _foundShow = null;
  });

  /// Subtitle files added by hand, by episode, copied beside the picks.
  final _added = <int, ({String name, String? title, String? language})>{};

  /// Those of the second line.
  final _addedSecond =
      <int, ({String name, String? title, String? language})>{};

  static Directory? get _addedDirectory =>
      _file == null ? null : Directory('${_file!.parent.path}/added_subtitles');

  /// The file added to [episode], if it is still there.
  SubtitleTrack? addedSubtitle(int? episode, {bool second = false}) {
    final added = (second ? _addedSecond : _added)[episode];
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
    SubtitleTrack track, {
    bool second = false,
  }) async {
    final directory = _addedDirectory;
    if (!_persist || directory == null) return;
    // By its ending mpv knows what it is; an address may have none.
    final ending = RegExp(r'\.(ass|ssa|vtt|sub)$')
        .firstMatch(track.id.split('?').first.toLowerCase())
        ?.group(1);
    final name = '$episode${second ? '.2' : ''}.${ending ?? 'srt'}';
    await directory.create(recursive: true);
    await File('${directory.path}/$name').writeAsBytes(bytes, flush: true);
    _change(
      () => (second ? _addedSecond : _added)[episode] = (
        name: name,
        title: track.title,
        language: track.language,
      ),
    );
  }

  void forgetSubtitle(int? episode, {bool second = false}) {
    final files = second ? _addedSecond : _added;
    final added = files[episode];
    final directory = _addedDirectory;
    if (added == null || directory == null) return;
    _change(() => files.remove(episode));
    try {
      File('${directory.path}/${added.name}').deleteSync();
    } on FileSystemException {
      // Gone already, or held open, which the next file writes over.
    }
  }

  /// What the danmaku and subtitle searches, and an audiobook's text, keep for
  /// the series, each as it writes it.
  final _searches = <String, Map<String, dynamic>>{};
  static const _searchKinds = ['danmaku', 'subtitles', 'soundText'];

  Map<String, dynamic>? searched(String kind) => _searches[kind];
  void keepSearched(String kind, Map<String, dynamic>? value) => _change(
    () => value == null ? _searches.remove(kind) : _searches[kind] = value,
  );

  /// The server switched to, until the player closes; never written.
  String? heldServer;

  /// A show kept without saying who chose it, most often found by name: a
  /// linked tracker goes before it.
  SkipShow? get foundShow => _foundShow;
  SkipShow? _foundShow;
  set foundShow(SkipShow? v) {
    if (_show == null && v != _foundShow) _change(() => _foundShow = v);
  }

  /// When the choices that travel were last made or taken, in milliseconds.
  int? get changedAt => _changedAt;
  int? _changedAt;

  /// What is the series' wherever it is watched, as backups and sync carry it:
  /// all but what is true of this device or was found by itself.
  Map<String, dynamic> get choices {
    final json = _toJson()
      ..remove('at')
      ..remove('sound')
      ..remove('slept')
      ..remove('elsewhere')
      ..remove('added')
      ..remove('addedSecond');
    if (_show == null && _series == null) json.remove('show');
    for (final kind in _searchKinds) {
      json.remove(kind);
      if (_searches[kind] case final kept?) {
        final chosen = {...kept}
          ..remove('missed')
          ..remove('sites');
        final picked = _sitesOf(kept, picked: true);
        if (picked.isNotEmpty) chosen['sites'] = picked;
        if (chosen.keys.any((key) => key != 'season')) json[kind] = chosen;
      }
    }
    return json;
  }

  /// The shows of a search that were picked by hand, or those it found.
  static Map<String, dynamic> _sitesOf(Map? kept, {required bool picked}) => {
    for (final MapEntry(:key, :value)
        in (kept?['sites'] as Map? ?? const {}).entries)
      if ((value is Map && value['picked'] == true) == picked) '$key': value,
  };

  /// What this device found by itself for the same season stays beside what
  /// was chosen elsewhere.
  void _takeSearched(String kind, Map? theirs) {
    final mine = _searches[kind];
    final now = {...?theirs?.cast<String, dynamic>()};
    final found = _sitesOf(mine, picked: false);
    if (found.isNotEmpty &&
        (theirs == null || theirs['season'] == mine!['season'])) {
      now['season'] = mine!['season'];
      now['sites'] = {...found, ...?(now['sites'] as Map?)};
    }
    now.isEmpty ? _searches.remove(kind) : _searches[kind] = now;
  }

  /// Takes [choices] made elsewhere at [at] if they are the newer ones, or
  /// whatever they are with [replace]. [dated] is for those the other devices
  /// don't have yet.
  void takeChoices(Map choices, int at, {bool replace = false, int? dated}) {
    final mine = _changedAt ?? (this.choices.isEmpty ? -1 : 0);
    if (!replace && at <= mine) return;
    _readChoices(choices);
    for (final kind in _searchKinds) {
      _takeSearched(kind, choices[kind] as Map?);
    }
    _changedAt = dated ?? at;
    notifyListeners();
    if (_persist) _scheduleSave();
  }

  /// The series whose choices were made or taken since [floor], with them.
  static Map<int, SeriesPicks> changedSince(int floor) => {
    for (final MapEntry(:key, :value) in _bySeries.entries)
      if ((value._changedAt ?? 0) >= floor &&
          (value._changedAt != null || value.choices.isNotEmpty))
        key: value,
  };

  void _change(void Function() set) {
    final before = jsonEncode(choices);
    set();
    if (jsonEncode(choices) != before) {
      _changedAt = DateTime.now().millisecondsSinceEpoch;
    }
    notifyListeners();
    if (_persist) _scheduleSave();
  }

  bool get _isEmpty =>
      _quality == null &&
      _sound == null &&
      _subtitle == null &&
      _audio == null &&
      _second == null &&
      _secondDelayMs == null &&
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
      _endingTail == 0 &&
      _elsewhere == null &&
      _show == null &&
      _series == null &&
      _foundShow == null &&
      _changedAt == null &&
      _added.isEmpty &&
      _addedSecond.isEmpty &&
      _searches.isEmpty;

  Map<String, dynamic> _toJson() => {
    'at': ?_changedAt,
    'quality': ?_quality,
    'sound': ?_sound,
    if (_subtitle != null) 'subtitle': _subtitle!.toJson(),
    if (_audio != null) 'audio': _audio!.toJson(),
    if (_second != null) 'second': _second!.toJson(),
    'secondDelayMs': ?_secondDelayMs,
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
    if (_endingTail != 0) 'endingTail': _endingTail,
    'elsewhere': ?_elsewhere,
    if (_series case final series?)
      'show': {
        'imdb': series.imdb,
        'title': series.title,
        'film': series.film,
        'picked': true,
      }
    else if (_show ?? _foundShow case final show?)
      'show': {
        'malId': show.malId,
        'title': show.title,
        if (_show != null) 'picked': true,
      },
    ..._searches,
    if (_added.isNotEmpty) 'added': _files(_added),
    if (_addedSecond.isNotEmpty) 'addedSecond': _files(_addedSecond),
  };

  static Map<String, dynamic> _files(
    Map<int, ({String name, String? title, String? language})> files,
  ) => {
    for (final MapEntry(:key, :value) in files.entries)
      '$key': {
        'file': value.name,
        'title': ?value.title,
        'language': ?value.language,
      },
  };

  SeriesPicks._fromJson(Map json) : _persist = true {
    _changedAt = (json['at'] as num?)?.toInt();
    _readChoices(json);
    _sound = json['sound'] as bool?;
    _elsewhere = (json['elsewhere'] as num?)?.toInt();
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
    if (json['show'] case {
      'malId': final int malId,
      'title': final String title,
    }) {
      if ((json['show'] as Map)['picked'] != true) {
        _foundShow = (malId: malId, title: title);
      }
    }
    for (final kind in _searchKinds) {
      if (json[kind] case final Map kept) {
        _searches[kind] = kept.cast<String, dynamic>();
      }
    }
    for (final (name, files) in [
      ('added', _added),
      ('addedSecond', _addedSecond),
    ]) {
      if (json[name] case final Map added) {
        for (final MapEntry(:key, :value) in added.entries) {
          if ((int.tryParse('$key'), value) case (
            final int episode,
            {'file': final String file},
          )) {
            files[episode] = (
              name: file,
              title: (value as Map)['title'] as String?,
              language: value['language'] as String?,
            );
          }
        }
      }
    }
  }

  void _readChoices(Map json) {
    _quality = json['quality'] as String?;
    _subtitle = TrackPick.fromJson(json['subtitle']);
    _audio = TrackPick.fromJson(json['audio']);
    _second = TrackPick.fromJson(json['second']);
    _secondDelayMs = (json['secondDelayMs'] as num?)?.toInt();
    _audioDelayMs = (json['audioDelayMs'] as num?)?.toInt();
    _speed = (json['speed'] as num?)?.toDouble();
    _subDelayMs = (json['subDelayMs'] as num?)?.toInt();
    _subSpeed = (json['subSpeed'] as num?)?.toDouble();
    _introLength = (json['introLength'] as num?)?.toInt();
    _commentDelaySecs = (json['commentDelaySecs'] as num?)?.toDouble() ?? 0;
    _skipOpening = json['skipOpening'] == true;
    _skipEnding = json['skipEnding'] == true;
    _openingStart = (json['openingStart'] as num?)?.toInt() ?? 0;
    _endingLength =
        (json['endingLength'] as num?)?.toInt() ?? defaultEndingLength;
    _endingTail = (json['endingTail'] as num?)?.toInt() ?? 0;
    _show = null;
    _series = null;
    switch (json['show']) {
      case {
        'malId': final int malId,
        'title': final String title,
        'picked': true,
      }:
        _show = (malId: malId, title: title);
        _foundShow = null;
      case {'imdb': final String imdb, 'title': final String title} && final it:
        _series = (imdb: imdb, title: title, film: it['film'] == true);
        _foundShow = null;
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

  /// The episodes with a subtitle file added by hand.
  static List<int> get addedEpisodes => [
    for (final picks in _bySeries.values) ...{
      ...picks._added.keys,
      ...picks._addedSecond.keys,
    },
  ];

  /// After the library was replaced: what was kept under a number that is now
  /// another title's, or another episode's, goes.
  static void keepOnly({
    required bool Function(int id) title,
    required bool Function(int id) episode,
  }) {
    for (final id in _bySeries.keys.toList()) {
      final picks = _bySeries[id]!;
      final same = title(id);
      for (final added in picks._added.keys.toList()) {
        if (!same || !episode(added)) picks.forgetSubtitle(added);
      }
      for (final added in picks._addedSecond.keys.toList()) {
        if (!same || !episode(added)) {
          picks.forgetSubtitle(added, second: true);
        }
      }
      if (!same) _bySeries.remove(id);
      if (picks._elsewhere case final other? when !title(other)) {
        picks._elsewhere = null;
      }
    }
    _scheduleSave();
  }

  static File? _file;
  static Future<void> _writing = Future.value();
  static bool _saveQueued = false;

  /// The choices for the series [seriesId], or for the one its episodes stand
  /// in for; an episode without a series gets a set that isn't kept.
  static SeriesPicks of(int? seriesId) =>
      ofSource(homeOf(seriesId) ?? seriesId);

  /// Those of the title [id] alone: the quality and the server, which every
  /// source names in its own way, and what sync and backups carry for it.
  static SeriesPicks ofSource(int? id) => id == null
      ? SeriesPicks()
      : _bySeries.putIfAbsent(id, SeriesPicks._persisted);

  /// Reads the kept choices from [file], which later changes write back to;
  /// a missing or unreadable file is no choices.
  static Future<void> load(File file) async {
    TitleChoices.store = TitleChoices(
      changedSince: (since) => {
        for (final MapEntry(:key, :value) in changedSince(since).entries)
          key: (data: jsonEncode(value.choices), at: value.changedAt ?? 0),
      },
      take: (id, data, at) {
        if (jsonDecode(data) case final Map choices) {
          ofSource(id).takeChoices(choices, at);
        }
      },
    );
    _file = file;
    SeriesMemory.read = (series, kind) => of(series).searched(kind);
    SeriesMemory.write = (series, kind, value) =>
        of(series).keepSearched(kind, value);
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
