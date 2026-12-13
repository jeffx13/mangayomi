import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether [connectivity] includes a link that is not billed by the amount.
bool isUnmetered(List<ConnectivityResult> connectivity) =>
    connectivity.contains(ConnectivityResult.wifi) ||
    connectivity.contains(ConnectivityResult.ethernet);
