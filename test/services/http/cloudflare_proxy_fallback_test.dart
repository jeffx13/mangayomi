import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/http/cf_proxy_store.dart';
import 'package:mangayomi/services/http/cloudflare_challenge.dart';
import 'package:mangayomi/services/http/webview_server.dart';

void main() {
  late Directory directory;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    directory = Directory.systemTemp.createTempSync('cf_proxy');
    isar = await Isar.open(
      [SettingsSchema],
      directory: directory.path,
      name: 'cf_proxy_${directory.path.hashCode}',
    );
    isar.writeTxnSync(() => isar.settings.putSync(Settings()));
  });

  tearDownAll(() async {
    await isar.close(deleteFromDisk: true);
    directory.deleteSync(recursive: true);
  });

  test(
    'a bypass proxy that is off leaves the solve to the web view',
    () async {
      CfProxyStore.setUrl('http://127.0.0.1:1/v1');
      await dbWriteQueue.run(() async {});
      expect(CfProxyStore.url, isNotEmpty);
      // Stands in for the app's own web view server.
      final webview = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      webview.listen(
        (r) => r.response
          ..write('{"result": true}')
          ..close(),
      );
      cfPort = webview.port;
      final request = http.Request('GET', Uri.parse('https://site.example/'));
      final challenge = http.Response(
        '',
        403,
        headers: {'cf-mitigated': 'challenge'},
        request: request,
      );

      expect(
        await ResolveCloudFlareChallenge(true)
            .shouldAttemptRetryOnResponse(challenge),
        isTrue,
      );
      await webview.close(force: true);
    },
    // Linux has no web view resolver to fall back to.
    skip: Platform.isLinux,
  );
}
