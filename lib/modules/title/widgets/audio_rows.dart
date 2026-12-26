/// What an audiobook's page lists: its files, and the chapters inside them.
library;

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/utils/chapter_marks.dart';

/// A chapter inside a file, and how far it has been heard.
typedef AudioPart = ({
  int index,
  String title,
  Duration start,
  Duration end,
  bool heard,

  /// Where one is in it; null for every other chapter.
  Duration? at,
});

/// A file, or with [part] a chapter inside [file].
typedef AudioRow = ({Chapter file, AudioPart? part});

/// Heard this close to a chapter's end is heard.
const _end = Duration(seconds: 5);

Duration _milliseconds(String? text) =>
    Duration(milliseconds: int.tryParse(text ?? '') ?? 0);

/// The chapters of [file] in the order of time; none where it has no two, or
/// they are not read yet. [here] says that it is where one is in the book.
List<AudioPart> audioParts(
  Chapter file, {
  required bool here,
  required String Function(List<ChapterMark> marks, int index) name,
}) {
  final marks = BookVoice.instance.marks(file);
  if (marks == null || marks.length < 2) return const [];
  final read = file.isRead ?? false;
  final place = _milliseconds(file.lastPageRead);
  final length = _milliseconds(file.duration);
  final current = here && place > const Duration(seconds: 1)
      ? chapterAt(marks, place)
      : null;
  return [
    for (var i = 0; i < marks.length; i++)
      () {
        final (start, end) = chapterSpan(marks, i, length);
        return (
          index: i,
          title: name(marks, i),
          start: start,
          end: end > start ? end : start,
          heard: i != current && (read || end > start && place >= end - _end),
          at: i == current ? place : null,
        );
      }(),
  ];
}

/// The rows of [files], as listed. A book of one file is its chapters alone;
/// of several, a file stands above the chapters inside it.
List<AudioRow> audioRows(
  List<Chapter> files, {
  required int of,
  required int? here,
  required bool descending,
  required bool unheardOnly,
  required String Function(List<ChapterMark> marks, int index) name,
}) {
  final rows = <AudioRow>[];
  for (final file in files) {
    final parts = audioParts(file, here: file.id == here, name: name);
    if (parts.isEmpty || of > 1) rows.add((file: file, part: null));
    for (final part in descending ? parts.reversed : parts) {
      if (unheardOnly && part.heard) continue;
      rows.add((file: file, part: part));
    }
  }
  return rows;
}

/// How much of [files] is heard and how long they are together; null while a
/// length is not known.
({Duration heard, Duration whole})? audioHeard(Iterable<Chapter> files) {
  var heard = Duration.zero, whole = Duration.zero;
  for (final file in files) {
    final length = _milliseconds(file.duration);
    if (length <= Duration.zero) return null;
    whole += length;
    final place = _milliseconds(file.lastPageRead);
    heard += (file.isRead ?? false)
        ? length
        : place > length
        ? length
        : place;
  }
  return (heard: heard, whole: whole);
}
