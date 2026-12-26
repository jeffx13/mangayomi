import 'dart:math' as math;

import 'package:mangayomi/modules/read_aloud/sentences.dart';
import 'package:mangayomi/modules/read_aloud/speech_part.dart';

/// Where the voice is in the text it reads.
class SpeechCursor {
  List<String> paragraphs = const [];
  int index = 0;
  int offset = 0; // in the paragraph: where the voice started, or will
  int _wordStart = -1; // the last word heard since

  /// The words heard of the current sentence.
  int wordsHeard = 0;

  /// The word last said, or the place the voice starts from; its offsets are
  /// -1 at the beginning of a paragraph.
  TtsWordProgress get spoken => _spoken;
  var _spoken = const TtsWordProgress(
    paragraphIndex: 0,
    startOffset: -1,
    endOffset: -1,
  );

  String get paragraph => paragraphs[index];

  /// The character of the paragraph the voice has come to.
  int get position => _wordStart >= 0 ? _wordStart : offset;

  bool get heardAny => _wordStart >= 0;

  void move(int to, int at) {
    index = to;
    offset = at.clamp(0, paragraph.length);
    _wordStart = -1;
    wordsHeard = 0;
  }

  /// Goes on from the last word heard.
  void stay() => offset = position;

  /// The voice has come to [at], where another one takes over.
  void reach(int at) {
    offset = at.clamp(0, paragraph.length);
    _wordStart = -1;
  }

  void reset() {
    index = 0;
    offset = 0;
    _wordStart = -1;
  }

  /// Takes the place the voice goes on from as [spoken]: the whole paragraph
  /// at its start, else the word there. False at its end, where nothing is.
  bool markPlace() {
    final text = paragraph;
    if (offset >= text.length && offset > 0) return false;
    var end = offset == 0 ? -1 : math.min(offset + 1, text.length);
    // A whole word where words are spaced; a character where they are not.
    while (end > 0 &&
        end < text.length &&
        text.codeUnitAt(end - 1) < 0x2e80 &&
        !isSpeechSpace(text.codeUnitAt(end))) {
      end++;
    }
    _spoken = TtsWordProgress(
      paragraphIndex: index,
      startOffset: offset == 0 ? -1 : offset,
      endOffset: end,
    );
    return true;
  }

  void heard(int start, int end) {
    final starts = sentences;
    wordsHeard = sentenceAt(starts, start) == sentenceAt(starts, position)
        ? wordsHeard + 1
        : 1;
    _wordStart = start;
    _spoken = TtsWordProgress(
      paragraphIndex: index,
      startOffset: start,
      endOffset: end,
    );
  }

  List<int> get sentences {
    final text = paragraph;
    if (!identical(text, _sentencesOf)) {
      _sentencesOf = text;
      _starts = sentenceStarts(text);
    }
    return _starts;
  }

  String? _sentencesOf;
  List<int> _starts = const [0];

  /// Where the next sentence starts; null past the last one of the text.
  (int, int)? get next {
    final starts = sentences;
    final at = sentenceAt(starts, position);
    if (at + 1 < starts.length) return (index, starts[at + 1]);
    return index + 1 < paragraphs.length ? (index + 1, 0) : null;
  }

  /// The start of this sentence when it has [begun], else of the one before.
  (int, int) previous({required bool begun}) {
    final starts = sentences;
    final at = sentenceAt(starts, position);
    if (begun) return (index, starts[at]);
    if (at > 0) return (index, starts[at - 1]);
    if (index == 0) return (0, 0);
    return (index - 1, sentenceStarts(paragraphs[index - 1]).last);
  }
}
