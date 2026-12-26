import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';

/// Read aloud's settings held in memory, so no test needs a database for them.
List<Override> readAloudSettings({bool readOn = true}) => [
  bookReaderOptionsProvider.overrideWith(_Options.new),
  ttsSpeechRateStateProvider.overrideWith(_Speed.new),
  ttsPitchStateProvider.overrideWith(_Pitch.new),
  ttsReadOnStateProvider.overrideWith(() => _ReadOn(readOn)),
  ttsLanguageStateProvider.overrideWith(_Language.new),
  defaultDoubleTapToSkipLengthStateProvider.overrideWith(_Skip.new),
  sleepMinutesStateProvider.overrideWith(_SleepMinutes.new),
  speedScaleStateProvider.overrideWith(_Scale.new),
];

class _Options extends BookReaderOptionsNotifier {
  @override
  BookReaderOptions build() => BookReaderOptions();
  @override
  void set(void Function(BookReaderOptions o) change) {
    final next = state.copy();
    change(next);
    state = next;
  }
}

class _Speed extends TtsSpeechRateState {
  @override
  double build() => 1;
  @override
  void set(double value) => state = value;
}

class _Pitch extends TtsPitchState {
  @override
  double build() => 1;
  @override
  void set(double value) => state = value;
}

class _ReadOn extends TtsReadOnState {
  _ReadOn(this.on);
  final bool on;
  @override
  bool build() => on;
  @override
  void set(bool value) => state = value;
}

class _Language extends TtsLanguageState {
  @override
  String? build() => null;
}

class _SleepMinutes extends SleepMinutesState {
  @override
  int build() => 30;
  @override
  void set(int value) => state = value;
}

class _Scale extends SpeedScaleState {
  @override
  SpeedScale build() => (step: 0.1, slowest: 0.5, fastest: 8);
  @override
  void set(SpeedScale scale) => state = scale;
}

class _Skip extends DefaultDoubleTapToSkipLengthState {
  @override
  int build() => 10;
}
