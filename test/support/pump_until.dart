import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

/// Pumps, letting real time pass for streams and Isar queries, until [done]
/// holds; fails after [timeout], naming [what] it waited for. The page's own
/// clock goes on by [step] each time; the real one by as little as it can.
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  String what = 'the condition',
  Duration timeout = const Duration(seconds: 10),
  Duration step = const Duration(milliseconds: 10),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('Waited $timeout for $what');
    }
    await aMoment(tester);
    await tester.pump(step);
  }
}

/// Lets what goes on in real time, a stream or Isar's answer, get ahead.
Future<void> aMoment(WidgetTester tester) => tester.runAsync(
  () => Future<void>.delayed(const Duration(milliseconds: 1)),
);

/// [times] frames of [step] each, with [aMoment] before every one.
Future<void> pumpFrames(
  WidgetTester tester,
  int times, {
  Duration step = const Duration(milliseconds: 100),
}) async {
  for (var i = 0; i < times; i++) {
    await aMoment(tester);
    await tester.pump(step);
  }
}

/// [pumpUntil] of a test without widgets.
Future<void> waitUntil(
  bool Function() done, {
  String what = 'the condition',
  Duration timeout = const Duration(seconds: 10),
  Duration step = const Duration(milliseconds: 1),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('Waited $timeout for $what');
    }
    await Future<void>.delayed(step);
  }
}

/// Does [work] in real time beside an open page. Without pumping it may never
/// end: each read of the page keeps one of Isar's threads until the test
/// pumps, and there is only one per processor.
Future<void> whilePumping(
  WidgetTester tester,
  Future<void> Function() work, {
  String what = 'the work',
}) async {
  var done = false;
  await tester.runAsync(() async {
    unawaited(work().whenComplete(() => done = true));
  });
  await pumpUntil(tester, () => done, what: what);
}

/// Lets the writes under way end: one left in the zone of a widget test, which
/// is dead once the test is over, would hold up every later one.
Future<void> handOverQueue(WidgetTester tester) =>
    whilePumping(tester, () => dbWriteQueue.run(() {}), what: 'the last write');

/// Unmounts the tree and closes [db], which waits for what the tree began.
Future<void> unmountAndClose(WidgetTester tester, Isar db) async {
  await tester.pumpWidget(const SizedBox());
  await handOverQueue(tester);
  await whilePumping(
    tester,
    () => db.close(deleteFromDisk: true),
    what: 'the database to close',
  );
}
