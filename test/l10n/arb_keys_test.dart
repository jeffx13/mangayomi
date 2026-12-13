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
}
