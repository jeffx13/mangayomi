import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/m_extension_server.dart';

import '../support/test_db.dart';

void main() {
  setUpAll(openTestDb);

  test('the local server stands in for a typed address, which stays', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    addTearDown(() => MExtensionServerPlatform.forThisRun = null);
    final server = MExtensionServerPlatform(container);
    String? saved() => settingsRepository.current.androidProxyServer;
    final address = androidProxyServerStateProvider;
    container.listen(address, (_, _) {});

    // An earlier local server's address makes way for the new one.
    await server.use('http://127.0.0.1:50001');
    await settingsRepository.update((_) {});
    expect(saved(), 'http://127.0.0.1:50001');

    container.read(address.notifier).set('192.168.1.20');
    await settingsRepository.update((_) {});
    await server.use('http://127.0.0.1:50002');
    await settingsRepository.update((_) {});
    expect(saved(), 'http://192.168.1.20:8080');
    expect(container.read(address), 'http://127.0.0.1:50002');
  });
}
