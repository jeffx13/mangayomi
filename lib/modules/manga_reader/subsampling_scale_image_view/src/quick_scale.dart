/// A one-finger zoom: the finger of a double tap stays down and goes up to
/// zoom in, down to zoom out.
class QuickScale {
  double _lastY = 0;
  double _lastReach = -1;
  bool _zooming = false;

  /// Whether the finger has gone far enough to zoom.
  bool get zooming => _zooming;

  /// The finger came down at [y].
  void start(double y) {
    _lastY = y;
    _lastReach = -1;
    _zooming = false;
  }

  /// What to multiply the scale by with the finger now at [y], its drag begun
  /// at [from]; null while it has not gone far enough to zoom.
  double? step(double y, {required double from}) {
    final reach = (y - from).abs() * 2 + 20;
    if (_lastReach < 0) _lastReach = reach;
    final up = y < _lastY;
    final change = (1 - reach / _lastReach).abs() * 0.5;
    _lastY = y;
    _lastReach = reach;
    if (change <= 0.03 && !_zooming) return null;
    _zooming = true;
    return up ? 1 + change : 1 - change;
  }
}
