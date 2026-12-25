import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/providers/launch_queue.dart';

void main() {
  testWidgets('steps run in turn, and a slow or failing one holds up none', (
    tester,
  ) async {
    final ran = <String>[];
    final slow = Completer<void>();
    LaunchQueue()
      ..add('first', () async {
        await Future<void>.delayed(const Duration(seconds: 1));
        ran.add('first');
      })
      ..add('failing', () => throw StateError('no'))
      ..add('slow', () => slow.future.then((_) => ran.add('slow')))
      ..add('last', () => ran.add('last'));

    await tester.pump(const Duration(milliseconds: 500));
    expect(ran, isEmpty);
    await tester.pump(const Duration(milliseconds: 600));
    expect(ran, ['first']);
    await tester.pump(LaunchQueue.patience);
    await tester.pump();
    expect(ran, ['first', 'last']);
    slow.complete();
    await tester.pump();
    expect(ran, ['first', 'last', 'slow']);
  });
}
