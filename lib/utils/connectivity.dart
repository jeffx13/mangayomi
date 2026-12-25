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

/// Whether [connectivity] includes a link that is not billed by the amount.
bool isUnmetered(List<ConnectivityResult> connectivity) =>
    connectivity.contains(ConnectivityResult.wifi) ||
    connectivity.contains(ConnectivityResult.ethernet);
