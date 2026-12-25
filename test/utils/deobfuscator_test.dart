import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/cryptoaes/deobfuscator.dart';

void main() {
  String run(String input) => Deobfuscator.deobfuscateJsPassword(input);

  test('decodes a digit and a dot', () {
    expect(run('[!+[]+!+[]]()[!+[]]'), '2.');
  });

  test('stops at an unclosed paren instead of looping', () {
    expect(run('[!+[]]x('), '1');
  });

  test('a closing paren at the very end has nothing after it', () {
    expect(run('[!+[]+!+[]]()'), '2.');
  });

  test('an unclosed bracket ends the result', () {
    expect(run('[!+[]+!+[]'), '');
  });
}
