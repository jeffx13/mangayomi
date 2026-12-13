import 'package:flutter_test/flutter_test.dart';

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
