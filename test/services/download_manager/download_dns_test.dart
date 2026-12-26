import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/services/download_manager/m_downloader.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/rhttp/rhttp_settings.dart';

import '../../support/test_db.dart';

void main() {
  test('downloads resolve names by the DNS-over-HTTPS setting', () async {
    final db = await openTestDb();
    db.writeTxnSync(
      () => db.settings.putSync(
        Settings()
          ..doHEnabled = true
          ..doHProviderId = 0,
      ),
    );
    final create = MClient.createRhttpClient;
    addTearDown(() {
      MClient.createRhttpClient = create;
      MClient.rhttpPool.clear();
    });
    MClient.rhttpPool.clear();
    final resolvers = <DnsSettings?>[];
    MClient.createRhttpClient = (settings) {
      resolvers.add(settings.dns);
      return MockClient((_) async => throw UnimplementedError());
    };

    expect(M3u8Downloader.httpClient, same(MDownloader.httpClient));
    expect(resolvers.single, isA<DynamicDnsSettings>());
  });
}
