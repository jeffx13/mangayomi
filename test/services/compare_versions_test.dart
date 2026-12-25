import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/extension_update.dart';

void main() {
  test('versions compare by number, each older than the next', () {
    const ascending = [
      '0.2',
      '0.9.1',
      '0.9.1.1',
      '0.9.9',
      '0.9.95',
      '0.10.0',
      '0.11',
      '0.99.9',
      '0.100.0',
      '1.0.0-1',
      '1.0.0-alpha.2',
      '1.0.0-beta',
      '1.0.0-beta.1',
      '1.0.0-beta.2',
      '1.0.0-beta.10',
      '1.0.0-rc.1',
      '1.0.0',
    ];
    for (var i = 0; i < ascending.length; i++) {
      for (var j = 0; j < ascending.length; j++) {
        final (a, b) = (ascending[i], ascending[j]);
        expect(compareVersions(a, b), i.compareTo(j), reason: '$a and $b');
        expect(compareVersions('v$a+119', ' $b '), i.compareTo(j));
      }
    }
  });

  test('one version, however it is written', () {
    for (final (a, b) in [
      ('0.9', '0.9.0'),
      ('1', '1.0.0.0'),
      ('V0.9.1', 'v0.9.1'),
      (' 0.9.1 ', '0.9.1'),
      ('0.9.1-beta.1+119', '0.9.1-beta.1+120'),
      ('1.0.0-BETA.1', '1.0.0-beta.1'),
    ]) {
      expect(compareVersions(a, b), 0, reason: '$a and $b');
    }
  });
}
