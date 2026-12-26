import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/db.dart' as app;
import 'package:mangayomi/services/source_workers.dart';

import 'test_paths.dart';

/// The app's own database, empty but for its first settings. It goes with the
/// test, or with the whole file when opened in `setUpAll`; a widget test with
/// transactions under way closes it itself, by `unmountAndClose`. What listens
/// to it has to end first, by an `addTearDown` after this and no `tearDown`:
/// Isar writes into freed memory otherwise.
Future<Isar> openTestDb() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  // A worker would keep the database open for the next test.
  sourceWorkers.size = 0;
  // The binding refuses every request, that for Isar's library too.
  final blocked = HttpOverrides.current;
  HttpOverrides.global = null;
  await Isar.initializeIsarCore(download: true);
  HttpOverrides.global = blocked;
  final db = app.isar = await StorageProvider().initDB(testFolder().path);
  addTearDown(() async {
    if (!db.isOpen) return;
    // A read of the last page answers into a test that is over: with few
    // threads, closing would wait for it for good.
    await db
        .close(deleteFromDisk: true)
        .timeout(const Duration(seconds: 5), onTimeout: () => false);
  });
  return db;
}
