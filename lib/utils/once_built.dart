import 'package:flutter/scheduler.dart';

/// Runs [tell] at once, or after the frame while one is being built, when no
/// widget may be told of anything.
void onceBuilt(VoidCallback tell) {
  final scheduler = SchedulerBinding.instance;
  scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks
      ? scheduler.addPostFrameCallback((_) => tell())
      : tell();
}
