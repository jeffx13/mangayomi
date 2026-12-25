/// Tells when a video that should be moving has stood still long enough to
/// say so, and to offer a way out at most once a minute.
class StallWatch {
  /// Both in seconds, one [tick] each.
  static const patience = 20, between = 60;

  Duration? _position;
  int _still = 0;
  int _sinceOffer = between;

  bool get stalled => _still >= patience;

  /// Whether an offer may be made now.
  bool get due => stalled && _sinceOffer >= between;

  /// Called once a second. [counts] is false while nothing should move: paused,
  /// sought, off screen.
  void tick({required bool counts, required Duration position}) {
    _sinceOffer++;
    _still = counts && position == _position ? _still + 1 : 0;
    _position = position;
  }

  void offered() => _sinceOffer = 0;

  /// Another video, which owes the last one's offers nothing.
  void reset() {
    _position = null;
    _still = 0;
    _sinceOffer = between;
  }
}
