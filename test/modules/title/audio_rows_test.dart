import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/title/widgets/audio_rows.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';

Chapter _file(int id, {int? at, bool read = false, String stamp = '1:1'}) =>
    Chapter(
      id: id,
      mangaId: 7,
      name: 'Part $id',
      url: 'b/$id.m4b',
      archivePath: 'b/$id.m4b',
      duration: '${30 * 60000}',
      isRead: read,
      lastPageRead: at == null ? null : '$at',
    )..fileStamp = stamp;

void main() {
  late Directory dir;
  final voice = BookVoice.instance;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('book_voice');
    voice.directory = dir;
  });
  tearDown(() {
    voice.directory = null;
    dir.deleteSync(recursive: true);
  });

  const marks = [('A', 0), ('B', 10 * 60000), ('C', 20 * 60000)];

  List<AudioRow> rows(List<Chapter> files, {bool unheard = false}) => audioRows(
    files,
    of: files.length,
    here: files.last.id,
    descending: false,
    unheardOnly: unheard,
    name: (marks, i) => marks[i].$1,
  );

  test('a book of one file is its chapters, heard up to where one is', () {
    final file = _file(1, at: 12 * 60000);
    voice.keepMarks({file: marks});
    final parts = [
      for (final row in rows([file])) row.part!,
    ];
    expect(parts.map((p) => p.heard), [true, false, false]);
    expect(parts.map((p) => p.at?.inMinutes), [null, 12, null]);
    expect(rows([file], unheard: true).map((r) => r.part!.title), ['B', 'C']);
  });

  test('of several files each stands above its chapters, if it has two', () {
    final one = _file(1, read: true), two = _file(2);
    voice.keepMarks({one: marks, two: const []});
    expect(
      [
        for (final row in rows([one, two])) row.part?.title ?? row.file.name,
      ],
      ['Part 1', 'A', 'B', 'C', 'Part 2'],
    );
    expect(audioHeard([one, two])!.heard, const Duration(minutes: 30));
  });

  test('what was read is kept until the file changes or the title goes', () {
    final file = _file(1);
    voice.keepMarks({file: marks});
    voice.keepText(file, (
      source: 'x.srt',
      sentences: [(start: 0, end: 1, text: 'Hi.', paragraph: 0)],
    ));
    voice.directory = dir;
    expect(voice.marks(file), marks);
    expect(voice.text(file).text?.sentences.single.text, 'Hi.');
    expect(voice.marks(_file(1, stamp: '2:2')), isNull);
    expect(voice.text(_file(1, stamp: '2:2')).text, isNull);

    voice.keepText(file, null);
    expect(voice.text(file).removed, isTrue);

    voice.forget(7);
    expect(voice.marks(file), isNull);
    expect(dir.listSync(), isEmpty);
  });
}
