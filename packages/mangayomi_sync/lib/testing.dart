// The suite every SyncStore runs. The test functions come from the caller, so
// Flutter and plain Dart tests can both run it.
import 'dart:async';

import 'mangayomi_sync.dart';
import 'src/suite/deletion_cases.dart';
import 'src/suite/exchange_cases.dart';
import 'src/suite/merge_cases.dart';
import 'src/suite/same_row_cases.dart';
import 'src/suite/store_cases.dart';
import 'src/suite/sync_suite.dart';

export 'src/suite/sync_suite.dart' show TestBody;

/// Registers the suite with the caller's test functions. [openStore] gives
/// a new, empty store before each test; [closeStore] disposes of it after.
void syncStoreSuite({
  required void Function(String description, TestBody body) test,
  required void Function(TestBody body) setUp,
  required void Function(TestBody body) tearDown,
  required FutureOr<SyncStore> Function() openStore,
  FutureOr<void> Function(SyncStore store)? closeStore,
}) {
  final suite = SyncSuite(test);

  setUp(() async {
    suite
      ..store = await openStore()
      ..now = 1000000
      ..engine = SyncEngine(suite.store, clock: () => suite.now);
  });

  tearDown(() async {
    await closeStore?.call(suite.store);
  });

  suite
    ..exchangeCases()
    ..sameRowCases()
    ..mergeCases()
    ..deletionCases()
    ..storeCases();
}
