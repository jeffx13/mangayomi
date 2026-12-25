import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/download_round.dart';

void main() {
  test('failures are tried once more, then told with what succeeded', () async {
    var empty = true;
    final failed = <int>{};
    final retried = <List<int>>[];
    final told = <(int, List<int>)>[];
    final round = DownloadRound(
      queueEmpty: () async => empty,
      stillFailed: failed.contains,
      pause: Duration.zero,
    );
    Future<void> settle() => round.settle(
      retry: retried.add,
      tell: (done, ids) => told.add((done, ids)),
    );
    void fail(int id) {
      failed.add(id);
      round.failed(id);
    }

    round.succeeded(1);
    fail(2);
    fail(3);
    empty = false;
    await settle();
    expect(retried, isEmpty);

    empty = true;
    await settle();
    await pumpEventQueue();
    expect(retried, [
      [2, 3],
    ]);
    expect(told, isEmpty);
    expect(round.isRetry(2), isTrue);

    round.succeeded(2);
    failed.remove(2);
    fail(3);
    await settle();
    await pumpEventQueue();
    expect(retried, hasLength(1));
    expect(told.single.$1, 2);
    expect(told.single.$2, [3]);

    // The next round starts clean: cancelled meanwhile, nothing to tell.
    fail(4);
    await settle();
    failed.remove(4);
    await pumpEventQueue();
    expect(retried, hasLength(1));
    expect(told, hasLength(1));
  });
}
