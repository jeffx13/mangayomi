import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// A new Settings field needs its place in fromJson and toJson. One missing
/// from either is not backed up or synced.
void main() {
  final source = File('lib/models/settings.dart').readAsStringSync();
  final classEnd = source.indexOf('\n}\n');
  final body = source.substring(source.indexOf('class Settings {'), classEnd);

  final constructor = body.indexOf('\n  Settings({');
  final fromJson = body.indexOf('\n  Settings.fromJson');
  final toJson = body.indexOf('toJson()');

  final fields = [
    for (final line in body.substring(0, constructor).split('\n'))
      ?RegExp(r'^  (?!static)[\w<>?, ]+ (\w+)( = [^;]+)?;$')
          .firstMatch(line)
          ?.group(1),
  ]..remove('id');

  // Rebuilt on each device from its own files.
  const notInJson = {'booksToRename'};

  test('every Settings field is in fromJson and toJson', () {
    expect(fields.length, greaterThan(200));
    final from = body.substring(fromJson, toJson);
    final to = body.substring(toJson);
    final missing = [
      for (final f in fields)
        if (!notInJson.contains(f) &&
            (!from.contains(RegExp('json\\[.$f.\\]')) || !to.contains("'$f':")))
          f,
    ];
    expect(missing, isEmpty);
  });
}
