import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const int dnsTypeA = 1;
const int dnsTypeAAAA = 28;

/// A resolved address and how long (seconds) the server lets it be reused.
typedef DnsAnswer = ({String ip, int ttl});

/// RFC 1035 query for [name] (recursion desired, id 0 as RFC 8484 advises),
/// base64url without padding, ready for the `dns` parameter of a GET.
String encodeDnsQuery(String name, int type) {
  final out = BytesBuilder()..add([0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0]);
  for (final label in name.split('.')) {
    if (label.isEmpty) continue;
    final bytes = utf8.encode(label);
    if (bytes.length > 63) throw FormatException('DNS label too long', name);
    out
      ..addByte(bytes.length)
      ..add(bytes);
  }
  out
    ..addByte(0)
    ..add([type >> 8, type & 0xff, 0, 1]);
  return base64Url.encode(out.toBytes()).replaceAll('=', '');
}

/// The A and AAAA records of a wire-format response; other records (CNAME)
/// are skipped. Throws [FormatException] on a truncated or failed response.
List<DnsAnswer> decodeDnsResponse(Uint8List msg) {
  if (msg.length < 12) throw const FormatException('DNS response too short');
  final data = ByteData.sublistView(msg);
  final rcode = data.getUint16(2) & 0xf;
  // 0 is NOERROR, 3 is NXDOMAIN: an answer, just an empty one.
  if (rcode != 0 && rcode != 3) {
    throw FormatException('DNS response code $rcode');
  }
  var pos = 12;
  int skipName() {
    while (true) {
      if (pos >= msg.length) throw const FormatException('DNS name overruns');
      final len = msg[pos];
      if (len & 0xc0 == 0xc0) {
        pos += 2;
        return pos;
      }
      pos += 1 + len;
      if (len == 0) return pos;
    }
  }

  try {
    for (var i = data.getUint16(4); i > 0; i--) {
      skipName();
      pos += 4;
    }
    final answers = <DnsAnswer>[];
    for (var i = data.getUint16(6); i > 0; i--) {
      skipName();
      final type = data.getUint16(pos);
      final ttl = data.getUint32(pos + 4);
      final length = data.getUint16(pos + 8);
      pos += 10;
      final rdata = Uint8List.sublistView(msg, pos, pos + length);
      pos += length;
      if ((type == dnsTypeA && length == 4) ||
          (type == dnsTypeAAAA && length == 16)) {
        answers.add((
          ip: InternetAddress.fromRawAddress(rdata).address,
          ttl: ttl,
        ));
      }
    }
    return answers;
  } on RangeError {
    throw const FormatException('DNS response truncated');
  }
}
