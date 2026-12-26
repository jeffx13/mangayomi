import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/cast/cast_platform.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/cast/mdns.dart';

/// Stands in for the network in tests, which must not search it.
@visibleForTesting
Stream<List<CastDevice>> Function()? debugCastDevices;

/// The Cast devices on the network, as they are found, for as long as this
/// is listened to. iOS lets an app ask only through its own Bonjour.
Stream<List<CastDevice>> findCastDevices() =>
    debugCastDevices?.call() ??
    (CastPlatform.supported ? CastPlatform.browse() : _query());

Stream<List<CastDevice>> _query() {
  final found = <String, CastDevice>{};
  final sockets = <RawDatagramSocket>[];
  Timer? again;
  var cancelled = false;
  late final StreamController<List<CastDevice>> out;

  void ask() {
    final question = mdnsQuery();
    for (final socket in sockets) {
      try {
        socket.send(question, InternetAddress('224.0.0.251'), 5353);
      } on SocketException {
        // An interface that went away.
      }
    }
  }

  Future<void> open() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
    );
    for (final address in interfaces.expand((i) => i.addresses)) {
      try {
        // One socket per interface: a question goes out on one alone.
        final socket = await RawDatagramSocket.bind(address, 0);
        if (cancelled) return socket.close();
        socket.setRawOption(
          RawSocketOption(
            RawSocketOption.levelIPv4,
            RawSocketOption.IPv4MulticastInterface,
            address.rawAddress,
          ),
        );
        socket.listen((event) {
          if (event != RawSocketEvent.read) return;
          final datagram = socket.receive();
          if (datagram == null) return;
          final devices = parseMdns(datagram.data, datagram.address.address);
          if (devices.every((d) => found[d.id] == d)) return;
          for (final device in devices) {
            found[device.id] = device;
          }
          if (!out.isClosed) out.add(found.values.toList());
        });
        sockets.add(socket);
      } on SocketException {
        // Not one that carries multicast.
      }
    }
    if (cancelled) return;
    ask();
    again = Timer.periodic(const Duration(seconds: 3), (_) => ask());
  }

  out = StreamController(
    onListen: () => unawaited(open().catchError((Object _) {})),
    onCancel: () {
      cancelled = true;
      again?.cancel();
      for (final socket in sockets) {
        socket.close();
      }
      unawaited(out.close());
    },
  );
  return out.stream;
}
