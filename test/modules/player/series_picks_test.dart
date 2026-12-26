import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  group('SeriesPicks.of', () {
    test('a series keeps its picks for its other episodes', () {
      SeriesPicks.of(7).quality = '720p';
      expect(SeriesPicks.of(7).quality, '720p');
      expect(SeriesPicks.of(8).quality, isNull);
    });

    test('an episode without a series gets picks that are not kept', () {
      SeriesPicks.of(null).quality = '720p';
      expect(SeriesPicks.of(null).quality, isNull);
    });
  });

  group('kept between runs', () {
    late Directory dir;
    late File file;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('series_picks');
      file = File('${dir.path}/series_picks.json');
    });
    tearDown(() async {
      await SeriesPicks.flush();
      dir.deleteSync(recursive: true);
    });

    Future<SeriesPicks> reload(int id) async {
      await SeriesPicks.flush();
      await SeriesPicks.load(file);
      return SeriesPicks.of(id);
    }

    test('a title never played opens as the last one of its source', () async {
      await SeriesPicks.load(file);
      SeriesPicks.keepSound(12, true);
      await reload(3);
      expect(SeriesPicks.soundFrom(12), isTrue);
      expect(SeriesPicks.soundFrom(13), isNull);
      expect(SeriesPicks.soundFrom(null), isNull);
    });

    test('the picks that outlast a run come back from the file', () async {
      await SeriesPicks.load(file);
      SeriesPicks.of(3)
        ..quality = '1080p'
        ..subtitle = TrackPick.subtitle(
          SubtitleTrack.uri('x', title: 'English', language: 'en'),
        )
        ..audio = TrackPick.audio(AudioTrack('1', 'Japanese', 'ja'))
        ..audioDelayMs = -250
        ..introLength = 90
        ..commentDelaySecs = -1.5
        ..skipOpening = true
        ..openingStart = 65
        ..skipEnding = true
        ..endingLength = 100
        ..show = (malId: 52991, title: 'Frieren')
        ..speed = 1.25
        ..subDelayMs = 300
        ..subSpeed = 1.04;
      final back = await reload(3);
      expect(back.quality, '1080p');
      expect(
        (back.subtitle!.title, back.subtitle!.language),
        ('English', 'en'),
      );
      expect((back.audio!.title, back.audio!.language), ('Japanese', 'ja'));
      expect(back.audioDelayMs, -250);
      expect((back.introLength, back.commentDelaySecs), (90, -1.5));
      expect((back.skipOpening, back.openingStart), (true, 65));
      expect((back.skipEnding, back.endingLength), (true, 100));
      expect(back.show, (malId: 52991, title: 'Frieren'));
      expect((back.speed, back.subDelayMs, back.subSpeed), (1.25, 300, 1.04));

      back.series = (imdb: 'tt13539646', title: 'Earth II', film: true);
      final other = await reload(3);
      expect(other.show, isNull);
      expect(other.series, (imdb: 'tt13539646', title: 'Earth II', film: true));
      expect(other.choices['show'], containsPair('imdb', 'tt13539646'));
    });

    test('what a search found by itself stays when choices arrive', () async {
      await SeriesPicks.load(file);
      Map<String, dynamic> site(String name, {bool picked = false}) => {
        'show': {'title': name},
        if (picked) 'picked': true,
      };
      final here = SeriesPicks.of(3)
        ..keepSearched('danmaku', {
          'season': 1,
          'sites': {'youku': site('found')},
        });
      expect(here.choices, isEmpty);
      expect(here.changedAt, isNull);

      final there = SeriesPicks.of(4)
        ..keepSearched('danmaku', {
          'season': 1,
          'off': ['mango'],
          'sites': {
            'youku': site('elsewhere'),
            'bilibili': site('chosen', picked: true),
          },
        })
        ..keepSearched('subtitles', {
          'season': 1,
          'language': 'zh-Hans',
          'missed': {'episode': 2},
        });
      expect(there.choices['subtitles'], {'season': 1, 'language': 'zh-Hans'});
      here.takeChoices(there.choices, 5);
      expect(here.searched('danmaku'), {
        'season': 1,
        'off': ['mango'],
        'sites': {
          'youku': site('found'),
          'bilibili': site('chosen', picked: true),
        },
      });
    });

    test('a subtitle file added to an episode is there again', () async {
      await SeriesPicks.load(file);
      await SeriesPicks.of(3).keepSubtitle(
        12,
        'WEBVTT'.codeUnits,
        SubtitleTrack.uri(
          'https://subs.test/a.vtt?key=1',
          title: 'English',
          language: 'English',
        ),
      );
      final back = await reload(3);
      final added = back.addedSubtitle(12)!;
      expect(added.id, endsWith('12.vtt'));
      expect(File(added.id).readAsStringSync(), 'WEBVTT');
      expect((added.title, back.addedSubtitle(13)), ('English', null));

      back.forgetSubtitle(12);
      expect((await reload(3)).addedSubtitle(12), isNull);
      expect(File(added.id).existsSync(), isFalse);
    });

    test("a show the viewer didn't pick doesn't come back as one", () async {
      file.writeAsStringSync(
        '{"5": {"show": {"malId": 21, "title": "Found"}}}',
      );
      await SeriesPicks.load(file);
      final picks = SeriesPicks.of(5);
      expect(
        (picks.show, picks.foundShow),
        (null, (malId: 21, title: 'Found')),
      );
      picks.quality = '720p';
      expect((await reload(5)).foundShow, isNotNull, reason: 'still kept');
      SeriesPicks.of(5).show = (malId: 22, title: 'Picked');
      final back = await reload(5);
      expect((back.show?.malId, back.foundShow), (22, null));
    });

    test('a show looked up is kept as found, not over a pick', () async {
      await SeriesPicks.load(file);
      SeriesPicks.of(3).foundShow = (malId: 5, title: 'Found');
      SeriesPicks.of(4).show = (malId: 6, title: 'Picked');
      SeriesPicks.of(4).foundShow = (malId: 7, title: 'Found');

      await SeriesPicks.flush();
      await SeriesPicks.load(file);
      expect(SeriesPicks.of(3).foundShow, (malId: 5, title: 'Found'));
      expect(SeriesPicks.of(3).show, isNull);
      expect(SeriesPicks.of(4).show, (malId: 6, title: 'Picked'));
    });

    test('subtitles off come back as off', () async {
      await SeriesPicks.load(file);
      SeriesPicks.of(4).subtitle = TrackPick.subtitle(SubtitleTrack.no());
      final back = await reload(4);
      expect(back.subtitle!.off, isTrue);
    });

    test('a pick undone in the same breath is never written', () async {
      await SeriesPicks.load(file);
      final picks = SeriesPicks.of(5)..quality = '720p';
      await SeriesPicks.flush();
      picks.quality = '360p';
      picks.quality = '720p';
      expect((await reload(5)).quality, '720p');
    });

    test('a broken or missing file is no picks', () async {
      await SeriesPicks.load(file);
      expect(SeriesPicks.of(6).quality, isNull);
      file.writeAsStringSync('{"6": {"quality": ');
      await SeriesPicks.load(file);
      expect(SeriesPicks.of(6).quality, isNull);
      file.writeAsStringSync('{"6": {"quality": 7}, "7": {"quality": "480p"}}');
      await SeriesPicks.load(file);
      expect(SeriesPicks.of(6).quality, isNull, reason: 'one bad entry');
      expect(SeriesPicks.of(7).quality, '480p', reason: 'the rest is read');
    });
  });

  test('a number an mpv script set as text reads without its quotes', () {
    expect(readMpvNumber('85'), 85);
    expect(readMpvNumber('"85"'), 85);
    expect(readMpvNumber(''), isNull);
  });

  group('videoOfQuality', () {
    final videos = [Video('a', '1080p', 'a'), Video('b', '720p', 'b')];

    test('the same quality, else the first video', () {
      expect(videoOfQuality(videos, '720p').url, 'b');
      expect(videoOfQuality(videos, '480p').url, 'a');
      expect(videoOfQuality(videos, null).url, 'a');
    });

    test('a renamed video is known by its server, language and height', () {
      final videos = [
        for (final name in [
          'Kwik 1080p Sub 1.9 Mbps',
          'Kwik 720p Sub 1 Mbps',
          'Vid 720p Dub about 3% missing',
          'Kwik 720p Dub 0.9 Mbps',
        ])
          Video(name, name, ''),
      ];
      String of(String quality, {String? server}) =>
          videoOfQuality(videos, quality, server: server).url;

      expect(of('Kwik 720p Dub 1.2 Mbps'), 'Kwik 720p Dub 0.9 Mbps');
      expect(of('Mega 720p Sub'), 'Kwik 720p Sub 1 Mbps');
      expect(
        of('Kwik 720p Dub 0.9 Mbps', server: 'vid'),
        'Vid 720p Dub about 3% missing',
      );
    });
  });

  group('sameTrackIndex', () {
    final tracks = <({String? title, String? language})>[
      (title: 'Commentary', language: 'eng'),
      (title: 'Japanese 5.1', language: 'jpn'),
      (title: 'Japanese Stereo', language: 'jpn'),
    ];

    test('the same title wins, whatever its case or padding', () {
      expect(sameTrackIndex(tracks, ' japanese stereo ', 'eng'), 2);
    });

    test('without the title, the first track in the same language', () {
      expect(sameTrackIndex(tracks, 'Japanese 7.1', 'ja'), 1);
      expect(sameTrackIndex(tracks, null, 'jpn'), 1);
    });

    test('a language is known by name or code', () {
      const spanish = [(title: null, language: 'spa')];
      expect(sameTrackIndex(spanish, 'Spanish', 'Spanish'), 0);
      expect(sameTrackIndex(spanish, null, 'es'), 0);
    });

    test('no match is -1', () {
      expect(sameTrackIndex(tracks, 'French', 'fra'), -1);
      expect(sameTrackIndex(tracks, null, null), -1);
      expect(sameTrackIndex(const [], 'Japanese', 'jpn'), -1);
    });
  });
}
