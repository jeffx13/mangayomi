import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/cryptoaes/js_unpacker.dart';

String _packed(String payload, int radix, int count, String words) =>
    "eval(function(p,a,c,k,e,d){return p}('$payload',$radix,$count,"
    "'$words'.split('|'),0,{}))";

void main() {
  group('JsUnpacker', () {
    test('replaces each base-N word with its symbol', () {
      expect(
        JsUnpacker.unpackAndCombine(_packed('0 1 a', 36, 2, 'hello|world')),
        'hello world a',
      );
    });

    test('reads base 62 indexes', () {
      final words = List.generate(40, (i) => 'w$i').join('|');
      // 'a' is 10 and 'z' is 35 in base 62; '1' is 1.
      expect(
        JsUnpacker.unpackAndCombine(_packed('1 a z', 62, 40, words)),
        'w1 w10 w35',
      );
    });

    for (final (name, script) in [
      ('empty input', ''),
      ('plain script', 'var a = 1;'),
      ('a header with no payload', 'eval(function(p,a,c,k,e,d){'),
      ('a symbol table of the wrong length', _packed('0 1', 10, 5, 'a|b')),
      ('an unsupported radix', _packed('0 1', 99, 2, 'a|b')),
    ]) {
      test('yields nothing for $name', () {
        expect(JsUnpacker.unpackAndCombine(script), isNull);
      });
    }

    test('handles CRLF line endings around the call', () {
      expect(
        JsUnpacker.unpackAndCombine(
          'var x;\r\n${_packed('0', 10, 1, 'done')}\r\n',
        ),
        'done',
      );
    });

    test('keeps a word whose index is past the table', () {
      expect(JsUnpacker.unpackAndCombine(_packed('0 9', 10, 2, 'a|b')), 'a 9');
    });
  });
}
