// What of the older version of a row outlasts the newer one.
import 'dart:convert';

import 'store.dart';
import 'tracker_ids.dart';

/// As a list refresh first stores one. Unread with the bookmark taken away
/// leaves "1" in [lastPageRead], which counts.
bool isChapterUntouched({
  required bool? isRead,
  required bool? isBookmarked,
  required String? lastPageRead,
  required String? position,
  required String? annotations,
}) =>
    isRead != true &&
    isBookmarked != true &&
    [lastPageRead, position, annotations].every((v) => (v ?? '').isEmpty);

/// What the reader did with a chapter, apart from what its source says.
const _marks = [
  'isRead',
  'isBookmarked',
  'lastPageRead',
  'position',
  'annotations',
];

/// A saved word's review schedule, which goes by its `scheduledAt`.
const _schedule = [
  'due',
  'stability',
  'difficulty',
  'reviewedAt',
  'firstReviewedAt',
  'reviews',
  'lapses',
  'scheduledAt',
];

/// The two made into one where the older knows what the newer lacks (reading,
/// library, trackers, a word's review), or null when the newer simply wins.
Map<String, dynamic>? mergeRows(
  String entity,
  Map<String, dynamic> row,
  StoredRow stored, {
  required bool newer,
  required bool met,
}) {
  // Decided by the incoming row alone where possible: the stored one need
  // not be read then.
  final read = switch (entity) {
    'words' || 'manga' => true,
    'chapters' => _untouched(row) == newer,
    'tracks' => met || newer && !row.containsKey('season'),
    _ => met,
  };
  if (!read) return null;
  final other = jsonDecode(stored.data!) as Map<String, dynamic>;
  final (older, newest) = newer ? (other, row) : (row, other);
  if (entity == 'words') {
    num at(Map word) => word['scheduledAt'] as num? ?? 0;
    final kept = {
      if (at(older) > at(newest))
        for (final field in _schedule) field: older[field],
      for (final field in ['ankiSent', 'ankiNote'])
        if (newest[field] == null && older[field] != null) field: older[field],
    };
    return kept.isEmpty ? null : {...newest, ...kept};
  }
  if (entity == 'manga') {
    final ids = joinTrackerIds(
      newest['trackerIds'] as String?,
      older['trackerIds'] as String?,
    );
    final kept = {
      if (ids != newest['trackerIds']) 'trackerIds': ids,
      if (!newest.containsKey('releasePlan') && older['releasePlan'] != null)
        'releasePlan': older['releasePlan'],
      // Never cleared: a row without them has not learned them.
      if (newest['seasons'] == null && older['seasons'] != null)
        'seasons': older['seasons'],
    };
    if (!met) return kept.isEmpty ? null : {...newest, ...kept};
    // Opening it on another device does not take it out of a library.
    final inLibrary = newest['favorite'] == true || older['favorite'] != true
        ? newest
        : older;
    List categoriesOf(Map title) => title['categoryClientIds'] as List? ?? [];
    final categories = {...categoriesOf(newest), ...categoriesOf(older)};
    return kept.isEmpty &&
            identical(inLibrary, newest) &&
            categories.length == categoriesOf(newest).length
        ? null
        : {...inLibrary, ...kept, 'categoryClientIds': categories.toList()};
  }
  if (entity == 'tracks') {
    // One on the list wins: an app may have linked the other by itself.
    if (met && newest['unlisted'] == true && older['unlisted'] != true) {
      return {...older};
    }
    final kept = {
      for (final mark in ['season', 'unlisted'])
        if (!newest.containsKey(mark) && older[mark] != null) mark: older[mark],
    };
    // Read there, it is on the list by now.
    if ((newest['lastChapterRead'] as num? ?? 0) > 0) kept.remove('unlisted');
    return kept.isEmpty ? null : {...newest, ...kept};
  }
  if (!_untouched(newest) || _untouched(older)) return null;
  return {
    ...newest,
    for (final mark in _marks)
      if (older.containsKey(mark)) mark: older[mark],
    // The length its place is told against, which a source may not give.
    'duration': ?newest['duration'] ?? older['duration'],
  };
}

bool _untouched(Map<String, dynamic> chapter) => isChapterUntouched(
  isRead: chapter['isRead'] as bool?,
  isBookmarked: chapter['isBookmarked'] as bool?,
  lastPageRead: chapter['lastPageRead'] as String?,
  position: chapter['position'] as String?,
  annotations: chapter['annotations'] as String?,
);
