import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';

/// A category's skip flag holds for the whole library only, not its own tab.
class LibraryUpdateRules {
  const LibraryUpdateRules({
    this.skippedCategoryIds = const {},
    this.skipEnded = false,
    this.skipUnread = false,
    this.skipNotStarted = false,
  });

  factory LibraryUpdateRules.fromSettings(
    Settings settings, {
    Set<int> skippedCategoryIds = const {},
  }) => LibraryUpdateRules(
    skippedCategoryIds: skippedCategoryIds,
    skipEnded: settings.libraryUpdateSkipEnded ?? true,
    skipUnread: settings.libraryUpdateSkipUnread ?? false,
    skipNotStarted: settings.libraryUpdateSkipNotStarted ?? false,
  );

  final Set<int> skippedCategoryIds;

  /// One skipped is still looked at now and then, so a new season is found.
  final bool skipEnded;

  static const _stillLooked = Duration(days: 30);

  final bool skipUnread;

  final bool skipNotStarted;

  bool get needsChapterCounts => skipUnread || skipNotStarted;

  /// [ended] answers whether it has ended with everything of it here.
  bool allows(
    Manga manga, {
    int chapters = 0,
    int read = 0,
    required bool Function() ended,
    required DateTime now,
  }) {
    if (manga.categories?.any(skippedCategoryIds.contains) ?? false) {
      return false;
    }
    if (manga.getsNothingMore) return false;
    if (skipEnded &&
        now.millisecondsSinceEpoch - (manga.lastUpdate ?? 0) <
            _stillLooked.inMilliseconds &&
        ended()) {
      return false;
    }
    if (skipUnread && read < chapters) return false;
    if (skipNotStarted && chapters > 0 && read == 0) return false;
    return true;
  }
}

/// A deleted category stays in the settings' lists.
List<int> existingCategoryIds(Iterable<int> ids, Iterable<int> existing) {
  final live = existing.toSet();
  return [
    for (final id in ids)
      if (live.contains(id)) id,
  ];
}

/// None [included] means every category; [excluded] wins.
bool downloadsNewChaptersOf(
  Manga manga, {
  required Iterable<int> included,
  required Iterable<int> excluded,
}) {
  final categories = manga.categories ?? const <int>[];
  if (categories.any(excluded.contains)) return false;
  return included.isEmpty || categories.any(included.contains);
}
