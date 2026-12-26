import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/utils/patient_mpv.dart';

/// A file's track in mpv, and what the next file goes by: `auto`, `no` or a
/// number.
class _Mpv {
  _Mpv({this.own = '1', this.option = 'auto'}) {
    play(own);
  }

  /// The track `auto` picks in the file.
  String own;
  String option;
  late String track;
  final said = <String>[];

  void play(String file) {
    own = file;
    track = option == 'auto' ? own : option;
  }

  Future<void> set(String name, String value) async {
    said.add('$name $value');
    if (name != 'vid') return;
    option = value;
    track = value == 'auto' ? own : value;
  }

  Future<String> get(String name) async =>
      name == 'options/vid' ? option : track;
}

void main() {
  /// As media_kit tells mpv of a surface, or of none.
  Future<void> surface(
    NewDecoder decoder,
    _Mpv mpv, {
    bool none = false,
  }) async {
    await decoder.through('vo', 'null', set: mpv.set, get: mpv.get);
    final output = none ? 'null' : 'gpu';
    await decoder.through('vo', output, set: mpv.set, get: mpv.get);
  }

  test('the track waits while the picture gets another surface', () async {
    final mpv = _Mpv(own: '2');
    await surface(NewDecoder(), mpv);
    expect(mpv.said, ['vid no', 'vo null', 'vo gpu', 'vid auto']);
    expect(mpv.track, '2');
  });

  test('and while another way to decode is picked', () async {
    final mpv = _Mpv();
    await NewDecoder().through('hwdec', 'no', set: mpv.set, get: mpv.get);
    expect(mpv.said, ['vid no', 'hwdec no', 'vid auto']);
  });

  test('a track that was picked comes back', () async {
    final mpv = _Mpv(option: '3');
    await surface(NewDecoder(), mpv);
    expect(mpv.track, '3');
  });

  test('a track taken off by the app is left', () async {
    final mpv = _Mpv(option: 'no');
    await surface(NewDecoder(), mpv);
    expect(mpv.said, ['vo null', 'vo gpu']);
  });

  test('without a surface no picture plays, nor in the next file', () async {
    final (mpv, decoder) = (_Mpv(), NewDecoder());
    await surface(decoder, mpv);
    await surface(decoder, mpv, none: true);
    expect(mpv.track, 'no');
    mpv.play('4');
    expect(mpv.track, 'no');
    await surface(decoder, mpv);
    expect(mpv.track, '4');
  });
}
