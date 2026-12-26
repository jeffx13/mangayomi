import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_queue_order.dart';

import '../../support/test_db.dart';

void main() {
  setUp(() async {
    await openTestDb();
    downloadsPaused.value = false;
  });

  tearDown(() {
    downloadsPaused.value = false;
    clearStartedDespitePause();
  });

  Future<void> acquire(
    int id, {
    String? source,
    int slots = 1,
    int delay = 0,
  }) => DownloadGate.instance.acquire(
    id: id,
    sourceKey: source ?? 'source',
    maxConcurrent: slots,
    delaySeconds: delay,
  );

  /// Asks the gate for a slot for each id, one source, one at a time, and
  /// records the order the slots are handed out in.
  Future<List<int>> runThroughGate(
    List<int> arrivals, {
    List<int> lateArrivals = const [],
  }) async {
    final granted = <int>[];
    final done = Completer<void>();
    final total = arrivals.length + lateArrivals.length;
    void request(int id) {
      DownloadGate.instance
          .acquire(
            id: id,
            sourceKey: 'source',
            maxConcurrent: 1,
            delaySeconds: 0,
          )
          .then((_) async {
            granted.add(id);
            // The first download is running: the late ones reach the gate now.
            if (granted.length == 1) lateArrivals.forEach(request);
            await Future<void>.delayed(Duration.zero);
            DownloadGate.instance.release('source');
            if (granted.length == total) done.complete();
          });
    }

    arrivals.forEach(request);
    await done.future;
    return granted;
  }

  test('waiting downloads start in the order the queue screen lists', () async {
    // Queued newest first (as a chapter list sorted descending would), with a
    // retried chapter reaching the gate after the rest.
    final granted = await runThroughGate([110, 109, 108], lateArrivals: [101]);
    // 110 had the gate to itself; everything after goes top to bottom.
    expect(granted, [110, 101, 108, 109]);

    final listed = DownloadQueueOrder.sorted([
      for (final id in [110, 109, 108, 101])
        Download(
          id: id,
          succeeded: 0,
          failed: 0,
          total: 100,
          isDownload: false,
          isStartDownload: true,
        ),
    ]).map((d) => d.id);
    expect(listed, [101, 108, 109, 110]);
  });

  test('a manual order still comes first', () async {
    DownloadQueueOrder.setOrder([109]);
    await dbWriteQueue.run(() {});
    final granted = await runThroughGate([101], lateArrivals: [110, 108, 109]);
    expect(granted, [101, 109, 108, 110]);
  });

  test('pausing turns away waiting and new downloads', () async {
    final first = acquire(1);
    final waiting = acquire(2);
    await first;

    downloadsPaused.value = true;
    DownloadGate.instance.pause();
    await expectLater(waiting, throwsA(isA<DownloadsPausedException>()));
    await expectLater(acquire(3), throwsA(isA<DownloadsPausedException>()));
    DownloadGate.instance.release('source');

    downloadsPaused.value = false;
    await acquire(3);
    DownloadGate.instance.release('source');
  });

  test('a download started despite the pause gets a slot until it ends, the '
      'queue still paused', () async {
    downloadsPaused.value = true;
    startDespitePause(1);
    expect(isDownloadPausedFor(1), isFalse);
    expect(isDownloadPausedFor(2), isTrue);
    await expectLater(acquire(2), throwsA(isA<DownloadsPausedException>()));
    await acquire(1);
    DownloadGate.instance.release('source');

    unscheduleDownload(1);
    expect(isDownloadPausedFor(1), isTrue);
    startDespitePause(1);
    clearStartedDespitePause();
    expect(isDownloadPausedFor(1), isTrue);
  });

  test('two slots serve two sources, and one source one at a time', () async {
    final granted = <int>[];
    for (final (id, source) in [(1, 'a'), (2, 'a'), (3, 'b'), (4, 'c')]) {
      unawaited(
        acquire(id, source: source, slots: 2).then((_) => granted.add(id)),
      );
    }
    await pumpEventQueue();
    expect(granted, [1, 3]);
    DownloadGate.instance.release('a');
    await pumpEventQueue();
    expect(granted, [1, 3, 2]);
    DownloadGate.instance.release('b');
    await pumpEventQueue();
    expect(granted, [1, 3, 2, 4]);
    DownloadGate.instance.release('a');
    DownloadGate.instance.release('c');
  });

  test('a cancelled download leaves the gate without taking a slot', () async {
    await acquire(1, source: 'one');
    // A minute's start delay, which the next one must not wait out.
    final cancelled = expectLater(
      acquire(2, source: 'two', delay: 60),
      throwsA(isA<DownloadCancelledException>()),
    );
    DownloadGate.instance.cancel(2);
    await cancelled;
    DownloadGate.instance.release('one');
    await acquire(3, source: 'three').timeout(const Duration(seconds: 2));
    DownloadGate.instance.release('three');
  });

  test('offline waits for the network, mobile data for Wi-Fi only when '
      'downloads are Wi-Fi only', () {
    for (final (connection, onlyOnWifi, waits) in [
      (ConnectivityResult.none, false, DownloadWait.network),
      (ConnectivityResult.none, true, DownloadWait.network),
      (ConnectivityResult.mobile, false, null),
      (ConnectivityResult.mobile, true, DownloadWait.wifi),
      (ConnectivityResult.wifi, true, null),
      (ConnectivityResult.ethernet, true, null),
    ]) {
      expect(
        downloadWaitFor([connection], onlyOnWifi: onlyOnWifi),
        waits,
        reason: '${connection.name}, Wi-Fi only: $onlyOnWifi',
      );
    }
  });

  test('scheduled downloads notify as they come and go', () {
    final seen = <Set<int>>[];
    void listener() => seen.add(scheduledDownloads.value);
    scheduledDownloads.addListener(listener);
    addTearDown(() => scheduledDownloads.removeListener(listener));

    expect(scheduleDownload(901), isTrue);
    expect(scheduleDownload(901), isFalse);
    expect(scheduleDownload(902), isTrue);
    unscheduleDownload(901);
    unscheduleDownload(901);
    unscheduleDownload(902);

    expect(seen, [
      {901},
      {901, 902},
      {902},
      <int>{},
    ]);
  });

  test('moves a download or a whole series to the top or the bottom', () {
    // Series A: 1, 3, 5. Series B: 2, 4.
    final ids = [1, 2, 3, 4, 5];
    bool seriesA(int id) => id.isOdd;
    expect(DownloadQueueOrder.move(ids, (id) => id == 4, toTop: true), [
      4, 1, 2, 3, 5, //
    ]);
    expect(DownloadQueueOrder.move(ids, (id) => id == 1, toTop: false), [
      2, 3, 4, 5, 1, //
    ]);
    expect(DownloadQueueOrder.move(ids, seriesA, toTop: true), [
      1, 3, 5, 2, 4, //
    ]);
    expect(DownloadQueueOrder.move(ids, seriesA, toTop: false), [
      2, 4, 1, 3, 5, //
    ]);
  });
}
