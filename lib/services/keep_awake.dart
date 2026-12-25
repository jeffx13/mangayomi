import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// The screen stays on while anyone holds it: readers, downloads, and work a
/// locked phone would cut off.
abstract final class KeepAwake {
  /// The owner of every reader.
  static const reading = 'reading';

  /// The owner of the downloads.
  static const downloading = 'downloading';

  /// The owner of the requests of paired devices.
  static const serving = 'serving';

  static final _owners = <Object>{};
  static final _expiring = <Object, Timer>{};

  /// Switches the screen lock; replaced in tests.
  @visibleForTesting
  static Future<void> Function(bool on) apply = (on) async {
    try {
      await (on ? WakelockPlus.enable() : WakelockPlus.disable());
    } catch (error) {
      AppLogger.log('keep awake: $error', logLevel: LogLevel.warning);
    }
  };

  static bool get isHeld => _owners.isNotEmpty;

  /// Holding again switches it on again: the video player's package may have
  /// switched it off.
  static void hold(Object owner) {
    _owners.add(owner);
    apply(true);
  }

  /// Keeps the screen on for [owner] until it has not asked for [time].
  static void holdFor(Object owner, Duration time) {
    _expiring[owner]?.cancel();
    hold(owner);
    _expiring[owner] = Timer(time, () => release(owner));
  }

  static void release(Object owner) {
    _expiring.remove(owner)?.cancel();
    if (_owners.remove(owner) && _owners.isEmpty) apply(false);
  }
}
