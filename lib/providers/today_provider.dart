import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The day it is. What says "Today" watches it.
final todayProvider = NotifierProvider.autoDispose<Today, DateTime>(Today.new);

class Today extends Notifier<DateTime> {
  /// The time, which a test sets.
  DateTime now() => DateTime.now();

  @override
  DateTime build() {
    final at = now();
    final midnight = Timer(
      DateTime(at.year, at.month, at.day + 1).difference(at),
      ref.invalidateSelf,
    );
    // Timers stand still while a phone sleeps, so coming back asks as well.
    final back = AppLifecycleListener(onResume: ref.invalidateSelf);
    ref.onDispose(() {
      midnight.cancel();
      back.dispose();
    });
    return DateTime(at.year, at.month, at.day);
  }
}
