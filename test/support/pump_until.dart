import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';

/// Pumps, letting real time pass for streams and Isar queries, until [done]
/// holds; fails with [TestFailure] after [timeout].
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 10),
  Duration step = const Duration(milliseconds: 10),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('pumpUntil: condition not met within $timeout');
    }
    await tester.runAsync(() => Future<void>.delayed(step));
    await tester.pump(step);
  }
}

/// Unmounts the tree and closes [db] while pumping. Isar's close waits for
/// every async transaction still running, and one the tree started finishes
/// only while this test pumps: closed after the test, it would wait forever.
Future<void> unmountAndClose(WidgetTester tester, Isar db) async {
  await tester.pumpWidget(const SizedBox());
  var closed = false;
  db.close(deleteFromDisk: true).whenComplete(() => closed = true);
  await pumpUntil(tester, () => closed);
}
