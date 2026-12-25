import 'dart:convert';

/// A subtitle file's text: UTF-8, or UTF-16 where it says so.
String decodeSubtitle(List<int> bytes) {
  if (bytes.length >= 2) {
    final little = bytes[0] == 0xFF && bytes[1] == 0xFE;
    if (little || bytes[0] == 0xFE && bytes[1] == 0xFF) {
      return String.fromCharCodes([
        for (var i = 2; i + 1 < bytes.length; i += 2)
          little ? bytes[i] | bytes[i + 1] << 8 : bytes[i] << 8 | bytes[i + 1],
      ]);
    }
  }
  return utf8.decode(bytes, allowMalformed: true);
}

/// [text], an SRT, ASS or WebVTT subtitle, as WebVTT, which TVs read.
String toWebVtt(String text) {
  var plain = text.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  if (plain.startsWith('\uFEFF')) plain = plain.substring(1);
  if (plain.startsWith('WEBVTT')) return plain;
  if (plain.contains('[Events]')) return _fromAss(plain);
  final body = plain
      .replaceAllMapped(
        RegExp(r'(\d\d:\d\d:\d\d),(\d{3})'),
        (m) => '${m[1]}.${m[2]}',
      )
      .replaceAll(RegExp(r'\{\\[^}]*\}'), '');
  return 'WEBVTT\n\n$body';
}

/// The dialogue of an ASS or SSA script, without its placing and styles.
String _fromAss(String script) {
  var fields = const ['layer', 'start', 'end', 'style', 'name'];
  var count = 10;
  var events = false;
  final cues = <(int, int, String)>[];
  for (final line in const LineSplitter().convert(script)) {
    if (line.startsWith('[')) {
      events = line.trim() == '[Events]';
    } else if (events && line.startsWith('Format:')) {
      fields = [
        for (final f in line.substring(7).split(',')) f.trim().toLowerCase(),
      ];
      count = fields.length;
    } else if (events && line.startsWith('Dialogue:')) {
      final parts = line.substring(9).split(',');
      if (parts.length < count) continue;
      final start = _assTime(parts[fields.indexOf('start')]);
      final end = _assTime(parts[fields.indexOf('end')]);
      final raw = parts.sublist(count - 1).join(',');
      // A drawing, not words.
      if (start == null || end == null || RegExp(r'\\p[1-9]').hasMatch(raw)) {
        continue;
      }
      final words = raw
          .replaceAll(RegExp(r'\{[^}]*\}'), '')
          .replaceAll(RegExp(r'\\[Nn]'), '\n')
          .replaceAll(r'\h', ' ')
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          // An empty line would end the cue.
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .join('\n');
      if (words.isNotEmpty) cues.add((start, end, words));
    }
  }
  cues.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
  return [
    'WEBVTT',
    '',
    for (final (start, end, words) in cues) ...[
      '${_vttTime(start)} --> ${_vttTime(end)}',
      words,
      '',
    ],
  ].join('\n');
}

/// `0:01:02.50` in milliseconds.
int? _assTime(String text) {
  final m = RegExp(r'^\s*(\d+):(\d\d):(\d\d)\.(\d\d)').firstMatch(text);
  if (m == null) return null;
  return int.parse(m[1]!) * 3600000 +
      int.parse(m[2]!) * 60000 +
      int.parse(m[3]!) * 1000 +
      int.parse(m[4]!) * 10;
}

String _vttTime(int ms) {
  String pad(int value, [int width = 2]) =>
      value.toString().padLeft(width, '0');
  return '${pad(ms ~/ 3600000)}:${pad(ms ~/ 60000 % 60)}:'
      '${pad(ms ~/ 1000 % 60)}.${pad(ms % 1000, 3)}';
}
