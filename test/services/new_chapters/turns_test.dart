import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/services/new_chapters/turns.dart';

final _now = DateTime(2026, 6, 15, 12).millisecondsSinceEpoch;
const _hour = Duration.millisecondsPerHour;
const _day = Duration.millisecondsPerDay;

Manga _manga(String name, {Status status = Status.ongoing}) => Manga(
  name: name,
  source: 'A',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '/$name',
  status: status,
  description: '',
  sourceId: null,
  lastUpdate: 1,
);

void main() {
  /// Looked at [ago] ago, with something expected [later] from now.
  int due(Manga manga, {required int ago, int? later, bool opened = true}) =>
      dueAt(
        manga,
        looked: _now - ago,
        opened: opened,
        ended: () => manga.status == Status.completed,
        expected: () => later == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(_now + later),
      );

  test('the titles due soonest go first, the rest wait', () {
    final turns = {
      // Its weekly chapter was expected an hour ago.
      _manga('expected'): due(_manga('a'), ago: _day, later: -_hour),
      // Asked days ago: the longest a title waits is three.
      _manga('forgotten'): due(_manga('b'), ago: 9 * _day),
      // Asked yesterday, the next one days away.
      _manga('later'): due(_manga('c'), ago: _day, later: 5 * _day),
      // Asked an hour ago, when it was expected.
      _manga('just asked'): due(_manga('d'), ago: _hour, later: -_hour),
    };
    expect(
      [for (final manga in dueTitles(turns, _now)) manga.name],
      ['forgotten', 'expected'],
    );
    // Later that day, the one expected today is asked again.
    expect(dueTitles(turns, _now + 3 * _hour), hasLength(3));
  });

  test('finished, paused and unopened titles are seldom asked', () {
    for (final (manga, opened) in [
      (_manga('finished', status: Status.completed), true),
      (_manga('paused', status: Status.onHiatus), true),
      (_manga('unopened'), false),
    ]) {
      final at = due(manga, ago: 0, later: _day, opened: opened);
      expect(at - _now, 14 * _day, reason: manga.name);
    }
  });

  test("a title's page asks again after an hour while it comes out", () {
    bool asks(Manga manga, {required int ago, int asked = 0}) => dueOnOpen(
      manga..lastUpdate = _now - ago,
      asked: asked,
      now: _now,
      ended: () => manga.status == Status.completed,
    );
    for (final status in [Status.ongoing, Status.unknown]) {
      expect(asks(_manga('a', status: status), ago: _hour), isTrue);
    }
    expect(asks(_manga('a'), ago: _hour ~/ 2), isFalse);
    final finished = _manga('a', status: Status.completed);
    expect(asks(finished, ago: 13 * _day), isFalse);
    expect(asks(finished, ago: 15 * _day), isTrue);
    // Its source calls it completed, with episodes still to come.
    expect(
      dueOnOpen(finished, asked: 0, now: _now + _hour, ended: () => false),
      isTrue,
    );
    // A look that failed left no mark on the title, only on the page.
    expect(asks(_manga('a'), ago: _day, asked: _now - _hour ~/ 2), isFalse);
    final over = _manga('a')..releasePlan = ReleasePlan.nothingMore.encode();
    expect(asks(over, ago: 90 * _day), isFalse);
  });
}
