enum TtsState { stopped, playing, paused }

/// The word being spoken, by its place in its paragraph.
class TtsWordProgress {
  final int paragraphIndex;
  final int startOffset;
  final int endOffset;
  const TtsWordProgress({
    required this.paragraphIndex,
    required this.startOffset,
    required this.endOffset,
  });
}

/// A text read aloud in one go, a chapter or a section of a book, and where
/// in it to start.
class SpeechPart {
  const SpeechPart(
    this.paragraphs, {
    this.index = 0,
    this.offset = 0,
    this.id,
    this.scope = '',
  });

  final List<String> paragraphs;

  /// The paragraph to start at, and the character in it.
  final int index;
  final int offset;

  /// Says which part it is, to whoever started it.
  final Object? id;

  /// What a cloud voice keeps its audio by.
  final String scope;
}
