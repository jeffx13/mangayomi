import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// What was being read when the app was left: iOS closes an app behind others,
/// and a start soon after opens that title again. It stays on this device.
abstract final class ReadingNote {
  /// A later start is for something else.
  static const lasts = Duration(hours: 4);

  static Future<File> file() async => File(
    p.join((await getApplicationSupportDirectory()).path, 'reading_note'),
  );

  /// At once: the app may be stopped right after.
  static void write(File file, Chapter chapter, {DateTime? at}) =>
      file.writeAsStringSync(
        jsonEncode({
          'manga': chapter.mangaId,
          'chapter': chapter.id,
          'at': (at ?? DateTime.now()).toIso8601String(),
        }),
      );

  static void drop(File file) {
    if (file.existsSync()) file.deleteSync();
  }

  // The note goes first: a chapter that closes the app is opened only once.
  static Future<Chapter?> take(DateTime now) async {
    final note = await file();
    if (!note.existsSync()) return null;
    final text = note.readAsStringSync();
    drop(note);
    try {
      final {'manga': int manga, 'chapter': int chapter, 'at': String at} =
          jsonDecode(text) as Map<String, dynamic>;
      if (now.difference(DateTime.parse(at)) > lasts) return null;
      final read = historyRepository.findFirstByMangaId(manga)?.chapterId;
      return chapterRepository.findByIdSync(read ?? chapter) ??
          chapterRepository.findByIdSync(chapter);
    } catch (_) {
      // Half written as the app was stopped, or a chapter gone since.
      return null;
    }
  }
}
