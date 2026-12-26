import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// A run of whole chapter numbers with none of them in the series:
/// [first] to [last], both included.
typedef ChapterNumberRange = ({int first, int last});

extension ChapterNumberRangeCount on List<ChapterNumberRange> {
  /// How many chapter numbers the ranges cover.
  int get numberCount =>
      fold(0, (count, range) => count + range.last - range.first + 1);
}

/// Whole numbers, as runs: 1, 2, 4, 7 gives 3 and 5-6. A 12.5 counts as 12.
List<ChapterNumberRange> missingNumberRanges(Iterable<double> numbers) {
  final present =
      numbers.where((n) => n >= 0).map((n) => n.floor()).toSet().toList()
        ..sort();
  final ranges = <ChapterNumberRange>[];
  for (var i = 1; i < present.length; i++) {
    if (present[i] - present[i - 1] > 1) {
      ranges.add((first: present[i - 1] + 1, last: present[i] - 1));
    }
  }
  return ranges;
}

/// The chapter numbers of [chapters] that [ChapterRecognition] can read,
/// ignoring the season. An air date in a name (`20261029期`) doesn't count.
Iterable<double> recognizedChapterNumbers(
  String mangaTitle,
  Iterable<Chapter> chapters,
) {
  final recognition = ChapterRecognition();
  return chapters
      .expand((c) => recognition.numbersOf(mangaTitle, c))
      .where((n) => n < ChapterRecognition.largestChapterNumber);
}

/// Season by season, as each numbers from the start.
List<ChapterNumberRange> missingChapterNumberRanges(
  String mangaTitle,
  Iterable<Chapter> chapters,
) {
  final recognition = ChapterRecognition();
  final bySeason = <int, List<double>>{};
  for (final chapter in chapters) {
    final (season, number) = recognition.seasonAndNumberOf(mangaTitle, chapter);
    if (number == null || number >= ChapterRecognition.largestChapterNumber) {
      continue;
    }
    (bySeason[season] ??= []).addAll(
      recognition.numbersOf(mangaTitle, chapter),
    );
  }
  return [
    for (final season in bySeason.keys.toList()..sort())
      ...missingNumberRanges(bySeason[season]!),
  ];
}

/// None across seasons or without numbers; a number some chapter carries is
/// only filtered out, not missing.
List<ChapterNumberRange> missingNumbersBetween(
  String mangaTitle,
  Chapter from,
  Chapter to,
  Iterable<Chapter> chapters,
) {
  final recognition = ChapterRecognition();
  final (fromSeason, a) = recognition.seasonAndNumberOf(mangaTitle, from);
  final (toSeason, b) = recognition.seasonAndNumberOf(mangaTitle, to);
  const largest = ChapterRecognition.largestChapterNumber;
  if (a == null || b == null || a < 0 || b < 0) return const [];
  if (a >= largest || b >= largest) return const [];
  if (fromSeason != toSeason) return const [];
  final low = a.floor();
  final high = b.floor();
  if (high - low <= 1) return const [];
  final present = recognizedChapterNumbers(
    mangaTitle,
    chapters,
  ).map((n) => n.floor()).where((n) => n > low && n < high).toSet();
  return missingNumberRanges([
    low.toDouble(),
    ...present.map((n) => n.toDouble()),
    high.toDouble(),
  ]);
}

/// [ranges] as a reader would write them: "3, 7–9, 100".
String formatChapterNumberRanges(List<ChapterNumberRange> ranges) => ranges
    .map(
      (r) => r.first == r.last
          ? '${r.first}'
          : r.last == r.first + 1
          ? '${r.first}, ${r.last}'
          : '${r.first}–${r.last}',
    )
    .join(', ');
