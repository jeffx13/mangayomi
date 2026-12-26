import 'dart:async';

import 'package:flutter/widgets.dart';

/// Messages a screen reader keeps open: what waits for Undo waits for them.
final keptMessages = ValueNotifier<int>(0);

/// Runs [act] now, or once no kept message is open.
void onceMessagesAreGone(VoidCallback act) {
  if (keptMessages.value == 0) return act();
  void gone() {
    if (keptMessages.value > 0) return;
    keptMessages.removeListener(gone);
    act();
  }

  keptMessages.addListener(gone);
}

/// Also as the app is left. The returned function cancels.
void Function() afterUndo(void Function() act) {
  Timer? timer;
  AppLifecycleListener? leaving;
  var done = false;
  void stop() {
    done = true;
    timer?.cancel();
    leaving?.dispose();
    leaving = null;
  }

  void go() {
    if (done) return;
    stop();
    act();
  }

  // The message stays for ten seconds.
  timer = Timer(const Duration(seconds: 11), () => onceMessagesAreGone(go));
  leaving = AppLifecycleListener(onHide: go);
  return stop;
}
