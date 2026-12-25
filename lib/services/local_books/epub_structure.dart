/// Reads what the library needs from an EPUB, without unpacking it.
library;

import 'dart:convert';
import 'dart:io' show FileSystemException;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:mangayomi/utils/localized_message.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

/// A spine item: [id] is its manifest id (the idref, which a section's
/// Chapter.url holds), [path] its file inside the archive.
class EpubSpineItem {
  const EpubSpineItem(this.id, this.path, {this.linear = true});
  final String id;
  final String path;

  /// False for `linear="no"` items, like footnotes, outside the reading flow.
  final bool linear;
}

/// An entry of the book's contents, flattened in order; [path] is empty for
/// an entry without a link.
class EpubTocEntry {
  const EpubTocEntry(this.label, this.path, this.depth);
  final String label;
  final String path;
  final int depth;
}

/// A section that is a chapter of the book, as its Chapter row stores it.
class EpubChapterRow {
  const EpubChapterRow(this.id, this.name, this.depth);
  final String id;
  final String name;
  final int depth;
}

class EpubStructure {
  EpubStructure({
    required this.title,
    required this.authors,
    required this.language,
    required this.description,
    required this.spine,
    required this.toc,
    this.cover,
    this.textStart,
    this.headings = const {},
  });

  final String title;
  final List<String> authors;
  final String language;

  /// Plain text, with paragraphs separated by blank lines.
  final String description;
  final List<EpubSpineItem> spine;
  final List<EpubTocEntry> toc;
  final Uint8List? cover;

  /// The id of the section where the main text starts (bodymatter), if the
  /// book declares it.
  final String? textStart;

  /// Section names from their own headings, by id: only read when the
  /// contents name fewer than two sections.
  final Map<String, String> headings;

  /// The linear sections the contents name, each under its first entry; all
  /// linear ones when fewer than two are named.
  late final List<EpubChapterRow> chapterRows = _chapterRows();

  List<EpubChapterRow> _chapterRows() {
    final linear = {
      for (final s in spine)
        if (s.linear) s.path: s,
    };
    final named = <String, (String, int)>{};
    for (final e in toc) {
      if (e.path.isEmpty || !linear.containsKey(e.path)) continue;
      named.putIfAbsent(e.path, () => (e.label, e.depth));
    }
    if (named.length >= 2) {
      final top = named.values.map((e) => e.$2).reduce((a, b) => a < b ? a : b);
      final rows = <EpubChapterRow>[];
      for (final s in spine) {
        if (named[s.path] case (final label, final depth)) {
          final name = label.isEmpty ? 'Section ${rows.length + 1}' : label;
          rows.add(EpubChapterRow(s.id, name, depth - top));
        }
      }
      return rows;
    }
    final rows = <EpubChapterRow>[];
    String? last;
    var part = 1;
    for (final s in spine.where((s) => s.linear)) {
      final own = named[s.path]?.$1 ?? headings[s.id];
      final String name;
      if (own != null && own.isNotEmpty) {
        name = last = own;
        part = 1;
      } else if (last != null) {
        name = '$last · ${++part}';
      } else {
        name = 'Section ${rows.length + 1}';
      }
      rows.add(EpubChapterRow(s.id, name, 0));
    }
    return rows;
  }
}

enum EpubFault { notABook, noPackage, unreadablePart }

/// What keeps a file from being read as an EPUB, worded where it is shown: it is
/// thrown in an isolate, which has no language.
class EpubError extends FormatException {
  const EpubError(this.fault, [this.part = '']) : super('not an EPUB');

  final EpubFault fault;
  final String part;

  @override
  String toString() => localizedMessage(
    (l10n) => switch (fault) {
      EpubFault.notABook => l10n.book_not_a_book,
      EpubFault.noPackage => l10n.book_no_package,
      EpubFault.unreadablePart => l10n.book_part_unreadable(part),
    },
  );
}

/// Reads the EPUB at [path]; throws [FormatException] if it isn't one.
/// Synchronous: run it in an isolate for many books.
EpubStructure readEpubStructure(String path) {
  final input = InputFileStream(path);
  try {
    return _read(ZipDecoder().decodeStream(input));
  } finally {
    input.closeSync();
  }
}

/// Top-level, so the closure sent holds only [path]: one written inline carries
/// what its neighbors capture, and the send throws.
Future<EpubStructure> readEpubStructureInIsolate(String path) =>
    Isolate.run(() => readEpubStructure(path));

/// [readEpubEntryText] on another isolate, for the same reason.
Future<String?> readEpubEntryTextInIsolate(String path, String entryPath) =>
    Isolate.run(() => readEpubEntryText(path, entryPath));

EpubStructure readEpubStructureFromBytes(List<int> bytes) =>
    _read(ZipDecoder().decodeBytes(bytes));

/// Null when the entry is missing or damaged; throws when the file can't be
/// read at all: gone, or not all there.
String? readEpubEntryText(String path, String entryPath) {
  final input = InputFileStream(path);
  try {
    final zip = _Zip(ZipDecoder().decodeStream(input));
    if (zip.archive.isEmpty) throw const EpubError(EpubFault.notABook);
    try {
      final bytes = zip.bytes(entryPath);
      return bytes == null ? null : utf8.decode(bytes, allowMalformed: true);
    } on FileSystemException {
      rethrow;
    } catch (_) {
      return null;
    }
  } finally {
    input.closeSync();
  }
}

const _opsNs = 'http://www.idpf.org/2007/ops';

class _Zip {
  _Zip(this.archive);
  final Archive archive;
  late final _byLower = {
    for (final f in archive.files)
      if (f.isFile) f.name.toLowerCase(): f,
  };

  Uint8List? bytes(String name) {
    final file = archive.findFile(name) ?? _byLower[name.toLowerCase()];
    return file?.readBytes();
  }

  XmlDocument? xml(String name) {
    final b = bytes(name);
    if (b == null) return null;
    try {
      return XmlDocument.parse(utf8.decode(b, allowMalformed: true));
    } on XmlException {
      return null;
    }
  }
}

EpubStructure _read(Archive archive) {
  final zip = _Zip(archive);
  final container = zip.xml('META-INF/container.xml');
  final opfPath = container
      ?.findAllElements('rootfile', namespaceUri: '*')
      .map((e) => e.getAttribute('full-path'))
      .firstWhere((e) => e != null && e.isNotEmpty, orElse: () => null);
  if (opfPath == null) throw const EpubError(EpubFault.noPackage);
  final opf = zip.xml(opfPath);
  if (opf == null) throw EpubError(EpubFault.unreadablePart, opfPath);
  final opfDir = p.posix.dirname(opfPath);

  String meta(String name, {bool keepLines = false}) => opf
      .findAllElements(name, namespaceUri: '*')
      .map((e) => keepLines ? e.innerText.trim() : _clean(e.innerText))
      .firstWhere((e) => e.isNotEmpty, orElse: () => '');

  final items = <String, ({String path, String type, String props})>{};
  for (final item in opf.findAllElements('item', namespaceUri: '*')) {
    final id = item.getAttribute('id');
    final href = item.getAttribute('href');
    if (id == null || href == null) continue;
    items[id] = (
      path: _resolve(opfDir, href),
      type: item.getAttribute('media-type') ?? '',
      props: item.getAttribute('properties') ?? '',
    );
  }

  final spineElement = opf
      .findAllElements('spine', namespaceUri: '*')
      .firstOrNull;
  final spine = <EpubSpineItem>[
    for (final ref
        in spineElement?.findElements('itemref', namespaceUri: '*') ??
            const <XmlElement>[])
      if (items[ref.getAttribute('idref')] case final item?)
        EpubSpineItem(
          ref.getAttribute('idref')!,
          item.path,
          linear: ref.getAttribute('linear') != 'no',
        ),
  ];
  final idByPath = {for (final s in spine) s.path: s.id};

  // Contents: the EPUB 3 nav first, else the NCX.
  var toc = <EpubTocEntry>[];
  String? bodyMatter;
  final navPath = items.values
      .where((i) => i.props.split(' ').contains('nav'))
      .firstOrNull
      ?.path;
  if (navPath != null) {
    final nav = zip.xml(navPath);
    if (nav != null) {
      final navs = nav.findAllElements('nav', namespaceUri: '*').toList();
      final tocNav =
          navs.where((n) => _navType(n).contains('toc')).firstOrNull ??
          navs.firstOrNull;
      final list = tocNav?.findElements('ol', namespaceUri: '*').firstOrNull;
      if (list != null) {
        _navList(list, p.posix.dirname(navPath), 0, toc);
      }
      final landmarks = navs.where((n) => _navType(n).contains('landmarks'));
      for (final a in landmarks.expand(
        (n) => n.findAllElements('a', namespaceUri: '*'),
      )) {
        if (!_epubType(a).contains('bodymatter')) continue;
        final href = a.getAttribute('href');
        if (href != null) bodyMatter = _resolve(p.posix.dirname(navPath), href);
        break;
      }
    }
  }
  if (toc.isEmpty) {
    final ncxId = spineElement?.getAttribute('toc');
    final ncxPath =
        items[ncxId]?.path ??
        items.values
            .where((i) => i.type == 'application/x-dtbncx+xml')
            .firstOrNull
            ?.path;
    final ncx = ncxPath == null ? null : zip.xml(ncxPath);
    final navMap = ncx
        ?.findAllElements('navMap', namespaceUri: '*')
        .firstOrNull;
    if (navMap != null) {
      toc = [];
      _ncxPoints(navMap, p.posix.dirname(ncxPath!), 0, toc);
    }
  }
  if (bodyMatter == null) {
    for (final ref in opf.findAllElements('reference', namespaceUri: '*')) {
      final type = ref.getAttribute('type')?.toLowerCase();
      final href = ref.getAttribute('href');
      if ((type == 'text' || type == 'start') && href != null) {
        bodyMatter = _resolve(opfDir, href);
        break;
      }
    }
  }

  // Headings, only for books whose contents don't name their chapters.
  final named = {
    for (final e in toc)
      if (e.path.isNotEmpty) e.path,
  };
  final headings = <String, String>{};
  if (spine.where((s) => s.linear && named.contains(s.path)).length < 2) {
    final title = meta('title').toLowerCase();
    for (final s in spine.where((s) => s.linear)) {
      final name = _ownHeading(zip.bytes(s.path), title);
      if (name != null) headings[s.id] = name;
    }
  }

  return EpubStructure(
    title: meta('title'),
    authors: [
      for (final c in opf.findAllElements('creator', namespaceUri: '*'))
        if (_clean(c.innerText) case final name when name.isNotEmpty) name,
    ],
    language: meta('language'),
    description: plainDescription(meta('description', keepLines: true)),
    spine: spine,
    toc: toc,
    cover: _cover(zip, opf, opfDir, items),
    textStart: bodyMatter == null ? null : idByPath[bodyMatter],
    headings: headings,
  );
}

/// The archive path [href] points at from a file in [dir], without its
/// fragment, percent-decoded.
String _resolve(String dir, String href) {
  var path = href.split('#').first;
  try {
    path = Uri.decodeFull(path);
  } catch (_) {
    // A stray % is part of the name.
  }
  final joined = p.posix.normalize(p.posix.join(dir, path));
  return joined.startsWith('./') ? joined.substring(2) : joined;
}

String _clean(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();

String _epubType(XmlElement e) =>
    (e.getAttribute('type', namespaceUri: _opsNs) ??
            e.attributes
                .where((a) => a.name.local == 'type' && a.name.prefix != null)
                .firstOrNull
                ?.value ??
            '')
        .toLowerCase();

String _navType(XmlElement nav) =>
    '${_epubType(nav)} ${nav.getAttribute('role') ?? ''}'.replaceAll(
      'doc-toc',
      'toc',
    );

void _navList(XmlElement ol, String dir, int depth, List<EpubTocEntry> out) {
  for (final li in ol.findElements('li', namespaceUri: '*')) {
    final link =
        li.findElements('a', namespaceUri: '*').firstOrNull ??
        li.findElements('span', namespaceUri: '*').firstOrNull;
    final href = link?.getAttribute('href');
    out.add(
      EpubTocEntry(
        _clean(link?.innerText ?? ''),
        href == null || href.isEmpty ? '' : _resolve(dir, href),
        depth,
      ),
    );
    for (final sub in li.findElements('ol', namespaceUri: '*')) {
      _navList(sub, dir, depth + 1, out);
    }
  }
}

void _ncxPoints(
  XmlElement parent,
  String dir,
  int depth,
  List<EpubTocEntry> out,
) {
  for (final point in parent.findElements('navPoint', namespaceUri: '*')) {
    final label = point
        .findElements('navLabel', namespaceUri: '*')
        .firstOrNull
        ?.innerText;
    final src = point
        .findElements('content', namespaceUri: '*')
        .firstOrNull
        ?.getAttribute('src');
    out.add(
      EpubTocEntry(
        _clean(label ?? ''),
        src == null || src.isEmpty ? '' : _resolve(dir, src),
        depth,
      ),
    );
    _ncxPoints(point, dir, depth + 1, out);
  }
}

/// A section's name from its first heading (a lone number joined with the
/// next heading), or else its `<title>` unless that is the book's title.
String? _ownHeading(Uint8List? bytes, String bookTitle) {
  if (bytes == null) return null;
  final doc = html_parser.parse(utf8.decode(bytes, allowMalformed: true));
  final heads = doc
      .querySelectorAll('h1, h2, h3')
      .map((h) => _clean(h.text))
      .where((t) => t.isNotEmpty)
      .take(2)
      .toList();
  if (heads.isNotEmpty) {
    final first = heads.first;
    return RegExp(r'^\d+\.?$').hasMatch(first) && heads.length > 1
        ? '$first ${heads[1]}'
        : first;
  }
  final title = _clean(doc.querySelector('title')?.text ?? '');
  if (title.isEmpty) return null;
  if (bookTitle.isNotEmpty && title.toLowerCase().contains(bookTitle)) {
    return null;
  }
  return title;
}

Uint8List? _cover(
  _Zip zip,
  XmlDocument opf,
  String opfDir,
  Map<String, ({String path, String type, String props})> items,
) {
  bool image(({String path, String type, String props}) i) =>
      i.type.startsWith('image/');
  final byProperty = items.values
      .where((i) => i.props.split(' ').contains('cover-image'))
      .firstOrNull;
  if (byProperty != null) return zip.bytes(byProperty.path);
  final metaId = opf
      .findAllElements('meta', namespaceUri: '*')
      .where((m) => m.getAttribute('name') == 'cover')
      .map((m) => m.getAttribute('content'))
      .firstOrNull;
  final byMeta = items[metaId];
  if (byMeta != null && image(byMeta)) return zip.bytes(byMeta.path);
  // A cover page: use the image it shows.
  final page = opf
      .findAllElements('reference', namespaceUri: '*')
      .where((r) => r.getAttribute('type')?.toLowerCase() == 'cover')
      .map((r) => r.getAttribute('href'))
      .nonNulls
      .map((href) => _resolve(opfDir, href))
      .firstOrNull;
  final pageBytes = page == null ? null : zip.bytes(page);
  if (pageBytes != null) {
    final doc = html_parser.parse(utf8.decode(pageBytes, allowMalformed: true));
    final src =
        doc.querySelector('img')?.attributes['src'] ??
        doc.querySelector('image')?.attributes['xlink:href'] ??
        doc.querySelector('image')?.attributes['href'];
    if (src != null) {
      final bytes = zip.bytes(_resolve(p.posix.dirname(page!), src));
      if (bytes != null) return bytes;
    }
  }
  final named = items.entries
      .where(
        (e) =>
            image(e.value) &&
            (e.key.toLowerCase().contains('cover') ||
                p.posix.basename(e.value.path).toLowerCase().contains('cover')),
      )
      .firstOrNull;
  return named == null ? null : zip.bytes(named.value.path);
}

/// A book's description as plain text: HTML paragraphs become blank lines,
/// and line breaks new lines.
String plainDescription(String html) {
  if (html.isEmpty) return '';
  final marked = html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(
        RegExp(r'</(p|div|li|h[1-6]|blockquote)>', caseSensitive: false),
        '\n\n',
      );
  final text = html_parser.parse(marked).body?.text ?? marked;
  return text
      .split('\n')
      .map((l) => l.replaceAll(RegExp(r'[ \t\r\f\v]+'), ' ').trim())
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}
