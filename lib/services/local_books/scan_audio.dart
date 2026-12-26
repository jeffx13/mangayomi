import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/services/local_books/audio_tags.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/scan_run.dart';
import 'package:mangayomi/services/local_books/scan_titles.dart';
import 'package:mangayomi/utils/manga_cover_actions.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

/// Numbers [chapters] in listening order and takes lengths and the title's
/// details from the files, read again only when some changed or were away.
Future<void> readAudioRows(
  ScanRun run,
  TitlePlan plan,
  Set<Chapter> chapters,
  List<Chapter> rows,
  List<LocalFolder> localFolders, {
  required bool changed,
}) async {
  final found = [
    for (final f in plan.found)
      if (isAudioFile(f.path)) f,
  ];
  if (found.isEmpty || plan.manga.itemType != ItemType.anime) return;
  final byPath = chaptersByFile(chapters, localFolders);
  final unread = found.any(
    (f) => byPath[f.virtualPath]?.any((c) => c.number == null) ?? false,
  );
  if (!changed && !unread) return;

  // A file iCloud Drive keeps off the device waits: listening brings it.
  final read = <AudioFile>[
    for (final f in found)
      if (!LocalDirectoryAccess.notDownloaded.contains(f.path))
        (
          path: f.virtualPath,
          tags: await readAudioTags(File(f.path), picture: false),
        ),
  ];
  if (read.length < found.length) return;

  final order = listeningOrder(read);
  BookVoice.instance.keepMarks({
    for (final file in order)
      if (file.tags.duration != null)
        for (final c in byPath[file.path] ?? const <Chapter>[])
          if (c.mangaId != null) c: file.tags.chapters,
  });
  var number = 0;
  for (final file in order) {
    number++;
    final length = file.tags.duration?.inMilliseconds;
    for (final c in byPath[file.path] ?? const <Chapter>[]) {
      final untimed = (c.duration ?? '').isEmpty && length != null;
      if (c.number == number && !untimed) continue;
      c.number = number.toDouble();
      if (untimed) c.duration = '$length';
      rows.add(c);
    }
  }

  final manga = plan.manga;
  final loose = found.length == 1 && found.single.virtualPath == plan.path;
  final said = describeAudio(order, loose: loose);
  final unnamed =
      manga.name ==
      (loose ? p.basenameWithoutExtension(plan.path) : p.basename(plan.path));
  if (said.name case final name? when unnamed && name != manga.name) {
    manga.name = name;
    plan.changed = true;
  }
  if (said.author case final author? when (manga.author ?? '').isEmpty) {
    manga.author = author;
    plan.changed = true;
  }
  if (said.description case final about?
      when (manga.description ?? '').isEmpty) {
    manga.description = about;
    plan.changed = true;
  }

  // The first file with a picture gives the cover.
  final files = {for (final f in found) f.virtualPath: f};
  for (final AudioFile(:path) in order) {
    if (!takeBookCover(
      hasCover: manga.customCoverImage != null,
      coverStamp: manga.coverStamp,
      file: path,
    )) {
      break;
    }
    final file = files[path]!;
    final picture = (await readAudioTags(File(file.path))).picture;
    final cover = await picture?.fitCover();
    if (cover == null) continue;
    if (!listEquals(manga.customCoverImage, cover)) {
      manga
        ..customCoverImage = cover
        ..coverStamp = epubCoverTag(path, file.stamp);
      plan.changed = true;
    }
    break;
  }
}
