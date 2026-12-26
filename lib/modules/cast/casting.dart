/// Casting the player's video to a TV: Chromecast and Google TV over the Cast
/// protocol, AirPlay through iOS.
library;

/// A Chromecast or Google TV found on the network.
class CastDevice {
  const CastDevice({
    required this.id,
    required this.name,
    required this.host,
    this.port = 8009,
    this.model,
  });

  final String id;
  final String name;
  final String host;
  final int port;
  final String? model;

  @override
  bool operator ==(Object other) =>
      other is CastDevice &&
      other.id == id &&
      other.name == name &&
      other.host == host &&
      other.port == port;

  @override
  int get hashCode => Object.hash(id, name, host, port);
}

/// A subtitle file offered with a video, as the TV loads it.
class CastTextTrack {
  const CastTextTrack({required this.url, required this.name});

  final String url;
  final String name;
}

/// What a TV is told to load.
class CastLoad {
  const CastLoad({
    required this.url,
    required this.contentType,
    this.title = '',
    this.subtitle = '',
    this.fragmentedMp4 = false,
    this.tracks = const [],
    this.track,
    this.sound = false,
  });

  final String url;
  final String contentType;
  final String title;
  final String subtitle;

  /// The stream's segments are fragmented MP4 rather than MPEG-TS, which a
  /// Chromecast may need telling.
  final bool fragmentedMp4;

  final List<CastTextTrack> tracks;

  /// The one of [tracks] shown, or none.
  final int? track;

  /// Sound alone.
  final bool sound;

  CastLoad asFragmentedMp4() => CastLoad(
    url: url,
    contentType: contentType,
    title: title,
    subtitle: subtitle,
    fragmentedMp4: true,
    tracks: tracks,
    track: track,
    sound: sound,
  );
}

/// How far the TV is with what it was given.
class CastStatus {
  const CastStatus({
    this.position = Duration.zero,
    this.duration,
    this.playing = false,
    this.buffering = false,
  });

  final Duration position;
  final Duration? duration;
  final bool playing;
  final bool buffering;
}

sealed class CastEvent {
  const CastEvent();
}

class CastProgress extends CastEvent {
  const CastProgress(this.status);
  final CastStatus status;
}

/// The video played to its end.
class CastFinished extends CastEvent {
  const CastFinished();
}

/// The TV's volume was changed, as with its own remote.
class CastVolumeChanged extends CastEvent {
  const CastVolumeChanged();
}

enum CastEnd {
  /// Stopped from the TV, or another app or device took it.
  stopped,

  /// The connection went: the TV left, or this device left the network.
  lost,

  /// The TV gave up on the video.
  unplayable,
}

class CastEnded extends CastEvent {
  const CastEnded(this.reason);
  final CastEnd reason;
}

/// A TV that could not be given the video.
class CastException implements Exception {
  const CastException(this.message, {this.unplayable = false});
  final String message;

  /// The TV answered and refused the video, rather than not answering.
  final bool unplayable;

  @override
  String toString() => 'CastException: $message';
}

/// A TV being cast to.
abstract interface class CastTarget {
  String get name;
  Stream<CastEvent> get events;

  /// Completes once the TV plays or holds [load]; throws [CastException].
  Future<void> load(
    CastLoad load, {
    Duration start = Duration.zero,
    bool play = true,
  });
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration to);

  /// How fast it plays, 1 for the usual.
  Future<void> setRate(double rate);

  /// Whether it plays at another speed than the usual.
  bool get takesRate;

  /// From 0 to 1; null where the app does not set it, as on AirPlay, where
  /// the device's own buttons do.
  double? get volume;
  Future<void> setVolume(double volume);

  /// Shows that one of the loaded tracks, or none.
  Future<void> showTrack(int? index);

  /// Lets the TV go, ending what it plays with [stopPlayback].
  Future<void> close({bool stopPlayback = true});
}

/// What plays in the player's place, as on a TV.
abstract interface class RemotePlayback {
  bool get playing;
  Duration get position;
  Duration? get duration;
  double get rate;
  void play();
  void pause();
  void toggle();
  void seek(Duration to);
  void skip(Duration by);
  void setSpeed(double speed);
}
