import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_background_mixin.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  const sound = AudioTrack('1', null, null);
  bool? soundOnly(List<VideoTrack> video, List<AudioTrack> audio) =>
      isSoundOnly(
        Tracks(
          video: [VideoTrack.auto(), VideoTrack.no(), ...video],
          audio: [AudioTrack.auto(), AudioTrack.no(), ...audio],
        ),
      );

  test('an episode is sound only once its tracks say so', () {
    expect(isSoundOnly(const Tracks()), isNull);
    expect(soundOnly([], []), isNull);
    expect(soundOnly([], [sound]), isTrue);
    expect(soundOnly([const VideoTrack('1', null, null)], [sound]), isFalse);
    expect(soundOnly([const VideoTrack('1', null, null)], []), isFalse);
  });

  test('an address may tell by its name', () {
    bool? web(String address) => isSoundAddress(address, isLocal: false);
    expect(web('https://a.test/1.mp3?sig=1'), isTrue);
    expect(web('https://a.test/1.mp4#t=2'), isFalse);
    expect(web('https://a.test/1.m3u8'), isNull);
    expect(web('https://a.test/watch?file=1.mp3'), isNull);
    expect(isSoundAddress('D:/Book/01.M4B', isLocal: true), isTrue);
    expect(isSoundAddress('D:/Show/01.ts', isLocal: true), isFalse);
  });

  test('a cover inside the file is no picture', () {
    const cover = VideoTrack('1', null, null, image: true, albumart: true);
    expect(soundOnly([cover], [sound]), isTrue);
  });
}
