import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';

void main() {
  tearDown(() {
    downloadsPaused.value = false;
    clearStartedDespitePause();
  });

  test('a download started despite the pause gets a slot, the rest do not', () {
    downloadsPaused.value = true;
    startDespitePause(1);

    expect(isDownloadPausedFor(1), isFalse);
    expect(isDownloadPausedFor(2), isTrue);
    expect(
      DownloadGate.instance.acquire(
        id: 2,
        sourceKey: 'a',
        maxConcurrent: 1,
        delaySeconds: 0,
      ),
      throwsA(isA<DownloadsPausedException>()),
    );
  });

  test('it ends with the download and with the resume', () {
    downloadsPaused.value = true;
    startDespitePause(1);
    unscheduleDownload(1);
    expect(isDownloadPausedFor(1), isTrue);

    startDespitePause(1);
    clearStartedDespitePause();
    expect(isDownloadPausedFor(1), isTrue);
  });

  test('nothing is paused while the queue runs', () {
    expect(isDownloadPausedFor(1), isFalse);
  });
}
