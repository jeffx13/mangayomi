import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/audiobook/book_text_files.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';

void main() {
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('book_texts');
    BookVoice.instance.directory = dir;
  });
  tearDown(() {
    BookVoice.instance.directory = null;
    dir.deleteSync(recursive: true);
  });

  test('a picked file without lines leaves the book listened for', () async {
    final file = Chapter(id: 1, mangaId: 3, name: 'a', url: 'a.m4b');
    BookVoice.instance.keepBook(3, (
      name: 'Book',
      language: 'en-US',
      sentences: [(text: 'Hi.', paragraph: 0)],
    ));
    final empty = File('${dir.path}/a.srt')..writeAsStringSync('nothing here');
    final full = File('${dir.path}/b.lrc')..writeAsStringSync('[00:01.00]Hi.');
    Future<bool> pick(File picked) => keepBookTexts(
      [(path: picked.path, name: picked.uri.pathSegments.last)],
      files: [file],
      playing: file,
    );

    expect(await pick(empty), isFalse);
    expect(BookVoice.instance.hasBook(3), isTrue);
    expect(await pick(full), isTrue);
    expect(BookVoice.instance.hasBook(3), isFalse);
    expect(BookVoice.instance.text(file).text?.source, 'b.lrc');
  });
}
