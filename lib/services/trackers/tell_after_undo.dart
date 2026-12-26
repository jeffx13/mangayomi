import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/after_undo.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';

/// Waits for the Undo to pass: trackers only move forward.
void Function() tellTrackersAfterUndo(
  ProviderContainer container,
  List<Chapter> read,
) {
  if (read.isEmpty) return () {};
  final ids = [for (final chapter in read) chapter.id!];
  return afterUndo(() {
    for (final chapter in chapterRepository.getAllByIds(ids)) {
      // Marked unread again in the meantime, it is not told.
      if (chapter?.isRead ?? false) chapter!.updateTrackChapterRead(container);
    }
  });
}
