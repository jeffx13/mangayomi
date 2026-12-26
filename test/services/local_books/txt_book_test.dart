import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/services/local_books/txt_book.dart';

import '../../support/test_paths.dart';

void main() {
  test('a file asked for twice at once is made once', () async {
    final dir = useTestFolders();
    final file = File('${dir.path}/Tale.txt')
      ..writeAsStringSync('Chapter 1\n\n${'A line.\n' * 200000}');
    final made = await Future.wait([
      for (var i = 0; i < 8; i++) asEpub(file.path),
    ]);
    expect(made.first, made.last);
    expect(File(made.first).existsSync(), isTrue);
  });

  test('chapters, volumes, title and author are found', () {
    final book = parseTxt(
      Uint8List.fromList(
        utf8.encode(
          '作者：某某\n\n第一卷 风起\n第一章 出门\n　　他走了。\n第一次见面，很好。\n'
          '第十二回 归来\n　　她笑了。\n番外 其一\n完。',
        ),
      ),
      '《长夜》',
    );
    expect((book.title, book.author, book.language), ('长夜', '某某', 'zh'));
    expect(
      [for (final s in book.sections) (s.title, s.depth)],
      [('长夜', 0), ('第一卷 风起', 0), ('第一章 出门', 1), ('第十二回 归来', 1), ('番外 其一', 1)],
    );
    expect(book.sections[2].paragraphs, ['他走了。', '第一次见面，很好。']);
  });

  test("a text's EPUB holds the chapters its structure names", () {
    final dir = Directory.systemTemp.createTempSync('txt');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/Tale.txt')
      ..writeAsStringSync(
        'Chapter 1\n\nA <b> & more.\n\nChapter 2\n\n'
        '${'Long line of a long chapter.\n' * 3000}',
      );
    final fromText = readEpubStructure(file.path);
    final epub = readEpubStructureFromBytes(txtToEpub(readTxt(file.path)));
    expect(
      [for (final c in epub.chapterRows) (c.id, c.name)],
      [for (final c in fromText.chapterRows) (c.id, c.name)],
    );
    expect(
      [for (final c in epub.chapterRows) c.name],
      ['Chapter 1', 'Chapter 2'],
    );
    // The long one is cut, under one chapter.
    expect(epub.spine.length, greaterThan(2));
    expect(epub.title, 'Tale');
  });
}
