import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/settings.dart';

/// A new Settings field needs its place in fromJson and toJson. One missing
/// from either is not backed up or synced.
void main() {
  final source = File('lib/models/settings.dart').readAsStringSync();
  final classEnd = source.indexOf('\n}\n');
  final body = source.substring(source.indexOf('class Settings {'), classEnd);

  final constructor = body.indexOf('\n  Settings({');
  final fromJson = body.indexOf('\n  Settings.fromJson');
  final toJson = body.indexOf('Map<String, dynamic> toJson()');

  final fields = [
    for (final line in body.substring(0, constructor).split('\n'))
      ?RegExp(r'^  (?!static)[\w<>?, ]+ (\w+)( = [^;]+)?;$')
          .firstMatch(line)
          ?.group(1),
  ]..remove('id');

  test('every Settings field is in fromJson and toJson', () {
    expect(fields.length, greaterThan(200));
    final from = body.substring(fromJson, toJson);
    final to = body.substring(toJson);
    final missing = [
      for (final f in fields)
        if (!from.contains(RegExp('(json|incoming)\\[.$f.\\]')) ||
            !to.contains("'$f':"))
          f,
    ];
    expect(missing, isEmpty);
  });

  // A restore and a sync read a row back from its own toJson, not from a file.
  test('every list and object of Settings reads back from its own JSON', () {
    Map<String, Object?> sample(String? kind) => {
      for (final PropertySchema(:name, :type, :enumMap)
          in SettingsSchema.embeddedSchemas[kind]!.properties.values)
        // Isar keeps the getter too.
        if (name != 'hashCode')
          name: switch (type) {
            IsarType.bool => true,
            IsarType.string => 'x',
            IsarType.stringList => ['x'],
            IsarType.double => 1.5,
            _ => enumMap == null ? 1 : 0,
          },
    };
    final held = {
      for (final PropertySchema(:name, :type, :target)
          in SettingsSchema.properties.values)
        if (type == IsarType.objectList)
          name: [sample(target)]
        else if (type == IsarType.object)
          name: sample(target),
    };
    expect(held.length, greaterThan(20));
    final row = Settings.fromJson({...Settings().toJson(), ...held});
    final again = Settings.fromJson(row.toJson()).toJson();
    expect({
      for (final key in held.keys) key: jsonDecode(jsonEncode(again[key])),
    }, held);
  });
}
