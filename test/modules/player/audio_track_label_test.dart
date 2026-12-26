import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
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

    expect(audioTrackLabel(track), 'French · Surround 7.1 · eac3, 8ch, 48kHz');
  });

  test('does not repeat a title that is already the language name', () {
    expect(audioTrackLabel(AudioTrack('7', 'Japanese', 'jpn')), 'Japanese');
  });

  test('normalizes two- and three-letter language codes', () {
    expect(audioTrackLanguagesMatch('en', 'eng'), isTrue);
    expect(audioTrackLanguagesMatch('jpn', 'English'), isFalse);
  });

  test('knows a language by its code, its names and what follows them', () {
    for (final (language, labels) in [
      (
        'Chinese',
        ['zh', 'zho', 'chi', 'zh-Hans', 'zh_TW', 'CHS', '中文', '简体中文', '繁體'],
      ),
      ('Chinese', ['Chinese Simplified', 'Chinese (Traditional)', '中日双语']),
      ('Japanese', ['ja', 'jpn', '日本語', '日语', 'Japanese 5.1']),
      ('Korean', ['ko', 'kor', '한국어', '韩语']),
      ('English', ['en-US', 'eng', 'English CC', 'English [SDH]', '英文']),
      ('Spanish', ['es-419', 'Español (Latinoamérica)', 'spa']),
      ('Portuguese', ['pt-BR', 'Português', 'Portuguese - Portuguese(Brazil)']),
      ('Indonesian', ['id', 'ind']),
      ('Arabic', ['ar', 'ara', 'العربية']),
      ('Russian', ['ru', 'Русский']),
    ]) {
      for (final label in labels) {
        expect(
          audioTrackLanguagesMatch(label, language),
          isTrue,
          reason: label,
        );
      }
    }
    for (final (a, b) in [
      ('zh-Hans', 'ja'),
      ('日本語', '中文'),
      ('Signs & Songs', 'English'),
      ('', ''),
    ]) {
      expect(audioTrackLanguagesMatch(a, b), isFalse, reason: '$a / $b');
    }
  });

  test('a track with no name goes by its place, not by its codec', () {
    String numbered(int n) => 'Track $n';
    const alone = AudioTrack('1', null, null, codec: 'aac', channelscount: 6);
    expect(
      audioTrackLabel(alone, tracks: [alone], numbered: numbered),
      'Track 1',
    );

    const two = [
      AudioTrack('1', null, null, codec: 'aac', channels: 'stereo'),
      AudioTrack('2', null, null, codec: 'eac3', channelscount: 6),
      AudioTrack('3', null, null, codec: 'opus', channels: '5.1(side)'),
      AudioTrack('4', null, null, codec: 'aac'),
    ];
    final tracks = [AudioTrack.auto(), AudioTrack.no(), ...two];
    expect(
      [
        for (final track in two)
          audioTrackLabel(track, tracks: tracks, numbered: numbered),
      ],
      ['Track 1', 'Track 2 · 5.1', 'Track 3 · 5.1', 'Track 4'],
    );
    expect(
      audioTrackLabel(
        const AudioTrack('2', null, 'jpn'),
        tracks: tracks,
        numbered: numbered,
      ),
      'Japanese',
    );
  });

  test('a list of subtitles says each language once', () {
    String label(String? title, String? language) =>
        subtitleTrackLabel(SubtitleTrack('1', title, language));
    expect(label(null, 'chi'), 'Chinese');
    expect(label('Chinese', 'chi'), 'Chinese');
    expect(label('chi', 'chi'), 'Chinese');
    expect(label('Signs', 'eng'), 'English · Signs');
    expect(label('episode 1.ass', null), 'episode 1.ass');
  });

  test('keeps None and external tracks readable', () {
    expect(audioTrackLabel(AudioTrack.no()), 'None');
    expect(
      audioTrackLabel(
        AudioTrack.uri('https://example.com/audio', language: 'en'),
      ),
      'English',
    );
  });
}
