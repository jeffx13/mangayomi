import 'dart:async';

// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/fetch_gate.dart';

void main() {
  test('lets only so many fetch at once, then the rest in turn', () async {
    final gate = FetchGate(2);
    final started = <int>[];
    final finish = [for (var i = 0; i < 5; i++) Completer<void>()];
    var active = 0;
    var mostActive = 0;

    final fetches = [
      for (var i = 0; i < 5; i++)
        () async {
          final release = await gate.acquire();
          try {
            started.add(i);
            active++;
            if (active > mostActive) mostActive = active;
            await finish[i].future;
            active--;
          } finally {
            release();
          }
        }(),
    ];

    await pumpEventQueue();
    expect(started, [0, 1]);

    finish[1].complete();
    await pumpEventQueue();
    expect(started, [0, 1, 2]);

    for (final completer in finish) {
      if (!completer.isCompleted) completer.complete();
    }
    await Future.wait(fetches);
    expect(started, [0, 1, 2, 3, 4]);
    expect(mostActive, 2);
  });

  test(
    'a new acquire cannot take the slot a release handed to a waiter',
    () async {
      final gate = FetchGate(1);
      final release = await gate.acquire();
      var waiterIn = false;
      gate.acquire().then((_) => waiterIn = true);
      release();
      var newcomerIn = false;
      gate.acquire().then((_) => newcomerIn = true);
      await pumpEventQueue();
      expect(waiterIn, isTrue);
      expect(newcomerIn, isFalse);
    },
  );

  test('a fetch that hangs loses its slot, once', () {
    fakeAsync((time) {
      final gate = FetchGate(1, patience: const Duration(minutes: 1));
      late void Function() first;
      late void Function() second;
      gate.acquire().then((release) => first = release);
      gate.acquire().then((release) => second = release);
      time.elapse(const Duration(minutes: 1));
      // The first one ends at last: the slot is the second one's by now.
      first();
      var thirdIn = false;
      gate.acquire().then((_) => thirdIn = true);
      time.flushMicrotasks();
      expect(thirdIn, isFalse);
      second();
      time.flushMicrotasks();
      expect(thirdIn, isTrue);
    });
  });
}
