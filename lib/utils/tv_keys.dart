import 'package:flutter/services.dart';

/// True for the remote / keyboard "select / OK" keys used across the TV UI.
bool tvIsSelectKey(LogicalKeyboardKey k) =>
    k == LogicalKeyboardKey.select ||
    k == LogicalKeyboardKey.enter ||
    k == LogicalKeyboardKey.numpadEnter ||
    k == LogicalKeyboardKey.gameButtonA ||
    k == LogicalKeyboardKey.space;

DateTime? _okAt;

/// Follows the remote for [tvOkJustPressed].
void watchTvOk() => HardwareKeyboard.instance.addHandler((event) {
  _okAt = tvIsSelectKey(event.logicalKey) ? DateTime.now() : null;
  return false;
});

/// Whether the last key was OK, a moment ago: what shows now answers it.
bool get tvOkJustPressed =>
    DateTime.now().difference(_okAt ?? DateTime(0)) <
    const Duration(seconds: 2);
