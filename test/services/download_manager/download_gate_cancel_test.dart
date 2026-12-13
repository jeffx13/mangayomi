import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';

void main() {
  test('a cancelled download leaves the gate without taking a slot', () async {
    final gate = DownloadGate.instance;
    Future<void> acquire(int id) => gate.acquire(
      id: id,
      sourceKey: 'source$id',
      maxConcurrent: 1,
      delaySeconds: 60,
    );
    // Delay 0 for the first so it holds the only slot at once.
    await gate.acquire(
      id: 1,
      sourceKey: 'source1',
      maxConcurrent: 1,
      delaySeconds: 0,
    );
    final cancelled = acquire(2);
    final outcome = expectLater(
      cancelled,
      throwsA(isA<DownloadCancelledException>()),
    );
    gate.cancel(2);
    await outcome;
    // With the ghost waiter gone, the slot goes straight to the next download
    // instead of waiting out a minute-long start delay for the cancelled one.
    gate.release('source1');
    var started = false;
    final next = gate.acquire(
      id: 3,
      sourceKey: 'source3',
      maxConcurrent: 1,
      delaySeconds: 0,
    );
    unawaited(next.then((_) => started = true));
    await next.timeout(const Duration(seconds: 2));
    expect(started, isTrue);
    gate.release('source3');
  });
}
