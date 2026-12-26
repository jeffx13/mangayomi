import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/source_deadline.dart';

void main() {
  const quiet = Duration(seconds: 60);

  testWidgets('a call goes on while its requests keep ending', (tester) async {
    String? answer;
    unawaited(
      untilQuiet(quiet, (_) async {
        for (var i = 0; i < 6; i++) {
          await Future.delayed(const Duration(seconds: 50));
          sourceAnswered();
        }
        return 'all';
      }).then((value) => answer = value),
    );
    await tester.pump(const Duration(minutes: 5));
    expect(answer, 'all');
  });

  // The framework fails a test that ends with a timer.
  testWidgets('a request still out when the call ends starts no new wait', (
    tester,
  ) async {
    final late = Completer<void>();
    unawaited(
      untilQuiet(quiet, (_) async {
        unawaited(late.future.then((_) => sourceAnswered()));
      }),
    );
    await tester.pump();
    late.complete();
    await tester.pump();
  });

  testWidgets('and is given up after a quiet minute', (tester) async {
    Object? error;
    unawaited(
      untilQuiet(
        quiet,
        (_) => Completer<void>().future,
        message: 'X',
      ).then((_) {}, onError: (Object e) => error = e),
    );
    await tester.pump(const Duration(seconds: 59));
    expect(error, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect((error! as TimeoutException).message, 'X');
  });
}
