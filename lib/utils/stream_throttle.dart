import 'dart:async';

/// [source] with bursts collapsed: its first event at once, then at most one
/// per [window], always ending on the latest. A library update writes every
/// title in turn, and each write used to rebuild the library from scratch.
Stream<T> throttleLatest<T>(Stream<T> source, Duration window) {
  late final StreamController<T> out;
  StreamSubscription<T>? sub;
  Timer? timer;
  late T pending;
  var hasPending = false;

  void flush() {
    timer = null;
    if (!hasPending) return;
    hasPending = false;
    out.add(pending);
    timer = Timer(window, flush);
  }

  out = StreamController<T>(
    onListen: () {
      sub = source.listen(
        (event) {
          if (timer == null) {
            out.add(event);
            timer = Timer(window, flush);
          } else {
            pending = event;
            hasPending = true;
          }
        },
        onError: out.addError,
        onDone: () {
          timer?.cancel();
          if (hasPending) out.add(pending);
          out.close();
        },
      );
    },
    onPause: () => sub?.pause(),
    onResume: () => sub?.resume(),
    onCancel: () {
      timer?.cancel();
      return sub?.cancel();
    },
  );
  return out.stream;
}
