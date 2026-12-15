/// A voice read aloud speaks through: the system's or a cloud service's.
abstract interface class SpeechEngine {
  /// Speaks [text] in [voice], the engine's own voice id, at [rate] (1.0 is
  /// the voice's normal pace) and [pitch] (1.0 is the voice's own). Completes
  /// true when [text] was read to its end and false when [stop] or a newer
  /// [speak] cut it off; throws [SpeechEngineError] when the engine cannot
  /// speak it. [onWord] gets the start and end offsets in [text] of each word
  /// as it is heard.
  Future<bool> speak(
    String text, {
    required String voice,
    required double rate,
    required double pitch,
    void Function(int start, int end)? onWord,
  });

  /// Pauses the current [speak], which [resume] carries on; false when the
  /// engine cannot, and the caller should stop and speak again instead.
  Future<bool> pause();

  Future<void> resume();

  /// Ends the current [speak], which then completes false.
  Future<void> stop();

  /// The texts likely to be spoken next, in order and with the same voice,
  /// for an engine that can prepare them ahead; replaces the last call's.
  void prepare(
    List<String> upcoming, {
    required String voice,
    required double rate,
    required double pitch,
  });
}

/// Why an engine could not speak.
class SpeechEngineError implements Exception {
  const SpeechEngineError(this.message, {this.fallback = true});

  final String message;

  /// Whether the system's voice should read on in its place (a lost network,
  /// a spent quota), rather than reading stop.
  final bool fallback;

  @override
  String toString() => message;
}
