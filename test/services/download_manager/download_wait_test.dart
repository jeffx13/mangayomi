import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';

void main() {
  DownloadWait? wait(List<ConnectivityResult> c, {bool onlyOnWifi = false}) =>
      downloadWaitFor(c, onlyOnWifi: onlyOnWifi);

  test('offline waits for the network, whatever the setting', () {
    expect(wait([ConnectivityResult.none]), DownloadWait.network);
    expect(
      wait([ConnectivityResult.none], onlyOnWifi: true),
      DownloadWait.network,
    );
  });

  test('mobile data waits for Wi-Fi only when downloads are Wi-Fi only', () {
    expect(wait([ConnectivityResult.mobile]), isNull);
    expect(
      wait([ConnectivityResult.mobile], onlyOnWifi: true),
      DownloadWait.wifi,
    );
    expect(wait([ConnectivityResult.wifi], onlyOnWifi: true), isNull);
    expect(wait([ConnectivityResult.ethernet], onlyOnWifi: true), isNull);
  });
}
