import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/sync.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/pump_until.dart';
import '../../../support/test_app.dart';
import '../../../support/test_db.dart';

void main() {
  setUpAll(() async {
    await openTestDb();
    isar.writeTxnSync(
      () => isar.syncPreferences.putSync(
        SyncPreference(
          syncId: 1,
          server: SyncPreference.thisDeviceHost,
          syncOn: true,
          autoSyncFrequency: 600,
        ),
      ),
    );
  });

  testWidgets('sync switched off keeps the chosen interval', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const Scaffold(body: SingleChildScrollView(child: SyncSettings())),
        ),
      ),
    );
    SyncPreference prefs() => isar.syncPreferences.getSync(1)!;
    await pumpUntil(
      tester,
      () => find.text('Every 10 minutes').evaluate().isNotEmpty,
    );
    await tester.tap(find.text('Sync automatically'));
    await pumpUntil(tester, () => !prefs().syncOn);
    expect(prefs().autoSyncFrequency, 600);
    await unmountAndClose(tester, isar);
  });
}
