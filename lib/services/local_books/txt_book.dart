/// A plain text file as a book: its encoding, its chapters and its title, and
/// the EPUB the readers open in its place.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart' show Archive, ArchiveFile, ZipEncoder;
import 'package:crypto/crypto.dart' show md5;
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/utils/text_decoder.dart';
import 'package:path/path.dart' as p;

/// A part of the book with a file of its own in the EPUB. [title] is null where
/// it goes on from the one before.
class TxtSection {
  TxtSection(this.title, {this.depth = 0});
  final String? title;
  int depth;
  final paragraphs = <String>[];
}

class TxtBook {
  const TxtBook({
    required this.title,
    required this.author,
    required this.language,
    required this.sections,
    required this.chaptered,
  });

  final String title;
  final String author;
  final String language;
  final List<TxtSection> sections;

  /// Whether it says where its chapters begin.
  final bool chaptered;
}

const _numeral = r'0-9０-９零〇一二两兩三四五六七八九十百千万萬壹贰貳叁叄參肆伍陆陸柒捌玖拾';

/// 第十二回, 第 3 章, 第五卷: the unit after a number. The ones that are also
/// parts of everyday words need a space, a mark or the end after them.
final _numbered = RegExp(
  '^(?:正文[ \u3000]*)?第[ \u3000]*[$_numeral]+[ \u3000]*'
  r'(?:(?<chapter>[章回节節话話])(?![合次来來])|(?<volume>[卷部])(?=$|[\s　:：、.·\-—《【（(])'
  r'|[集篇折幕](?=$|[\s　:：、.·\-—《【（(]))',
);
final _volume = RegExp('^卷[ \u3000]*[$_numeral]+(?=\$|[\\s　:：、.·\\-—])');
final _named = RegExp(
  r'^(?:序章|序幕|序言|楔子|引子|前言|尾声|尾聲|终章|終章|后记|後記|外传|外傳|'
  r'プロローグ|エピローグ|幕間|あとがき|まえがき|프롤로그|에필로그)'
  r'(?=$|[\s　:：、.·\-—（(【《])|^番外(?:篇|編)?',
);
final _korean = RegExp(r'^제\s*[0-9]+\s*[장화회편]');
const _words =
    'one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|'
    'thirteen|fourteen|fifteen|sixteen|seventeen|eighteen|nineteen|twenty|'
    'thirty|forty|fifty|sixty|seventy|eighty|ninety|hundred';
final _english = RegExp(
  '^(?:(chapter)|(book|part|volume))\\s+'
  '(?:[0-9]+|[ivxlcdm]+|(?:$_words)(?:[ -](?:$_words))*)'
  r'(?=$|[\s.:\-—])',
  caseSensitive: false,
);
final _englishNamed = RegExp(
  r'^(?:prologue|epilogue|introduction|foreword|preface|afterword|interlude)'
  r'(?=$|\s*[.:\-—])',
  caseSensitive: false,
);

/// Above a chapter's in the contents when a book has both.
enum _Heading { volume, chapter }

/// Null for a line that is no heading.
_Heading? _headingOf(String line) {
  // A sentence that begins like one is longer, or ends as sentences do.
  if (line.length > 50 || RegExp(r'[。，,；;]$').hasMatch(line)) return null;
  if (_numbered.firstMatch(line) case final m?) {
    return m.namedGroup('volume') != null ? _Heading.volume : _Heading.chapter;
  }
  if (_volume.hasMatch(line)) return _Heading.volume;
  if (_english.firstMatch(line) case final m?) {
    return m[2] != null ? _Heading.volume : _Heading.chapter;
  }
  if (_named.hasMatch(line) ||
      _englishNamed.hasMatch(line) ||
      _korean.hasMatch(line)) {
    return _Heading.chapter;
  }
  return null;
}

/// Spaces of every width, which indent a paragraph.
String _trim(String line) => line.replaceAll(
  RegExp('^[\\s\u3000\u00a0\ufeff]+|[\\s\u3000\u00a0]+\$'),
  '',
);

/// The paragraphs, with an empty one wherever a heading could stand apart.
List<String> _lines(String text) {
  final lines = [
    for (final line in const LineSplitter().convert(text)) _trim(line),
  ];
  if (!_hardWrapped(lines)) return lines;
  final joined = <String>[];
  var open = false;
  for (final line in lines) {
    if (line.isEmpty || _headingOf(line) != null) {
      joined.add(line);
      open = false;
    } else if (open) {
      joined.last = '${joined.last} $line';
    } else {
      joined.add(line);
      open = true;
    }
  }
  return joined;
}

/// Lines broken at a fixed width, as old English texts are: blank lines end
/// the paragraphs, and most lines between them run to about one length.
bool _hardWrapped(List<String> lines) {
  var filled = 0, wide = 0, cjk = 0, blank = 0;
  for (final line in lines.take(2000)) {
    if (line.isEmpty) {
      blank++;
      continue;
    }
    filled++;
    if (line.length >= 45 && line.length <= 90) wide++;
    if (line.codeUnitAt(0) >= 0x2E80) cjk++;
  }
  return filled > 20 &&
      blank * 12 > filled &&
      cjk * 4 < filled &&
      wide * 2 > filled;
}

/// Longer than this, a section is cut: the page lays one out whole.
const _sectionLength = 40000;

List<TxtSection> _sections(List<String> lines, String bookTitle) {
  final found = <(TxtSection, _Heading?)>[(TxtSection(bookTitle), null)];
  for (final line in lines) {
    if (line.isEmpty) continue;
    if (_headingOf(line) case final heading?) {
      found.add((TxtSection(line), heading));
    } else {
      found.last.$1.paragraphs.add(line);
    }
  }
  // Three headings or more with nothing under them are a list of contents.
  for (var i = 1; i < found.length;) {
    var end = i;
    while (end < found.length &&
        found[end].$1.paragraphs.isEmpty &&
        found[end].$2 == _Heading.chapter) {
      end++;
    }
    if (end - i >= 3) {
      found[i - 1].$1.paragraphs.addAll([
        for (final (section, _) in found.getRange(i, end)) section.title!,
      ]);
      found.removeRange(i, end);
    } else {
      i = end + 1;
    }
  }
  final volumes = found.any((f) => f.$2 == _Heading.volume);
  final sections = <TxtSection>[];
  for (final (section, heading) in found) {
    if (heading == null && section.paragraphs.isEmpty && found.length > 1) {
      continue;
    }
    section.depth = volumes && heading == _Heading.chapter ? 1 : 0;
    final all = [...section.paragraphs];
    section.paragraphs.clear();
    sections.add(section);
    var part = section;
    var size = 0;
    for (final paragraph in all) {
      if (size > _sectionLength) {
        sections.add(part = TxtSection(null));
        size = 0;
      }
      part.paragraphs.add(paragraph);
      size += paragraph.length;
    }
  }
  return sections;
}

final _labelledAuthor = RegExp(r'作者\s*[：:\s]\s*(.+)$');
final _bracketed = RegExp(r'[\[(（【［]\s*([^\])）】］]+?)\s*[\])）】］]');

String? _person(String? name) {
  final clean = name?.trim().replaceAll(
    RegExp(r'^[\p{P}\p{S}\s]+|[\p{P}\p{S}\s]+$', unicode: true),
    '',
  );
  // Sites put dates and word counts where the name goes.
  if (clean == null ||
      clean.isEmpty ||
      clean.length > 30 ||
      RegExp(r'[:：]|\d{4}').hasMatch(clean)) {
    return null;
  }
  return clean;
}

/// 《书名》作者：某某, 《书名》[某某] and 书名 作者 某某, from a file's name, or
/// the lines a text begins with.
(String, String) txtDetails(String fileName, List<String> head) {
  var title = '';
  String? author;
  final named = RegExp(r'《([^》]+)》(.*)').firstMatch(fileName);
  if (named != null) {
    title = named[1]!.trim();
    final rest = named[2]!.trim();
    author = _person(
      _labelledAuthor.firstMatch(rest)?[1] ??
          _bracketed.firstMatch(rest)?[1] ??
          rest,
    );
  } else if (_labelledAuthor.firstMatch(fileName) case final m?) {
    author = _person(m[1]);
    title = fileName.substring(0, m.start).trim();
  }
  String? inText;
  for (final line in head) {
    final labelled = RegExp(
      r'^(?:作者|Author)\s*[：:]\s*(.+)$',
      caseSensitive: false,
    ).firstMatch(line);
    inText ??= _person(labelled?[1]);
    if (title.isEmpty) {
      title =
          RegExp(
            r'^(?:书名|書名|Title)\s*[：:]\s*(.+)$|^《([^》]+)》$',
            caseSensitive: false,
          ).firstMatch(line)?.groups([1, 2]).nonNulls.firstOrNull?.trim() ??
          '';
    }
  }
  return (title.isEmpty ? fileName : title, author ?? inText ?? '');
}

String _language(List<String> lines) {
  var han = 0, kana = 0, hangul = 0, all = 0;
  for (final line in lines.take(200)) {
    for (final c in line.codeUnits) {
      all++;
      if (c >= 0x4E00 && c <= 0x9FFF) han++;
      if (c >= 0x3041 && c <= 0x30FF) kana++;
      if (c >= 0xAC00 && c <= 0xD7A3) hangul++;
    }
  }
  if (kana * 20 > all) return 'ja';
  if (hangul * 5 > all) return 'ko';
  return han * 5 > all ? 'zh' : 'en';
}

/// Synchronous: run it in an isolate.
TxtBook parseTxt(Uint8List bytes, String fileName) {
  final lines = _lines(decodeText(bytes));
  final head = lines.where((l) => l.isNotEmpty).take(30).toList();
  final (title, author) = txtDetails(fileName, head);
  final sections = _sections(lines, title);
  return TxtBook(
    title: title,
    author: author,
    language: _language(lines),
    sections: sections,
    chaptered: sections.where((s) => s.title != null).length > 1,
  );
}

/// The file's text is read in an isolate, so a big one holds nothing up.
TxtBook readTxt(String path) =>
    parseTxt(File(path).readAsBytesSync(), p.basenameWithoutExtension(path));

/// The ids of [TxtBook.sections], in the EPUB and in the library's rows.
String txtSectionId(int i) => 's$i';

String txtSectionPath(int i) => 'text/s$i.xhtml';

String _escape(String s) => s
    // What XML can't hold.
    .replaceAll(RegExp('[\u0000-\u0008\u000b\u000c\u000e-\u001f]'), '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

String _xhtml(String language, String title, String body) =>
    '<?xml version="1.0" encoding="utf-8"?>\n'
    '<html xmlns="http://www.w3.org/1999/xhtml" '
    'xmlns:epub="http://www.idpf.org/2007/ops" lang="$language">'
    '<head><title>${_escape(title)}</title></head><body>$body</body></html>';

Uint8List txtToEpub(TxtBook book) {
  final archive = Archive();
  // Stored, not deflated: it is read once, from this device.
  void add(String name, String text) {
    final bytes = utf8.encode(text);
    archive.add(ArchiveFile.noCompress(name, bytes.length, bytes));
  }

  add('mimetype', 'application/epub+zip');
  add(
    'META-INF/container.xml',
    '<?xml version="1.0"?><container version="1.0" '
        'xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles>'
        '<rootfile full-path="book.opf" '
        'media-type="application/oebps-package+xml"/></rootfiles></container>',
  );
  final ids = [for (var i = 0; i < book.sections.length; i++) i];
  add(
    'book.opf',
    '<?xml version="1.0" encoding="utf-8"?><package '
        'xmlns="http://www.idpf.org/2007/opf" version="3.0" '
        'unique-identifier="id"><metadata '
        'xmlns:dc="http://purl.org/dc/elements/1.1/">'
        '<dc:identifier id="id">txt</dc:identifier>'
        '<dc:title>${_escape(book.title)}</dc:title>'
        '<dc:creator>${_escape(book.author)}</dc:creator>'
        '<dc:language>${book.language}</dc:language></metadata><manifest>'
        '<item id="nav" href="nav.xhtml" properties="nav" '
        'media-type="application/xhtml+xml"/>'
        '${[for (final i in ids) '<item id="${txtSectionId(i)}" href="${txtSectionPath(i)}" media-type="application/xhtml+xml"/>'].join()}'
        '</manifest><spine>'
        '${[for (final i in ids) '<itemref idref="${txtSectionId(i)}"/>'].join()}'
        '</spine></package>',
  );
  final toc = StringBuffer('<nav epub:type="toc"><ol>');
  var nested = false, open = false;
  for (final (i, section) in book.sections.indexed) {
    final title = section.title;
    if (title == null || !book.chaptered) continue;
    final deeper = section.depth > 0 && open;
    if (deeper && !nested) {
      toc.write('<ol>');
      nested = true;
    } else {
      if (open) toc.write('</li>');
      if (!deeper && nested) {
        toc.write('</ol></li>');
        nested = false;
      }
    }
    toc.write('<li><a href="${txtSectionPath(i)}">${_escape(title)}</a>');
    open = true;
  }
  if (open) toc.write('</li>');
  if (nested) toc.write('</ol></li>');
  toc.write('</ol></nav>');
  add('nav.xhtml', _xhtml(book.language, book.title, '$toc'));
  for (final (i, section) in book.sections.indexed) {
    final title = section.title;
    final body = StringBuffer();
    if (title != null && book.chaptered) {
      body.write('<h2>${_escape(title)}</h2>');
    }
    for (final paragraph in section.paragraphs) {
      body.write('<p>${_escape(paragraph)}</p>');
    }
    add(txtSectionPath(i), _xhtml(book.language, title ?? book.title, '$body'));
  }
  return ZipEncoder().encodeBytes(archive);
}

/// [path] itself, or for a text file the EPUB made of it, kept until the file
/// changes.
Future<String> asEpub(String path) async {
  if (!isTxtFile(path)) return path;
  final stat = await File(path).stat();
  final key = md5.convert(
    utf8.encode('$path:${stat.size}:${stat.modified.millisecondsSinceEpoch}'),
  );
  final cache = await StorageProvider().createCacheDirectory('txt_books');
  // Named as the file, which the reader shows where a book has no title.
  final made = File(
    p.join(cache.path, '$key', '${p.basenameWithoutExtension(path)}.epub'),
  );
  // The reader and the voice may ask at once: one of them writes it.
  if (!await made.exists()) {
    await (_making[made.path] ??= _make(path, made.path).whenComplete(() {
      // A block: a returned future would be waited for, and it is this one.
      _making.remove(made.path);
    }));
  }
  return made.path;
}

final _making = <String, Future<void>>{};

/// Top-level, so the closure sent holds only the paths.
Future<void> _make(String from, String to) => Isolate.run(() {
  final part = File('$to.part')..parent.createSync(recursive: true);
  part.writeAsBytesSync(txtToEpub(readTxt(from)));
  part.renameSync(to);
});
