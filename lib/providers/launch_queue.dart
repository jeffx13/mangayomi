import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/error_toast.dart';

/// Runs [step] and records its failure, so that it takes nothing else with it.
Future<void> launchStep(String source, FutureOr<void> Function() step) async {
  try {
    await step();
  } catch (error, stack) {
    recordError(error, stack: stack, source: source);
  }
}

/// What the app's start puts off, one step after another in the order added,
/// so that it doesn't all crowd the UI thread while the first page is used.
class LaunchQueue {
  /// How long a step holds up the next: one waiting for the network runs on.
  static const patience = Duration(seconds: 3);

  Future<void> _last = Future.value();

  void add(String source, FutureOr<void> Function() step) {
    _last = _last.then((_) async {
      // A turn of the event loop for what waits: touches, a frame.
      await Future<void>(() {});
      await launchStep(source, step).timeout(patience, onTimeout: () {});
    });
  }
}

final launchQueueProvider = Provider((ref) => LaunchQueue());
