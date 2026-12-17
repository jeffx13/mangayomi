import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';

/// Tells the trackers that [read] were read once the message with Undo is
/// gone, or as the app is left, unless what it returns is called first.
/// Trackers only move forward, so telling them can't be taken back.
void Function() tellTrackersAfterUndo(
  ProviderContainer container,
  List<Chapter> read,
) {
  if (read.isEmpty) return () {};
  Timer? timer;
  AppLifecycleListener? leaving;
  void stop() {
    timer?.cancel();
    leaving?.dispose();
    leaving = null;
  }

  void tell() {
    stop();
    final ids = [for (final chapter in read) chapter.id!];
    for (final chapter in chapterRepository.getAllByIds(ids)) {
      // Marked unread again in the meantime, it is not told.
      if (chapter?.isRead ?? false) chapter!.updateTrackChapterRead(container);
    }
  }

  // The message stays for ten seconds.
  timer = Timer(const Duration(seconds: 11), tell);
  leaving = AppLifecycleListener(onHide: tell);
  return stop;
}
