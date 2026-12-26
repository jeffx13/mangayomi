import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/new_chapters/new_chapters.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';

/// What a button of the new chapters' notification does without opening the
/// app. [request] is the phone's: the action, the chapters the notification
/// told of and the seconds it gives. Returns once it may be closed again.
Future<void> runNotificationAction(
  ProviderContainer container,
  Object? request, {
  required Future<void> stop,
}) async {
  final asked = request is Map ? request : const {};
  final chapters = chapterRepository
      .getAllByIds([...(asked['chapters'] as List? ?? const []).cast<int>()])
      .nonNulls
      .toList();
  if (chapters.isEmpty) return;
  switch (asked['action']) {
    case 'mark':
      markChapters(
        [
          for (final chapter in chapters)
            if (!(chapter.isRead ?? false)) chapter,
        ],
        read: true,
        // Told at once: no message with Undo is up.
        toTrackers: (highest) {
          for (final chapter in highest) {
            chapter.updateTrackChapterRead(container);
          }
          return () {};
        },
      );
      // Sync goes now, as it does when the app is left after marking by hand.
      await Future.any([
        Future.wait([
          container.read(trackerSyncProvider.notifier).settled(),
          syncIfIdle(container),
        ]),
        stop,
      ]);
      await syncNewChapterBadge();
    case 'download':
      await downloadRepository.enqueueAll(chapters, byItself: false);
      restartQueue(container);
      await _downloaded(
        Duration(seconds: asked['seconds'] as int? ?? 20),
        stop,
      );
  }
}

/// Waits for the queue to run empty, for as long as [budget] and [stop] allow.
Future<void> _downloaded(Duration budget, Future<void> stop) async {
  final over = Completer<void>();
  Future<void> look() async {
    final pending = await downloadRepository.getPendingStarted();
    // Nothing comes of a queue that is paused or waits for a network.
    final nothing =
        pending.isEmpty || downloadsPaused.value || downloadWait.value != null;
    if (nothing && !over.isCompleted) over.complete();
  }

  final changes = downloadRepository.watchPendingStarted().listen(
    (_) => unawaited(look()),
  );
  downloadWait.addListener(look);
  final timer = Timer(budget, () {
    if (!over.isCompleted) over.complete();
  });
  unawaited(look());
  await Future.any([over.future, stop]);
  timer.cancel();
  downloadWait.removeListener(look);
  await changes.cancel();
}
