import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/audiobook/book_sentences.dart';
import 'package:path/path.dart' as p;

import '../../support/test_paths.dart';

String _page(String body) =>
    '<html xmlns="http://www.w3.org/1999/xhtml" '
    'xmlns:epub="http://www.idpf.org/2007/ops"><body>$body</body></html>';

void main() {
  test("an EPUB's sentences are its headings and text, without notes or its "
      'list of chapters', () async {
    final files = {
      'META-INF/container.xml':
          '<container xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
          '<rootfiles><rootfile full-path="book.opf"/></rootfiles></container>',
      'book.opf':
          '<package xmlns="http://www.idpf.org/2007/opf" version="3.0">'
          '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
          '<dc:language>en</dc:language></metadata><manifest>'
          '<item id="nav" href="nav.xhtml" properties="nav" '
          'media-type="application/xhtml+xml"/>'
          '<item id="one" href="one.xhtml" media-type="application/xhtml+xml"/>'
          '</manifest><spine><itemref idref="nav"/><itemref idref="one"/>'
          '</spine></package>',
      'nav.xhtml': _page(
        '<nav epub:type="toc"><ol><li><a href="one.xhtml">One</a></li></ol>'
        '</nav>',
      ),
      'one.xhtml': _page(
        '<h1>Chapter One</h1><p>It was dark. Nobody looked up.'
        '<sup><a href="#n">1</a></sup></p>'
        '<aside epub:type="footnote" id="n"><p>A note.</p></aside>',
      ),
    };
    final archive = Archive();
    for (final MapEntry(key: name, value: text) in files.entries) {
      archive.addFile(ArchiveFile.string(name, text));
    }
    final path = p.join(testFolder().path, 'book.epub');
    File(path).writeAsBytesSync(ZipEncoder().encode(archive));

    final book = (await readBookSentences(path))!;
    expect(book.language, 'en');
    expect(book.sentences, [
      (text: 'Chapter One', paragraph: 0),
      (text: 'It was dark.', paragraph: 1),
      (text: 'Nobody looked up.', paragraph: 1),
    ]);
  });
}
