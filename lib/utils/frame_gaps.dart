/// Gives way every few milliseconds of a long loop on the app's thread, so
/// that a frame can come in between.
class FrameGaps {
  final _slice = Stopwatch()..start();

  Future<void> leave() async {
    if (_slice.elapsedMilliseconds < 3) return;
    await Future<void>.delayed(Duration.zero);
    _slice.reset();
  }
}
