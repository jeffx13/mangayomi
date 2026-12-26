import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/services/library_update_rules.dart';

Manga _manga({Status status = Status.ongoing, List<int>? categories}) => Manga(
  source: 'source',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '/manga',
  name: 'Manga',
  status: status,
  description: '',
  sourceId: null,
  categories: categories,
);

void main() {
  test('which titles an update asks for', () {
    final over = _manga()..releasePlan = ReleasePlan.nothingMore.encode();
    final mondays = _manga()..releasePlan = const ReleasePlan({1}).encode();
    final completed = _manga(status: Status.completed);
    const none = LibraryUpdateRules();
    const skipCategory = LibraryUpdateRules(skippedCategoryIds: {2});
    const skipEnded = LibraryUpdateRules(skipEnded: true);
    final now = DateTime(2026, 6, 15);
    final lately = now.subtract(const Duration(days: 29));
    final longAgo = now.subtract(const Duration(days: 30));
    Manga looked(DateTime at) =>
        _manga()..lastUpdate = at.millisecondsSinceEpoch;
    const skipUnread = LibraryUpdateRules(skipUnread: true);
    const skipNotStarted = LibraryUpdateRules(skipNotStarted: true);
    for (final (what, rules, manga, chapters, read, asked) in [
      ('no rule', none, completed, 0, 0, true),
      ('set to get nothing more', none, over, 0, 0, false),
      ('days set by hand', none, mondays, 0, 0, true),
      (
        'in a skipped category',
        skipCategory,
        _manga(categories: [1, 2]),
        0,
        0,
        false,
      ),
      (
        'in another category',
        skipCategory,
        _manga(categories: [1]),
        0,
        0,
        true,
      ),
      ('in none', skipCategory, _manga(), 0, 0, true),
      ('ended', skipEnded, looked(lately), 0, 0, false),
      (
        'ended, not looked at for a month',
        skipEnded,
        looked(longAgo),
        0,
        0,
        true,
      ),
      ('with an unread chapter', skipUnread, _manga(), 2, 1, false),
      ('all read', skipUnread, _manga(), 1, 1, true),
      ('not started', skipNotStarted, _manga(), 2, 0, false),
      ('started', skipNotStarted, _manga(), 2, 1, true),
      ('without chapters', skipNotStarted, _manga(), 0, 0, true),
    ]) {
      expect(
        rules.allows(
          manga,
          chapters: chapters,
          read: read,
          ended: () => true,
          now: now,
        ),
        asked,
        reason: what,
      );
    }
  });

  test('whose new chapters are downloaded, by category', () {
    for (final (categories, included, excluded, downloaded) in [
      // Every category when none is included.
      (null, <int>[], <int>[], true),
      ([3], <int>[], <int>[], true),
      // Only the included ones when some are.
      ([1], [1], <int>[], true),
      ([2], [1], <int>[], false),
      (null, [1], <int>[], false),
      // An excluded one wins over an included one.
      ([1, 2], [1], [2], false),
    ]) {
      expect(
        downloadsNewChaptersOf(
          _manga(categories: categories),
          included: included,
          excluded: excluded,
        ),
        downloaded,
        reason: '$categories in $included, not $excluded',
      );
    }
  });

  test('a deleted category is not among the included ones', () {
    expect(existingCategoryIds([1, 2, 3], [1, 3, 4]), [1, 3]);
    expect(existingCategoryIds([2], [1]), isEmpty);
  });
}
