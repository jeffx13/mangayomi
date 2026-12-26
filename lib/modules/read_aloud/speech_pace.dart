import 'package:mangayomi/modules/read_aloud/sentences.dart';

/// How fast a voice says a text, measured from what was heard of it.
class SpeechPace {
  SpeechPace(this._now);

  /// The clock the voice's reading is timed by.
  final DateTime Function() _now;

  /// What a voice says a second at its normal pace, in [speechLength], until
  /// some of this one has been heard.
  static const _usualPace = 14.0;

  /// What was heard of this voice, and how long it took at its normal pace.
  double _heardLength = 0, _heardSeconds = 0;
  ({int offset, DateTime at})? _mark; // what is measured next starts here

  /// Forgets what was heard: another voice speaks.
  void forget() => _heardLength = _heardSeconds = 0;

  /// A pause or a move cut in: what comes next is not measured from before.
  void cut() => _mark = null;

  /// Counts what was heard from the last call to [offset] of [paragraph], at
  /// [speed] times the normal pace.
  void heard(String paragraph, int offset, double speed) {
    final mark = _mark;
    final now = _now();
    _mark = (offset: offset, at: now);
    if (mark == null || offset <= mark.offset) return;
    _heardLength += speechLength(paragraph, mark.offset, offset);
    _heardSeconds += now.difference(mark.at).inMicroseconds / 1e6 * speed;
    // The last minute or so counts for most.
    if (_heardSeconds > 60) {
      _heardLength /= 2;
      _heardSeconds /= 2;
    }
  }

  /// Counts an utterance heard whole, from [offset] of [paragraph] at [from]
  /// to [end] now.
  void heardWhole(
    String paragraph,
    int offset,
    int end,
    DateTime from,
    double speed,
  ) {
    _mark = (offset: offset, at: from);
    heard(paragraph, end, speed);
  }

  /// What the voice says a second at [speed], in [speechLength].
  double perSecond(double speed) =>
      speed * (_heardSeconds < 2 ? _usualPace : _heardLength / _heardSeconds);
}
