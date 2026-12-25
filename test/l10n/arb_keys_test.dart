import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The keys of [json]'s outer object in order, repeats included.
List<String> _topLevelKeys(String json) {
  final keys = <String>[];
  var depth = 0;
  for (var i = 0; i < json.length; i++) {
    switch (json[i]) {
      case '{' || '[':
        depth++;
      case '}' || ']':
        depth--;
      case '"':
        final start = ++i;
        for (; json[i] != '"'; i++) {
          if (json[i] == r'\') i++;
        }
        var next = i + 1;
        while (' \t\r\n'.contains(json[next])) {
          next++;
        }
        if (depth == 1 && json[next] == ':') keys.add(json.substring(start, i));
    }
  }
  return keys;
}

void main() {
  // jsonDecode keeps the last of two equal keys without a word, so a stale
  // copy of a message silently replaces the one meant.
  test('no arb file names a message twice', () {
    for (final file in Directory('lib/l10n').listSync().whereType<File>()) {
      if (!file.path.endsWith('.arb')) continue;
      final seen = <String>{};
      final twice = [
        for (final key in _topLevelKeys(file.readAsStringSync()))
          if (!seen.add(key)) key,
      ];
      expect(twice, isEmpty, reason: file.path);
    }
  });

  // A doubled backslash in the file reaches the screen as a visible \n.
  test('no message holds a literal backslash-n', () {
    for (final file in Directory('lib/l10n').listSync().whereType<File>()) {
      if (!file.path.endsWith('.arb')) continue;
      final messages = jsonDecode(file.readAsStringSync()) as Map;
      final bad = [
        for (final e in messages.entries)
          if (e.value is String && (e.value as String).contains(r'\n')) e.key,
      ];
      expect(bad, isEmpty, reason: file.path);
    }
  });

  // What Info.plist alone says, iOS shows in English to everyone.
  test('iOS asks for each permission in every language', () {
    final info = File('ios/Runner/Info.plist').readAsStringSync();
    final languages = RegExp('<string>([^<]+)</string>')
        .allMatches(
          info
              .split('<key>CFBundleLocalizations</key>')[1]
              .split('</array>')
              .first,
        )
        .map((m) => m[1])
        .toList();
    final catalog = jsonDecode(
      File('ios/Runner/InfoPlist.xcstrings').readAsStringSync(),
    );
    final asked = RegExp(r'<key>(NS\w+UsageDescription)</key>')
        .allMatches(info)
        .map((m) => m[1]);
    expect(asked, isNotEmpty);
    for (final question in asked) {
      final texts = catalog['strings'][question]?['localizations'] as Map?;
      expect(texts?.keys, unorderedEquals(languages), reason: question);
    }
  });

  test('every message in app_en.arb is used', () {
    final used = <String>{};
    final word = RegExp(r'[A-Za-z_]\w*');
    for (final dir in ['lib', 'packages']) {
      for (final file in Directory(dir).listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        if (file.path.replaceAll(r'\', '/').contains('l10n/generated')) {
          continue;
        }
        for (final m in word.allMatches(file.readAsStringSync())) {
          used.add(m[0]!);
        }
      }
    }
    final messages =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map;
    final unused = [
      for (final key in messages.keys)
        if (!(key as String).startsWith('@') && !used.contains(key)) key,
    ];
    expect(unused, isEmpty);
  });
}
