import 'dart:convert';
import 'dart:typed_data';

import 'package:mangayomi/modules/cast/casting.dart';

const castService = '_googlecast._tcp.local';

const _typeA = 1, _typePtr = 12, _typeTxt = 16, _typeSrv = 33;

/// Sent from a port other than 5353, the answer comes to that port alone
/// (RFC 6762, 6.7), so nothing has to listen to the multicast group.
Uint8List mdnsQuery([String service = castService]) {
  final name = BytesBuilder();
  for (final label in service.split('.')) {
    name
      ..addByte(label.length)
      ..add(ascii.encode(label));
  }
  return Uint8List.fromList([
    0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, // one question
    ...name.takeBytes(), 0,
    0, _typePtr,
    0x80, 0x01, // IN, answered by unicast
  ]);
}

/// The TVs a DNS answer names, empty for any other packet. [from] stands in
/// for a device whose answer carries no address.
List<CastDevice> parseMdns(Uint8List packet, String from) {
  try {
    return _parse(packet, from);
  } on RangeError {
    return const [];
  } on FormatException {
    return const [];
  }
}

List<CastDevice> _parse(Uint8List packet, String from) {
  final data = ByteData.sublistView(packet);
  // Only answers: this device's own queries come back on some networks.
  if (data.getUint16(2) & 0x8000 == 0) return const [];
  final questions = data.getUint16(4);
  final records = data.getUint16(6) + data.getUint16(8) + data.getUint16(10);
  var at = 12;
  for (var i = 0; i < questions; i++) {
    at = _name(packet, at).$2 + 4;
  }

  final instances = <String>{};
  final services = <String, (String, int)>{};
  final texts = <String, Map<String, String>>{};
  final addresses = <String, String>{};
  for (var i = 0; i < records; i++) {
    final (name, after) = _name(packet, at);
    final type = data.getUint16(after);
    final length = data.getUint16(after + 8);
    final start = after + 10;
    at = start + length;
    RangeError.checkValidRange(start, at, packet.length);
    switch (type) {
      case _typePtr when name == castService:
        instances.add(_name(packet, start).$1);
      case _typeSrv:
        services[name] = (
          _name(packet, start + 6).$1,
          data.getUint16(start + 4),
        );
      case _typeTxt:
        final values = <String, String>{};
        for (var p = start; p < at;) {
          final size = packet[p++];
          final entry = utf8.decode(
            packet.sublist(p, p + size),
            allowMalformed: true,
          );
          p += size;
          final equals = entry.indexOf('=');
          if (equals > 0) {
            values[entry.substring(0, equals)] = entry.substring(equals + 1);
          }
        }
        texts[name] = values;
      case _typeA when length == 4:
        addresses[name] = packet.sublist(start, at).join('.');
    }
  }

  return [
    for (final instance in {
      ...instances,
      ...services.keys.where((n) => n.endsWith('.$castService')),
    })
      CastDevice(
        id: texts[instance]?['id'] ?? instance,
        name: texts[instance]?['fn'] ?? instance.split('.').first,
        host: addresses[services[instance]?.$1] ?? from,
        port: services[instance]?.$2 ?? 8009,
        model: texts[instance]?['md'],
      ),
  ];
}

/// The name at [at] and where what follows it begins.
(String, int) _name(Uint8List packet, int at) {
  final labels = <String>[];
  int? end;
  var jumps = 0;
  while (packet[at] != 0) {
    final length = packet[at];
    if (length & 0xC0 == 0xC0) {
      if (++jumps > 16) throw const FormatException('name loops');
      end ??= at + 2;
      at = (length & 0x3F) << 8 | packet[at + 1];
      continue;
    }
    labels.add(
      utf8.decode(
        packet.sublist(at + 1, at + 1 + length),
        allowMalformed: true,
      ),
    );
    at += length + 1;
  }
  return (labels.join('.'), end ?? at + 1);
}
