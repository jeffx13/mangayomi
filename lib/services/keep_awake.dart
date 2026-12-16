import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on while anything wants it: the readers, and downloads
/// when the setting asks for it. The screen goes back to the system's
/// timeout only when the last one lets go.
abstract final class KeepAwake {
  /// The owner of every reader.
  static const reading = 'reading';

  /// The owner of the downloads.
  static const downloading = 'downloading';

  static final _owners = <Object>{};

  /// Switches the screen lock; replaced in tests.
  @visibleForTesting
  static Future<void> Function(bool on) apply = (on) =>
      on ? WakelockPlus.enable() : WakelockPlus.disable();

  static bool get isHeld => _owners.isNotEmpty;

  /// Keeps the screen on for [owner]. Asking again for one that holds it
  /// switches the lock on once more, as a video player's own package may have
  /// switched it off.
  static void hold(Object owner) {
    _owners.add(owner);
    apply(true);
  }

  static void release(Object owner) {
    if (_owners.remove(owner) && _owners.isEmpty) apply(false);
  }
}
