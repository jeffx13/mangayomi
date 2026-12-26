import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/modules/book_reader/story/story_text.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The last story so far of each title, kept with its place so that a long
/// book is not sent again.
class StorySummaries {
  static Future<File> _file(String book, String language) async {
    final support = await getApplicationSupportDirectory();
    return File(p.join(support.path, 'story', '$book-$language.json'));
  }

  static Future<StorySummary?> of(String book, String language) async {
    try {
      final file = await _file(book, language);
      if (!file.existsSync()) return null;
      final json = jsonDecode(await file.readAsString()) as Map;
      return (
        section: json['section'] as int,
        offset: json['offset'] as int,
        text: json['text'] as String,
      );
    } catch (e) {
      AppLogger.log('story so far: $e', logLevel: LogLevel.warning);
      return null;
    }
  }

  static Future<void> keep(
    String book,
    String language,
    StorySummary summary,
  ) async {
    try {
      // One from further on stays for when one is back there.
      final had = await of(book, language);
      if (had != null && isPast(had, summary.section, summary.offset)) return;
      final file = await _file(book, language);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode({
          'section': summary.section,
          'offset': summary.offset,
          'text': summary.text,
        }),
      );
    } catch (e) {
      AppLogger.log('story so far: $e', logLevel: LogLevel.warning);
    }
  }
}

/// Whether [summary] tells of more than what stands before [offset] in
/// [section].
bool isPast(StorySummary summary, int section, int offset) =>
    summary.section > section ||
    summary.section == section && summary.offset > offset;
