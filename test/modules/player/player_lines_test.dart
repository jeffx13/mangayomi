import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/learning_options.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/utils/subtitle_auto.dart';
import 'package:media_kit/media_kit.dart';

import '../../support/player_page.dart';

/// mpv's tracks and properties, as far as the lines ask.
class _Mpv implements LinesMpv {
  _Mpv(this.tracks);

  final List<Map<String, Object>> tracks;
  final properties = <String, String>{'current-tracks/sub/id': '1'};
  final added = <String>[];

  @override
  Future<String> get(String property) async => property == 'track-list'
      ? jsonEncode(tracks)
      : properties[property] ?? '';

  @override
  Future<void> set(String property, String value) async {
    properties[property] = value;
    if (property == 'sid') properties['current-tracks/sub/id'] = value;
  }

  @override
  Future<void> command(List<String> command) async {
    added.add(command[1]);
    tracks.add({
      'type': 'sub',
      'id': tracks.length + 1,
      'title': command[3],
      'lang': command[4],
      'external': true,
      'external-filename': command[1],
    });
  }
}

void main() {
  late FakeMpv fake;
  late LearningOptions options;

  setUp(() {
    fake = FakeMpv()..plays(Duration.zero);
    options = LearningOptions();
  });

  PlayerLines lines(_Mpv mpv, {SeriesPicks? picks}) => PlayerLines(
    player: Player(platformPlayer: fake),
    picks: picks ?? SeriesPicks(),
    useLibass: true,
    learning: () => options,
    mpv: mpv,
  );

  Map<String, Object> track(int id, String language) => {
    'type': 'sub',
    'id': id,
    'lang': language,
  };

  Future<void> follow(PlayerLines lines, [List<vid.Track> sources = const []]) {
    lines.follow(
      episode: 1,
      video: vid.Video('', '', '', subtitles: sources),
      inPip: false,
      soundOnly: false,
    );
    return lines.update();
  }

  test('with everything off, mpv is left alone', () async {
    final mpv = _Mpv([track(1, 'eng'), track(2, 'chi')]);
    final own = lines(mpv);
    await follow(own);
    expect(mpv.properties.keys, ['current-tracks/sub/id']);
    expect(own.appDraws, isFalse);
  });

  test('the language set picks the second line, and the app draws both, '
      'but not in picture-in-picture', () async {
    final mpv = _Mpv([track(1, 'eng'), track(2, 'chi')]);
    options.secondSubtitle = 'zh';
    final own = lines(mpv);
    await follow(own);
    expect(mpv.properties['secondary-sid'], '2');
    expect(mpv.properties['sub-visibility'], 'no');
    expect(own.appDraws, isTrue);

    own.follow(
      episode: 1,
      video: vid.Video('', '', ''),
      inPip: true,
      soundOnly: false,
    );
    await own.update();
    expect(own.appDraws, isFalse);
    expect(mpv.properties['sub-visibility'], 'yes');
  });

  test("a source's file is given to mpv once, and Off stays", () async {
    final mpv = _Mpv([track(1, 'eng')]);
    options.secondSubtitle = 'ja';
    final picks = SeriesPicks();
    final own = lines(mpv, picks: picks);
    final japanese = vid.Track(file: 'https://s.test/ja.vtt', label: 'ja');
    await follow(own, [japanese]);
    await follow(own, [japanese]);
    expect(mpv.added, ['https://s.test/ja.vtt']);
    expect(mpv.properties['secondary-sid'], '2');

    await own.pickSecond(null);
    expect(picks.second!.off, isTrue);
    expect(mpv.properties['secondary-sid'], 'no');
  });

  test('a tap on a word alone has the app draw the first line', () async {
    final mpv = _Mpv([track(1, 'eng')]);
    options.tapSubtitle = true;
    final own = lines(mpv);
    await follow(own);
    expect(own.appDraws, isTrue);
    expect(mpv.properties['sub-visibility'], 'no');

    options.tapSubtitle = false;
    await own.update();
    expect(mpv.properties['sub-visibility'], 'yes');
  });

  test('the track on the second line can be taken for the first', () async {
    final mpv = _Mpv([track(1, 'eng'), track(2, 'chi')]);
    options.secondSubtitle = 'zh';
    final player = Player(platformPlayer: fake);
    final own = PlayerLines(
      player: player,
      picks: SeriesPicks(),
      useLibass: true,
      learning: () => options,
      mpv: mpv,
    );
    await follow(own);
    expect(mpv.properties['secondary-sid'], '2');

    // mpv refuses it while the second line holds it.
    await player.setSubtitleTrack(const SubtitleTrack('2', null, 'chi'));
    await own.update();
    expect(mpv.properties['sid'], '2');
    expect(mpv.properties['secondary-sid'], 'no');
  });

  test('a line picked by hand is not replaced by a searched one', () {
    final picks = SeriesPicks()
      ..keepSearched('subtitles', {
        'language': 'zh-CN',
        'second': {'language': 'ja'},
      });
    bool wants({bool second = false}) =>
        wantsFoundSubtitle(picks, 1, const [], second: second);
    expect((wants(), wants(second: true)), (true, true));
    picks.second = const TrackPick(language: 'zh');
    expect((wants(), wants(second: true)), (true, false));
    // What a source calls Chinese is the language still wanted.
    picks.subtitle = const TrackPick(title: '简体中文');
    expect(wants(), isTrue);
    picks.subtitle = const TrackPick(title: 'English');
    expect(wants(), isFalse);
    picks.subtitle = const TrackPick(off: true);
    expect(wants(), isFalse);
  });

  test('headphones taken out over a word card keep the video paused', () async {
    final player = Player(platformPlayer: fake);
    await player.play();
    final own = PlayerLines(
      player: player,
      picks: SeriesPicks(),
      useLibass: false,
      learning: () => options,
      mpv: null,
    );
    own.open(BookLookup.typed('word'));
    expect(player.state.playing, isFalse);
    own.close();
    expect(player.state.playing, isTrue);
    own
      ..open(BookLookup.typed('word'))
      ..stayPaused()
      ..close();
    expect(player.state.playing, isFalse);
  });

  test('lines that are pictures stay with mpv', () async {
    final mpv = _Mpv([
      {'type': 'sub', 'id': 1, 'codec': 'hdmv_pgs_subtitle'},
    ]);
    options.tapSubtitle = true;
    final own = lines(mpv);
    await follow(own);
    expect(own.firstByMpv, isTrue);
    expect(mpv.properties['sub-visibility'], isNull);
  });
}
