/// The chapters inside one file, as its player and its title's page show them.
library;

import 'package:mangayomi/l10n/generated/app_localizations.dart';

/// A chapter inside the file playing: its title, which may be empty, and
/// where it starts in milliseconds.
typedef ChapterMark = (String, int);

/// Which of [marks] plays at [at].
int chapterAt(List<ChapterMark> marks, Duration at) {
  var current = 0;
  for (var i = 1; i < marks.length; i++) {
    if (marks[i].$2 > at.inMilliseconds) break;
    current = i;
  }
  return current;
}

/// Where chapter [index] of a file of [length] starts and ends.
(Duration, Duration) chapterSpan(
  List<ChapterMark> marks,
  int index,
  Duration length,
) => (
  // The first also has what comes before its mark.
  index == 0 ? Duration.zero : Duration(milliseconds: marks[index].$2),
  index + 1 < marks.length
      ? Duration(milliseconds: marks[index + 1].$2)
      : length,
);

/// The title of chapter [index], or its number when it has none.
String chapterName(AppLocalizations l10n, List<ChapterMark> marks, int index) =>
    marks[index].$1.isEmpty
    ? l10n.chapter_numbered(index + 1)
    : marks[index].$1;
