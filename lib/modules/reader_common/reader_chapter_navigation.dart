/// Process-wide signal that the active reader is being replaced by another
/// chapter's reader (via `pushReplacement`), rather than closed.
///
/// The old reader's `dispose()` runs after the new reader is created, so
/// without this flag it would clobber the new reader's fullscreen / system UI
/// state. Any widget that switches chapters from inside a reader (chapter
/// list dialog, transition page, next/previous buttons) marks it; the
/// disposing reader consumes it.
///
/// Lives in `reader_common` so shared reader widgets don't have to import a
/// concrete reader view (which used to create an import cycle).
abstract final class ReaderChapterNavigation {
  static bool _isNavigatingToChapter = false;

  /// Whether a chapter switch is in progress.
  static bool get isNavigatingToChapter => _isNavigatingToChapter;

  /// Marks that the current reader is about to be replaced by another chapter.
  static void markNavigatingToChapter() => _isNavigatingToChapter = true;

  /// Clears what was marked, e.g. when the replacement failed.
  static void reset() {
    _isNavigatingToChapter = false;
    _openAt = null;
    _instant = false;
  }

  /// Returns whether a chapter switch was in progress and clears the flag.
  static bool consume() {
    final value = _isNavigatingToChapter;
    _isNavigatingToChapter = false;
    return value;
  }

  static double? _openAt;
  static bool _instant = false;

  /// Makes the next chapter opened appear instantly, without animation, at
  /// [at] (0 for its start, 1 for its end), for a book read straight on and
  /// a manga turned back a chapter.
  static void openInstantly({required double at}) {
    _openAt = at;
    _instant = true;
  }

  /// Where the chapter being opened starts, read once; null to open where it
  /// was left.
  static double? consumeOpenAt() {
    final value = _openAt;
    _openAt = null;
    return value;
  }

  /// Whether the reader page being built appears without animation, read
  /// once.
  static bool consumeInstant() {
    final value = _instant;
    _instant = false;
    return value;
  }
}
