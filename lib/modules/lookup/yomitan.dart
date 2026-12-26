// Yomitan's dictionaries, packed into one file that is read by place. Pure
// Dart, so it runs in VM tests and on a thread of its own.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';

/// Why a file can't be added.
enum YomitanFault { notZip, noIndex, format, empty, broken }

class YomitanRefused implements Exception {
  const YomitanRefused(this.fault);
  final YomitanFault fault;

  @override
  String toString() => 'YomitanRefused(${fault.name})';
}

/// [group] is the language told by the file or its words, null where neither
/// says.
typedef PackedDictionary = ({
  String title,
  String? group,
  bool terms,
  bool ranks,
});

typedef YomitanSense = ({String text, String example, String exampleMeaning});

/// [rules] are Yomitan's word classes; [of] is the word this one is a form of.
typedef YomitanEntry = ({
  String term,
  String reading,
  String rules,
  String tags,
  int score,
  List<YomitanSense> senses,
  String of,
});

/// The key words are found by: in any case, and katakana as hiragana.
String yomitanKey(String word) => String.fromCharCodes(
  word
      .trim()
      .toLowerCase()
      .replaceAll('’', "'")
      .runes
      .map((r) => r >= 0x30a1 && r <= 0x30f6 ? r - 0x60 : r),
);

const _magic = 'TYD1';

final _kana = RegExp(
  r'[\p{Script=Hiragana}\p{Script=Katakana}]',
  unicode: true,
);
final _han = RegExp(r'\p{Script=Han}', unicode: true);

/// Thrown once [stopped] says so.
class YomitanStopped implements Exception {
  const YomitanStopped();
}

/// Packs the zip at [zip] into [out]. [onProgress] hears how far it is, from 0
/// to 1, and [stopped] is asked between its parts. Throws [YomitanRefused].
PackedDictionary packYomitan(
  String zip,
  String out, {
  void Function(double done)? onProgress,
  bool Function()? stopped,
}) {
  final input = InputFileStream(zip);
  final data = File('$out.data');
  RandomAccessFile? blobs;
  try {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeStream(input);
    } catch (_) {
      throw const YomitanRefused(YomitanFault.notZip);
    }
    final files = {
      for (final f in archive.files)
        if (f.isFile) f.name.split('/').last: f,
    };
    if (files.isEmpty) throw const YomitanRefused(YomitanFault.notZip);
    Object? read(ArchiveFile file) {
      if (stopped?.call() ?? false) throw const YomitanStopped();
      try {
        final json = jsonDecode(utf8.decode(file.readBytes()!));
        file.clear();
        return json;
      } catch (_) {
        throw const YomitanRefused(YomitanFault.broken);
      }
    }

    final indexFile = files['index.json'];
    if (indexFile == null) throw const YomitanRefused(YomitanFault.noIndex);
    final index = read(indexFile);
    if (index is! Map || '${index['title'] ?? ''}'.trim().isEmpty) {
      throw const YomitanRefused(YomitanFault.noIndex);
    }
    final format = index['format'] ?? index['version'];
    if (format is! int || format < 1 || format > 3) {
      throw const YomitanRefused(YomitanFault.format);
    }

    List<ArchiveFile> banks(String prefix) {
      final named = RegExp('^${prefix}_(\\d+)\\.json\$');
      final found = [
        for (final name in files.keys)
          if (named.firstMatch(name) case final m?)
            (int.parse(m[1]!), files[name]!),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
      return [for (final (_, file) in found) file];
    }

    final terms = banks('term_bank');
    // A count of how often a word comes is not its place among words.
    final metas = index['frequencyMode'] == 'occurrence-based'
        ? const <ArchiveFile>[]
        : banks('term_meta_bank');

    final tags = <String, String>{};
    for (final bank in banks('tag_bank')) {
      for (final row in _rows(read(bank))) {
        if (row.length > 3) {
          final note = '${row[3]}';
          tags['${row[0]}'] = note.isEmpty || note.length > 40
              ? '${row[0]}'
              : note;
        }
      }
    }

    final words = <String, _Word>{};
    final total = terms.length + metas.length;
    var done = 0;
    var written = 0;
    var kana = false, han = false, entries = 0, ranks = 0;
    void look(String text) {
      kana = kana || _kana.hasMatch(text);
      han = han || _han.hasMatch(text);
    }

    blobs = data.openSync(mode: FileMode.write);
    for (final bank in terms) {
      for (final row in _rows(read(bank))) {
        final entry = _entry(row, format, tags);
        if (entry == null) continue;
        if (entries < 500) {
          look(entry.term);
          look(entry.reading);
        }
        final bytes = utf8.encode(
          jsonEncode([
            entry.term,
            entry.reading,
            entry.rules,
            entry.tags,
            entry.score,
            [
              for (final s in entry.senses)
                [s.text, s.example, s.exampleMeaning],
            ],
            entry.of,
          ]),
        );
        blobs.writeFromSync(bytes);
        final ref = '${written.toRadixString(36)}:${bytes.length}';
        written += bytes.length;
        entries++;
        for (final key in {
          yomitanKey(entry.term),
          if (entry.reading.isNotEmpty) yomitanKey(entry.reading),
        }) {
          (words[key] ??= _Word()).refs.add(ref);
        }
      }
      onProgress?.call(++done / (total + 1));
    }
    for (final bank in metas) {
      for (final row in _rows(read(bank))) {
        if (row.length < 3 || row[1] != 'freq') continue;
        final rank = _rank(row[2]);
        if (rank == null) continue;
        final key = yomitanKey('${row[0]}');
        if (ranks < 500) look(key);
        final word = words[key] ??= _Word();
        if (word.rank == null || rank < word.rank!) word.rank = rank;
        ranks++;
      }
      onProgress?.call(++done / (total + 1));
    }
    blobs.closeSync();
    blobs = null;
    if (words.isEmpty) throw const YomitanRefused(YomitanFault.empty);
    _write(out, words, data);
    onProgress?.call(1);

    final told = '${index['sourceLanguage'] ?? ''}'.split('-').first;
    return (
      title: '${index['title']}'.trim(),
      group: switch (told) {
        'en' || 'zh' || 'ja' => told,
        '' => kana ? 'ja' : (han ? 'zh' : null),
        _ => 'other',
      },
      terms: entries > 0,
      ranks: ranks > 0,
    );
  } finally {
    blobs?.closeSync();
    if (data.existsSync()) data.deleteSync();
    input.closeSync();
  }
}

class _Word {
  int? rank;
  final refs = <String>[];
}

Iterable<List> _rows(Object? bank) {
  if (bank is! List) throw const YomitanRefused(YomitanFault.broken);
  return bank.whereType<List>();
}

/// Header, the records' places, the records sorted by the bytes of their keys,
/// then the entries.
void _write(String out, Map<String, _Word> words, File data) {
  final sorted = [
    for (final MapEntry(:key, :value) in words.entries)
      (utf8.encode(key), value),
  ]..sort((a, b) => _order(a.$1, b.$1));
  words.clear();
  final offsets = Uint32List(sorted.length + 1);
  final records = BytesBuilder(copy: false);
  for (final (i, (key, word)) in sorted.indexed) {
    records
      ..add(key)
      ..add(utf8.encode('\t${word.rank ?? ''}\t${word.refs.join(',')}'));
    offsets[i + 1] = records.length;
  }
  final head = ByteData(8 + offsets.length * 4);
  for (final (i, c) in _magic.codeUnits.indexed) {
    head.setUint8(i, c);
  }
  head.setUint32(4, sorted.length, Endian.little);
  for (final (i, offset) in offsets.indexed) {
    head.setUint32(8 + i * 4, offset, Endian.little);
  }
  final file = File(out).openSync(mode: FileMode.write);
  final entries = data.openSync();
  try {
    file.writeFromSync(head.buffer.asUint8List());
    file.writeFromSync(records.takeBytes());
    final buffer = Uint8List(1 << 16);
    for (var n = entries.readIntoSync(buffer); n > 0;) {
      file.writeFromSync(buffer, 0, n);
      n = entries.readIntoSync(buffer);
    }
  } finally {
    file.closeSync();
    entries.closeSync();
  }
}

int _order(List<int> a, List<int> b) {
  for (var i = 0; i < a.length && i < b.length; i++) {
    if (a[i] != b[i]) return a[i] - b[i];
  }
  return a.length - b.length;
}

/// Format 1 has its glossaries at the row's end, later ones a list of them.
YomitanEntry? _entry(List row, int format, Map<String, String> tags) {
  if (row.length < 6) return null;
  final term = '${row[0]}'.trim();
  if (term.isEmpty) return null;
  final reading = '${row[1] ?? ''}'.trim();
  final named = [
    for (final tag in [
      ...'${row[2] ?? ''}'.split(' '),
      if (format > 1 && row.length > 7) ...'${row[7] ?? ''}'.split(' '),
    ])
      if (tag.isNotEmpty) tags[tag] ?? tag,
  ];
  final glossaries = format == 1
      ? row.sublist(5)
      : row[5] is List
      ? row[5] as List
      : const [];
  final senses = <YomitanSense>[];
  final plain = <String>[];
  var of = '';
  for (final item in glossaries) {
    if (item is String) {
      if (item.trim().isNotEmpty) plain.add(item.trim());
    } else if (item is List) {
      // A form that only names its word.
      if (item.isNotEmpty) of = '${item.first}';
    } else if (item is Map) {
      senses.addAll(_structured(item));
    }
  }
  if (plain.isNotEmpty) {
    senses.insert(0, (text: plain.join('; '), example: '', exampleMeaning: ''));
  }
  if (senses.isEmpty && of.isEmpty) return null;
  return (
    term: term,
    reading: reading == term ? '' : reading,
    rules: '${row[3] ?? ''}',
    tags: named.toSet().join(' · '),
    score: (row[4] as num?)?.toInt() ?? 0,
    senses: senses,
    of: of,
  );
}

int? _rank(Object? data) {
  if (data is num) return data > 0 ? data.toInt() : null;
  if (data is String) {
    final digits = RegExp(r'\d+').firstMatch(data);
    return digits == null ? null : _rank(int.parse(digits[0]!));
  }
  if (data is Map) return _rank(data['frequency'] ?? data['value']);
  return null;
}

const _blocks = {
  'div',
  'p',
  'ul',
  'ol',
  'li',
  'table',
  'tr',
  'details',
  'summary',
};

/// The text of structured content: an ordered list's items are senses of
/// their own, an unordered list's stand on one line, and pictures are left
/// out.
List<YomitanSense> _structured(Map item) {
  if (item['type'] == 'text') {
    final text = '${item['text'] ?? ''}'.trim();
    return text.isEmpty
        ? const []
        : [(text: text, example: '', exampleMeaning: '')];
  }
  if (item['type'] != 'structured-content') return const [];
  final text = _Flat()..walk(item['content']);
  text.endSense();
  return text.senses;
}

class _Flat {
  final senses = <YomitanSense>[];
  final _lines = <String>[];
  final _line = StringBuffer();
  final _examples = <String>[];

  void endLine() {
    final line = _line.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    if (line.isNotEmpty) _lines.add(line);
    _line.clear();
  }

  void endSense() {
    endLine();
    if (_lines.isEmpty && _examples.isEmpty) return;
    senses.add((
      text: _lines.join('\n'),
      example: _examples.firstOrNull ?? '',
      exampleMeaning: _examples.length > 1 ? _examples[1] : '',
    ));
    _lines.clear();
    _examples.clear();
  }

  List<String> _inside(Object? node) {
    final other = _Flat()..walk(node);
    other.endLine();
    return [...other._lines, ...other._examples];
  }

  void walk(Object? node) {
    if (node is String) {
      final parts = node.split('\n');
      for (final (i, part) in parts.indexed) {
        if (i > 0) endLine();
        _line.write(part);
      }
    } else if (node is List) {
      node.forEach(walk);
    } else if (node is Map) {
      final tag = node['tag'];
      if (tag == 'br') return endLine();
      if (tag == 'rt' || tag == 'rp' || tag == 'img') return;
      final data = node['data'];
      final role = data is Map
          ? '${data['content'] ?? data['class'] ?? ''}'
          : '';
      if (role.startsWith('attribution')) return;
      if (role.contains('example')) {
        _examples.addAll(_inside(node['content']));
        return;
      }
      final content = node['content'];
      if (tag == 'ul') {
        endLine();
        final items = [
          for (final li in content is List ? content : [content])
            _inside(li).join(' '),
        ].where((s) => s.isNotEmpty).join('; ');
        _line.write(items);
        return endLine();
      }
      if (tag == 'ol') {
        for (final li in content is List ? content : [content]) {
          endSense();
          walk(li);
        }
        return endSense();
      }
      if (_blocks.contains(tag)) endLine();
      walk(content);
      if (_blocks.contains(tag)) endLine();
      if (tag == 'td' || tag == 'th') _line.write(' ');
    }
  }
}

/// A packed dictionary: a lookup reads a few hundred bytes, however large the
/// file.
class YomitanDictionary {
  YomitanDictionary._(this._file, this.length, this._records, this._data);

  final RandomAccessFile _file;
  final int length, _records, _data;

  /// Null when it is missing or not one.
  static YomitanDictionary? open(String path) {
    RandomAccessFile? file;
    try {
      file = File(path).openSync();
      final head = file.readSync(8);
      if (head.length < 8 ||
          String.fromCharCodes(head.sublist(0, 4)) != _magic) {
        file.closeSync();
        return null;
      }
      final count = ByteData.sublistView(head).getUint32(4, Endian.little);
      final records = 8 + (count + 1) * 4;
      file.setPositionSync(records - 4);
      final size = ByteData.sublistView(file.readSync(4))
          .getUint32(0, Endian.little);
      return YomitanDictionary._(file, count, records, records + size);
    } catch (_) {
      file?.closeSync();
      return null;
    }
  }

  Uint8List _read(int at, int length) {
    _file.setPositionSync(at);
    return _file.readSync(length);
  }

  /// The rank and the entries' places of [key].
  (String, String)? _record(String key) {
    final want = utf8.encode(key);
    var lo = 0, hi = length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final at = ByteData.sublistView(_read(8 + mid * 4, 8));
      final start = at.getUint32(0, Endian.little);
      final size = at.getUint32(4, Endian.little) - start;
      final head = _read(_records + start, size.clamp(0, want.length + 1));
      final c = _compare(head, want);
      if (c == 0) {
        final fields = utf8.decode(_read(_records + start, size)).split('\t');
        return (fields[1], fields[2]);
      }
      if (c < 0) {
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return null;
  }

  /// A record's key runs up to its tab.
  static int _compare(List<int> head, List<int> want) {
    for (var i = 0; i < want.length; i++) {
      if (i >= head.length || head[i] == 9) return -1;
      if (head[i] != want[i]) return head[i] - want[i];
    }
    return want.length < head.length && head[want.length] != 9 ? 1 : 0;
  }

  /// The word's place among words, 1 for the commonest.
  int? rankOf(String word) => int.tryParse(_record(yomitanKey(word))?.$1 ?? '');

  /// By the word as written or as it is read; the likeliest first.
  List<YomitanEntry> lookup(String word) {
    final refs = _record(yomitanKey(word))?.$2;
    if (refs == null || refs.isEmpty) return const [];
    final found = <YomitanEntry>[];
    for (final ref in refs.split(',')) {
      final [at, size] = ref.split(':');
      final row = jsonDecode(
        utf8.decode(_read(_data + int.parse(at, radix: 36), int.parse(size))),
      ) as List;
      found.add((
        term: row[0] as String,
        reading: row[1] as String,
        rules: row[2] as String,
        tags: row[3] as String,
        score: row[4] as int,
        senses: [
          for (final s in row[5] as List)
            (
              text: s[0] as String,
              example: s[1] as String,
              exampleMeaning: s[2] as String,
            ),
        ],
        of: row[6] as String,
      ));
    }
    return found..sort((a, b) => b.score.compareTo(a.score));
  }

  void close() => _file.closeSync();
}
