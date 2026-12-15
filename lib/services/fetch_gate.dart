import 'dart:async';

/// Caps how many source rows fetch at once.
///
/// Every row used to call getPopular/search in initState, so opening the
/// screen fired one isolate evaluation per installed source simultaneously —
/// the more extensions installed, the worse the stall. Gating it to a
/// handful in flight keeps the device's isolate pool from being flooded
/// while still finishing the full scan in the background.
///
/// A fetch that takes longer than [patience] goes on without its slot, so a
/// source that hangs does not keep the others waiting.
class FetchGate {
  FetchGate(this._maxConcurrent, {this.patience = const Duration(seconds: 10)});
  final int _maxConcurrent;
  final Duration patience;
  int _active = 0;
  final _waiting = <Completer<void>>[];

  /// Waits for a slot, and returns what frees it.
  Future<void Function()> acquire() async {
    if (_active < _maxConcurrent) {
      _active++;
    } else {
      final completer = Completer<void>();
      _waiting.add(completer);
      await completer.future;
    }
    late final Timer timer;
    void release() {
      if (!timer.isActive) return;
      timer.cancel();
      _release();
    }

    timer = Timer(patience, _release);
    return release;
  }

  void _release() {
    if (_waiting.isNotEmpty) {
      _waiting.removeAt(0).complete();
    } else {
      _active--;
    }
  }
}
