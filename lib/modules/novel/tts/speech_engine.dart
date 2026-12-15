/// A text to speak and the [scope] it belongs to, a chapter or a section,
/// which an engine that makes audio keeps it by.
typedef SpeechText = ({String text, String scope});

/// A voice read aloud speaks through: the system's or a cloud service's.
abstract interface class SpeechEngine {
  /// Speaks [text] from the character at [from], in [voice], the engine's own
  /// voice id, at [rate] (1.0 is the voice's normal pace) and [pitch] (1.0 is
  /// the voice's own). Completes true when [text] was read to its end and
  /// false when [stop], a newer [speak] or the system cut it off; throws
  /// [SpeechEngineError] when the engine cannot speak it. [onWord] gets the
  /// start and end offsets in [text] of each word as it is heard.
  Future<bool> speak(
    String text, {
    int from = 0,
    String scope = '',
    required String voice,
    required double rate,
    required double pitch,
    void Function(int start, int end)? onWord,
  });

  /// Pauses the current [speak], which [resume] carries on; false when the
  /// engine cannot, and the caller should stop and speak again instead.
  Future<bool> pause();

  /// Carries on the paused [speak]; false when there is none left to carry
  /// on, and the caller should speak again instead.
  Future<bool> resume();

  /// Ends the current [speak], which then completes false. Completes once
  /// the engine is quiet.
  Future<void> stop();

  /// The texts to be spoken next, in order and with the same voice, for an
  /// engine that makes them ahead, which takes as many as it wants.
  void prepare(
    Iterable<SpeechText> upcoming, {
    required String voice,
    required double rate,
    required double pitch,
  });

  /// Drops what was made for other scopes than [scopes].
  void retain(Set<String> scopes);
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
