import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether there is no link at all; false where that cannot be told.
Future<bool> isOffline() async {
  try {
    final links = await Connectivity().checkConnectivity();
    return links.contains(ConnectivityResult.none);
  } catch (_) {
    return false;
  }
}

/// Told each time the network changes to one that connects.
Stream<void> get connectionBack => Connectivity().onConnectivityChanged.where(
  (links) => !links.contains(ConnectivityResult.none),
);

/// Where there is no link now, calls [waiting] and, once one returns,
/// [retry]: once, told by the system, nothing asks again and again. Returns
/// what calls it off.
void Function() retryWhenOnline(
  void Function() retry, {
  void Function()? waiting,
}) {
  StreamSubscription<List<ConnectivityResult>>? links;
  var off = false;
  unawaited(() async {
    if (!await isOffline() || off) return;
    waiting?.call();
    links = Connectivity().onConnectivityChanged.listen((now) {
      if (now.contains(ConnectivityResult.none)) return;
      unawaited(links?.cancel());
      links = null;
      retry();
    }, onError: (Object _) {});
  }());
  return () {
    off = true;
    unawaited(links?.cancel());
  };
}

/// Whether [connectivity] includes a link that is not billed by the amount.
bool isUnmetered(List<ConnectivityResult> connectivity) =>
    connectivity.contains(ConnectivityResult.wifi) ||
    connectivity.contains(ConnectivityResult.ethernet);
