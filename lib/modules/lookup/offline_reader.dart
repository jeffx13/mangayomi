// The files tool/ecdict.py and tool/cedict.py pack. Pure Dart, for VM tests.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/modules/lookup/dictionary.dart';

/// Read in place with a binary search: a lookup reads a few hundred bytes.
class OfflineDictionary {
  OfflineDictionary._(this._file, this._offsets, this._data);

  final RandomAccessFile _file;
  final Uint32List _offsets;
  final int _data;

  /// Null when it is missing or not one.
  static OfflineDictionary? open(String path) {
    RandomAccessFile? file;
    try {
      file = File(path).openSync();
      final head = file.readSync(8);
      if (head.length < 8 || ascii.decode(head.sublist(0, 4)) != 'ECD1') {
        file.closeSync();
        return null;
      }
      final count = ByteData.sublistView(head).getUint32(4, Endian.little);
      final data = 8 + (count + 1) * 4;
      final raw = file.readSync((count + 1) * 4);
      if (raw.length < data - 8) throw const FormatException('short');
      final view = ByteData.sublistView(raw);
      final offsets = Uint32List(count + 1);
      for (var i = 0; i <= count; i++) {
        offsets[i] = view.getUint32(i * 4, Endian.little);
      }
      // A download cut short is not a dictionary.
      if (file.lengthSync() != data + offsets[count]) {
        throw const FormatException('length');
      }
      return OfflineDictionary._(file, offsets, data);
    } catch (_) {
      file?.closeSync();
      return null;
    }
  }

  int get length => _offsets.length - 1;

  List<int> _read(int i, [int? limit]) {
    final start = _offsets[i];
    final end = _offsets[i + 1];
    final n = limit == null || end - start < limit ? end - start : limit;
    _file.setPositionSync(_data + start);
    return _file.readSync(n);
  }

  /// [key] is the lowercase word.
  String? _record(String key) {
    final want = utf8.encode(key);
    var lo = 0, hi = length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final head = _read(mid, want.length + 1);
      final c = _compare(head, want);
      if (c == 0) return utf8.decode(_read(mid));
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

  /// Follows a form to its base word once.
  WordEntry? lookup(String word) {
    final record = _record(word.trim().toLowerCase().replaceAll('’', "'"));
    if (record == null) return null;
    final f = record.split('\t');
    if (f.length < 7) return null;
    if (f[3].isEmpty && f[5].isNotEmpty) {
      final base = lookup(f[5]);
      if (base == null) return null;
      final of = (base: base.word, form: f[6]);
      // The base word's sounds are not this one's.
      return WordEntry(
        word: word,
        source: base.source,
        base: of.base,
        form: of.form,
        senses: [for (final s in base.senses) s.ofWord(of)],
        english: base.english,
      );
    }
    return parseOfflineRecord(word, f);
  }

  /// A word in traditional characters may only name its simplified one.
  WordEntry? lookupChinese(String word) {
    var f = _record(word.trim().toLowerCase())?.split('\t');
    if (f != null && f.length == 2) f = _record(f[1])?.split('\t');
    if (f == null || f.length < 3) return null;
    final sounds = [for (var i = 1; i < f.length; i += 2) f[i]];
    return WordEntry(
      word: word,
      source: 'cedict',
      reading: sounds.join(', '),
      senses: [
        for (final (i, sound) in sounds.indexed)
          for (final meaning in f[i * 2 + 2].split('/'))
            DictSense(sounds.length > 1 ? sound : '', '', definition: meaning),
      ],
    );
  }

  void close() => _file.closeSync();
}

/// [f] is key, word, phonetic, translation, definition, base and forms.
WordEntry parseOfflineRecord(String word, List<String> f) {
  final senses = <DictSense>[];
  for (final line in f[3].split(r'\n')) {
    final m = RegExp(r'^([a-z]+\.|\[[^\]]+\])\s*(.*)$').firstMatch(line.trim());
    final part = m?[1] ?? '';
    final rest = (m?[2] ?? line).trim();
    for (final meaning in rest.split(RegExp(r'\s*;\s*'))) {
      final text = meaning.replaceAll(RegExp(r'\s*,\s*'), '，').trim();
      if (text.isNotEmpty) senses.add(DictSense(part, text));
    }
  }
  final english = [
    for (final line in f[4].split(r'\n'))
      if (line.trim().isNotEmpty && !line.startsWith('plural of')) line.trim(),
  ];
  return WordEntry(
    word: f[1].isEmpty ? word : f[1],
    source: 'offline',
    base: f[5].isEmpty ? null : f[5],
    form: f[6],
    uk: f[2].isEmpty ? null : f[2],
    senses: senses,
    english: english,
  );
}
