import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every channel a script sends to has a registered handler', () {
    final sent = RegExp(
      r'''sendMessage\(\s*["'`]([A-Za-z_0-9]+)["'`]\s*[,)]''',
    );
    final handled = RegExp(r'''onMessage\(\s*["']([A-Za-z_0-9]+)["']''');
    final sources = Directory('lib/eval')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .map((f) => f.readAsStringSync())
        .toList();
    final sends = {
      for (final s in sources)
        for (final m in sent.allMatches(s)) m[1]!,
    };
    final handlers = {
      for (final s in sources)
        for (final m in handled.allMatches(s)) m[1]!,
    };

    expect(sends, isNotEmpty);
    expect(sends.difference(handlers), isEmpty);
  });
}
