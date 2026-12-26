import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

/// Whether the next episode starts by itself.
final autoPlayNextEpisodeProvider = NotifierProvider<AutoPlayNext, bool>(
  () => AutoPlayNext(
    (s) => s.autoPlayNextEpisode,
    (s, value) => s.autoPlayNextEpisode = value,
  ),
);

/// Whether a book's next file does.
final autoPlayNextFileProvider = NotifierProvider<AutoPlayNext, bool>(
  () => AutoPlayNext(
    (s) => s.autoPlayNextFile,
    (s, value) => s.autoPlayNextFile = value,
  ),
);

/// The switch for what plays: a book's where it is [sound] alone.
NotifierProvider<AutoPlayNext, bool> autoPlayNextOf({required bool sound}) =>
    sound ? autoPlayNextFileProvider : autoPlayNextEpisodeProvider;

class AutoPlayNext extends Notifier<bool> {
  AutoPlayNext(this._read, this._write);

  final bool? Function(Settings) _read;
  final void Function(Settings, bool) _write;

  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return _read(settingsRepository.current) ?? true;
  }

  void toggle() => set(!state);

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => _write(s, value));
  }
}
