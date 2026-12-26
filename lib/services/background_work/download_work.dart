import 'dart:async';

import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/keep_awake.dart';

class DownloadWork {
  DownloadWork._();

  static final instance = DownloadWork._();

  /// Every download scheduled since the queue was last empty.
  final _seen = <int>{};
  StreamSubscription<void>? _progress;

  /// The report owed for changes of the scheduled set, which come one by one.
  Timer? _due;

  void start() {
    scheduledDownloads.addListener(_onScheduled);
    // Progress goes to the queue records, not to the scheduled set; it also
    // takes back a screen that a closing video player let go.
    _progress = downloadRepository.watchPendingStarted().listen((_) {
      syncKeepAwake();
      _report();
    });
  }

  void dispose() {
    scheduledDownloads.removeListener(_onScheduled);
    unawaited(_progress?.cancel());
    _due?.cancel();
    _due = null;
    KeepAwake.release(KeepAwake.downloading);
  }

  void syncKeepAwake() {
    final keep =
        scheduledDownloads.value.isNotEmpty &&
        (settingsRepository.currentOrNull?.keepScreenOnWhileDownloading ??
            false);
    keep
        ? KeepAwake.hold(KeepAwake.downloading)
        : KeepAwake.release(KeepAwake.downloading);
  }

  void _onScheduled() {
    syncKeepAwake();
    final scheduled = scheduledDownloads.value;
    if (scheduled.isEmpty) {
      _seen.clear();
      BackgroundWork.end(BackgroundWorkKind.download);
      return;
    }
    if (_seen.isEmpty) BackgroundWork.begin(BackgroundWorkKind.download);
    _seen.addAll(scheduled);
    _due ??= Timer(const Duration(milliseconds: 500), () {
      _due = null;
      _report(force: true);
    });
  }

  void _report({bool force = false}) {
    final scheduled = scheduledDownloads.value;
    if (scheduled.isEmpty ||
        !BackgroundWork.isRunning(BackgroundWorkKind.download)) {
      return;
    }
    if (!force && !BackgroundWork.wantsReport) return;
    Download? current;
    for (final record in downloadRepository.getByIds([...scheduled]).nonNulls) {
      if (current == null ||
          (record.succeeded ?? 0) > (current.succeeded ?? 0)) {
        current = record;
      }
    }
    final total = current?.total ?? 0;
    String? detail;
    if (current != null && BackgroundWork.showsDetail) {
      final chapter = current.chapter;
      if (!chapter.isLoaded) chapter.loadSync();
      final manga = chapter.value?.manga;
      if (manga != null && !manga.isLoaded) manga.loadSync();
      detail = [manga?.value?.name, chapter.value?.name].nonNulls.join(' - ');
    }
    BackgroundWork.report(
      BackgroundWorkKind.download,
      BackgroundWorkProgress(
        done: _seen.length - scheduled.length,
        total: _seen.length,
        current: total > 0 ? (current!.succeeded ?? 0) / total : null,
        detail: detail,
      ),
    );
  }
}
