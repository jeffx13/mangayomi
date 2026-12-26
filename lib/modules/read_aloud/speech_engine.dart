/// A text to speak and the [scope] it belongs to, a chapter or a section,
/// which an engine that makes audio keeps it by; [quoted] for dialogue that
/// has a voice of its own.
typedef SpeechText = ({String text, String scope, bool quoted});

/// A voice read aloud speaks through: the system's or a cloud service's.
abstract interface class SpeechEngine {
  /// [rate] and [pitch] 1.0 are the voice's own; [onWord] gets offsets in
  /// [text]. False when cut off; throws [SpeechEngineError].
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

  /// The texts to be spoken next, in order, for an engine that makes them
  /// ahead, which takes as many as it wants; the quoted ones in [quoteVoice],
  /// which is null when this engine does not speak them.
  void prepare(
    Iterable<SpeechText> upcoming, {
    required String voice,
    String? quoteVoice,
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
