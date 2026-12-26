import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';

/// What of one page's watching is written down: the place in the episode, the
/// time watched and the line in History. Never twice where nothing was played
/// in between: the older place would then win over what another device has
/// watched since.
class WatchRecord {
  /// Time watched, counted while it plays in sight or on a TV, until it is
  /// added to History.
  final Stopwatch watched = Stopwatch();

  /// Until the media has played, its position 0 is from a reload or a failed
  /// open, and not where the viewer is.
  bool reached = false;

  /// Where a saved word opened the episode: nothing is written until it has
  /// been played on from there.
  Duration? lookingFrom;
  static const _lookedFor = Duration(minutes: 1);

  /// Whether the episode has played at all, which History is told at once.
  bool _played = false;

  /// Where the place was last saved, and where History was last told.
  Duration? _saved, _told;

  void played(Duration position, AnimeStreamController controller) {
    if (position <= Duration.zero) return;
    reached = true;
    if (lookingFrom case final from?) {
      if ((position - from).abs() < _lookedFor) return;
      lookingFrom = null;
    }
    if (!_played) {
      _played = true;
      controller.setHistoryUpdate();
    }
  }

  // Paused, or shown again, it may stand a moment from where it was.
  static bool _isThere(Duration? written, Duration at) =>
      written != null && (at - written).abs() < const Duration(seconds: 2);

  /// The title's last-read time and History row are written when playback
  /// starts and, with [history], when the viewer pauses for good or leaves.
  void save(
    AnimeStreamController controller,
    Duration at,
    Duration? total, {
    required bool soundOnly,
    bool history = false,
  }) {
    if (!_played) return;
    if (!_isThere(_saved, at)) {
      _saved = at;
      controller.setCurrentPosition(
        at,
        total,
        save: true,
        soundOnly: soundOnly,
      );
    }
    if (history && !_isThere(_told, at)) {
      _told = at;
      controller.setHistoryUpdate(elapsedSeconds: watched.elapsed.inSeconds);
      watched.reset();
    }
  }

  /// The episode was over [at] there, which its controller wrote down.
  void ended(Duration at) {
    _saved = _told = at;
    watched.reset();
  }

  /// For another episode, played by the same page.
  void restart() {
    lookingFrom = null;
    _played = false;
    _saved = _told = null;
    watched
      ..reset()
      ..start();
  }
}
