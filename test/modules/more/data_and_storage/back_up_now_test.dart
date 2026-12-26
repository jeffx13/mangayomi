import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/more/data_and_storage/data_and_storage.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/pump_until.dart';
import '../../../support/test_app.dart';
import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

void main() {
  testWidgets('Back up now writes a backup at once, asking nothing', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('back_up_now');
    addTearDown(() => folder.deleteSync(recursive: true));
    useTestFolders();
    await tester.runAsync(() async {
      await openTestDb();
      await isar.writeTxn(
        () async => isar.settings.put(
          (await isar.settings.get(227))!
            ..autoBackupLocation = folder.path
            ..backupSignIns = false,
        ),
      );
    });

    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const Scaffold(body: SingleChildScrollView(child: BackupSettings())),
        ),
      ),
    );
    expect(find.text('Everything but keys and sign-ins'), findsOneWidget);
    await tester.tap(find.text('Back up now'));
    await pumpUntil(
      tester,
      () => folder.listSync().any((f) => f.path.endsWith('.backup')),
      what: 'the backup',
    );
    // Its message too, which would outlive the test.
    final said = find.textContaining('Backup created');
    await pumpUntil(tester, () => said.evaluate().isNotEmpty, what: 'its word');
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    await unmountAndClose(tester, isar);
  });
}
