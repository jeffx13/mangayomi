import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/skip_times.dart';

const _length = Duration(minutes: 24);
Duration _s(num seconds) => Duration(milliseconds: (seconds * 1000).round());

SkipSpan _span(SkipPart part, num from, num to, {bool mixed = false}) =>
    (part: part, start: _s(from), end: _s(to), mixed: mixed);

Map<String, Object?> _result(String type, num from, num to) => {
  'skipType': type,
  'interval': {'startTime': from, 'endTime': to},
};

void main() {
  group('what AniSkip answers', () {
    test('the song on its own goes before one over the story', () {
      final spans = readSkipTimes({
        'found': true,
        'results': [
          _result('mixed-op', 10, 100),
          _result('op', 65, 155.5),
          _result('mixed-ed', 1300, 1390),
          _result('recap', 0, 30),
        ],
      }, _length);
      expect(spans, [
        _span(SkipPart.opening, 65, 155.5),
        _span(SkipPart.recap, 0, 30),
        _span(SkipPart.ending, 1300, 1390, mixed: true),
      ]);
    });

    test('a part ends with the episode, and one after it is none', () {
      final spans = readSkipTimes({
        'found': true,
        'results': [_result('ed', 1400, 1500), _result('op', 1441, 1450)],
      }, _length);
      expect(spans, [_span(SkipPart.ending, 1400, 1440)]);
    });

    test('nothing found is no times, anything else an error', () {
      expect(readSkipTimes({'found': false, 'results': []}, _length), isEmpty);
      bool fails(Object? answer) {
        try {
          readSkipTimes(answer, _length);
          return false;
        } on FormatException {
          return true;
        }
      }

      expect(fails({'statusCode': 500}), isTrue);
      expect(fails('down'), isTrue);
    });
  });

  group('what there is to skip', () {
    test("the show's own times stand in, part by part", () {
      final found = [_span(SkipPart.opening, 65, 155)];
      expect(
        episodeSkips(
          found,
          _length,
          opening: (Duration.zero, _s(85)),
          ending: _s(90),
        ),
        [...found, _span(SkipPart.ending, 1350, 1440)],
      );
      expect(episodeSkips(const [], _length, opening: (_s(5), _s(85))), [
        _span(SkipPart.opening, 5, 90),
      ]);
    });

    test('a clip keeps its whole length', () {
      for (final length in [Duration.zero, _s(60), _s(170)]) {
        expect(
          episodeSkips(
            const [],
            length,
            opening: (Duration.zero, _s(85)),
            ending: _s(90),
          ),
          isEmpty,
          reason: '$length',
        );
      }
    });

    test('an opening past the end is none', () {
      expect(
        episodeSkips(const [], _s(300), opening: (_s(280), _s(85))),
        isEmpty,
      );
    });
  });

  group('as it plays', () {
    final opening = _span(SkipPart.opening, 65, 155);
    late SkipGuide guide;
    setUp(() => guide = SkipGuide()..spans = [opening]);

    test('a part is skipped once, and offered when gone back into', () {
      expect(guide.follow(_s(64.9), automatic: true), (
        skip: null,
        offer: null,
      ));
      expect(guide.follow(_s(65), automatic: true), (
        skip: opening,
        offer: null,
      ));
      guide.leave(opening);
      expect(guide.follow(_s(65.4), automatic: true), (
        skip: null,
        offer: null,
      ), reason: 'the seek has not landed yet');
      expect(guide.follow(_s(155), automatic: true), (skip: null, offer: null));
      expect(guide.follow(_s(70), automatic: true), (
        skip: null,
        offer: opening,
      ));
    });

    test('a part is offered where nothing is skipped by itself', () {
      expect(guide.follow(_s(70), automatic: false), (
        skip: null,
        offer: opening,
      ));
    });

    test('a song over the story is only ever offered', () {
      final mixed = _span(SkipPart.opening, 65, 155, mixed: true);
      guide.spans = [mixed];
      expect(guide.follow(_s(70), automatic: true), (skip: null, offer: mixed));
    });

    test('times set at this very moment skip from the next time on', () {
      guide.stayAt(_s(70));
      expect(guide.follow(_s(70), automatic: true), (
        skip: null,
        offer: opening,
      ));
      guide.follow(_s(60), automatic: true);
      expect(guide.follow(_s(65), automatic: true), (
        skip: opening,
        offer: null,
      ));
    });
  });

  group('where it is over', () {
    SkipGuide guide(num from, num to, {bool mixed = false}) =>
        SkipGuide()..spans = [_span(SkipPart.ending, from, to, mixed: mixed)];

    test('at an ending that is skipped and that nothing follows', () {
      expect(guide(1350, 1437).endOf(_length, automatic: true), _s(1350));
      expect(guide(1350, 1437).endOf(_length, automatic: false), _length);
    });

    test('at the end when a scene follows, or the story is under it', () {
      expect(guide(1320, 1410).endOf(_length, automatic: true), _length);
      expect(
        guide(1350, 1440, mixed: true).endOf(_length, automatic: true),
        _length,
      );
    });

    test('at the end once the viewer keeps the ending', () {
      final kept = guide(1350, 1440)..keep(SkipPart.ending);
      expect(kept.endOf(_length, automatic: true), _length);
    });
  });

  test('times marked in another cut are left out', () {
    const length = Duration(minutes: 45);
    List<(SkipPart, int, int)> read(Object? agreed, Object? marked) => [
      for (final s in readMarkedTimes(agreed, marked, length))
        (s.part, s.start.inSeconds, s.end.inSeconds),
    ];
    expect(
      read({
        'intro': [
          {'start_ms': 1500000, 'end_ms': 1590000},
          {'start_ms': 90000, 'end_ms': 180000},
        ],
        'credits': [
          {'start_ms': 2580000, 'end_ms': null},
        ],
      }, null),
      [(SkipPart.opening, 90, 180), (SkipPart.ending, 2580, 2700)],
    );
    expect(
      read(null, {
        'intro': {'start_ms': 0, 'end_ms': 95000, 'submission_count': 1},
        'outro': {'start_ms': 2710000, 'end_ms': 2800000},
      }),
      [(SkipPart.opening, 0, 95)],
    );
  });

  test('a longer cut of a film ends as much later as it is longer', () {
    List<(SkipPart, int, int)> parts(Duration length, {Object? until}) => [
      for (final s in readMarkedTimes(
        {
          'intro': const [
            {'start_ms': null, 'end_ms': 38000},
          ],
          'credits': [
            {'start_ms': 10200000, 'end_ms': until},
          ],
        },
        null,
        length,
        film: const Duration(minutes: 178),
      ))
        (s.part, s.start.inSeconds, s.end.inSeconds),
    ];
    const logo = (SkipPart.opening, 0, 38);
    expect(parts(const Duration(minutes: 179)), [
      logo,
      (SkipPart.ending, 10200, 10740),
    ]);
    expect(parts(const Duration(minutes: 228)), [
      logo,
      (SkipPart.ending, 13200, 13680),
    ]);
    // A scene follows the credits there too.
    expect(parts(const Duration(minutes: 228), until: 10500000), [
      logo,
      (SkipPart.ending, 13200, 13500),
    ]);
  });
}
