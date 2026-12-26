import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/doh/dns_wire.dart';

Uint8List response({
  int rcode = 0,
  List<List<int>> answers = const [],
  List<int> question = const [
    ...[7, 101, 120, 97, 109, 112, 108, 101, 3, 99, 111, 109, 0], // example.com
    ...[0, 1, 0, 1],
  ],
}) => Uint8List.fromList([
  ...[0, 0, 0x81, 0x80 | rcode, 0, 1, 0, answers.length, 0, 0, 0, 0],
  ...question,
  for (final a in answers) ...a,
]);

// Name is a pointer to the question, then type, class, TTL 120, rdata.
List<int> record(int type, List<int> rdata) => [
  ...[0xc0, 12, 0, type, 0, 1, 0, 0, 0, 120, 0, rdata.length],
  ...rdata,
];

bool rejects(void Function() f) {
  try {
    f();
    return false;
  } on FormatException {
    return true;
  }
}

void main() {
  test('a query is the RFC 8484 base64url form without padding', () {
    expect(
      encodeDnsQuery('example.com', dnsTypeA),
      'AAABAAABAAAAAAAAB2V4YW1wbGUDY29tAAABAAE',
    );
  });

  test('A and AAAA answers are read and a CNAME in between is skipped', () {
    final v6 = List.generate(16, (i) => i == 15 ? 1 : 0);
    final answers = decodeDnsResponse(
      response(
        answers: [
          record(5, [3, 119, 119, 119, 0]),
          record(dnsTypeA, [93, 184, 216, 34]),
          record(dnsTypeAAAA, v6),
        ],
      ),
    );
    expect(answers.map((a) => a.ip), ['93.184.216.34', '::1']);
    expect(answers.first.ttl, 120);
  });

  test('NXDOMAIN is an empty answer, other failures and truncation throw', () {
    expect(decodeDnsResponse(response(rcode: 3)), isEmpty);
    expect(rejects(() => decodeDnsResponse(response(rcode: 2))), isTrue);
    final full = response(
      answers: [
        record(dnsTypeA, [1, 2, 3, 4]),
      ],
    );
    expect(
      rejects(
        () =>
            decodeDnsResponse(Uint8List.sublistView(full, 0, full.length - 2)),
      ),
      isTrue,
    );
    expect(rejects(() => decodeDnsResponse(Uint8List(5))), isTrue);
  });
}
