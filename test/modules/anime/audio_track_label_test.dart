import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/anime/utils/audio_track_label.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  test('formats embedded audio metadata', () {
    final track = AudioTrack(
      '4',
      'Surround 7.1',
      'fra',
      codec: 'eac3',
      channelscount: 8,
      samplerate: 48000,
    );

    expect(audioTrackLabel(track), '[French] Surround 7.1 eac3, 8ch, 48kHz');
  });

  test('does not repeat a title that is already the language name', () {
    expect(audioTrackLabel(AudioTrack('7', 'Japanese', 'jpn')), '[Japanese]');
  });

  test('normalizes two- and three-letter language codes', () {
    expect(audioTrackLanguagesMatch('en', 'eng'), isTrue);
    expect(audioTrackLanguagesMatch('jpn', 'English'), isFalse);
  });

  test('keeps None and external tracks readable', () {
    expect(audioTrackLabel(AudioTrack.no()), 'None');
    expect(
      audioTrackLabel(
        AudioTrack.uri('https://example.com/audio', language: 'en'),
      ),
      '[English]',
    );
  });

  group('a pick carried to the next episode', () {
    const tracks = [
      (title: 'Signs & Songs', language: 'eng'),
      (title: 'Full Subtitles', language: 'eng'),
      (title: null, language: 'spa'),
    ];

    test('finds the same title first', () {
      expect(sameTrackIndex(tracks, 'full subtitles', 'eng'), 1);
    });

    test('else the same language, by name or code', () {
      expect(sameTrackIndex(tracks, 'Spanish', 'Spanish'), 2);
      expect(sameTrackIndex(tracks, null, 'es'), 2);
    });

    test('else nothing, leaving the settings to choose', () {
      expect(sameTrackIndex(tracks, 'Japanese', 'jpn'), -1);
      expect(sameTrackIndex(tracks, null, null), -1);
    });

    test('keeps the quality picked when the episode has it', () {
      final videos = [Video('a', '720p', 'a'), Video('b', '1080p', 'b')];
      expect(videoOfQuality(videos, '1080p').url, 'b');
      expect(videoOfQuality(videos, '4K').url, 'a');
      expect(videoOfQuality(videos, null).url, 'a');
    });
  });
}
