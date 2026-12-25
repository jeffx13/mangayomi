// The old reader is disposed after the new one is built, and would undo its
// full screen without being told.
abstract final class ReaderChapterNavigation {
  static bool _isNavigatingToChapter = false;

  static bool get isNavigatingToChapter => _isNavigatingToChapter;

  static void markNavigatingToChapter() => _isNavigatingToChapter = true;

  static void reset() {
    _isNavigatingToChapter = false;
    _openAt = null;
    _instant = false;
  }

  static bool consume() {
    final value = _isNavigatingToChapter;
    _isNavigatingToChapter = false;
    return value;
  }

  static double? _openAt;
  static bool _instant = false;

  /// The next chapter opens without animation, [at] its start (0) or end (1).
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
