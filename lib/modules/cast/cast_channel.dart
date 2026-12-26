import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// The Cast protocol's namespaces.
abstract final class CastNamespace {
  static const connection = 'urn:x-cast:com.google.cast.tp.connection';
  static const heartbeat = 'urn:x-cast:com.google.cast.tp.heartbeat';
  static const receiver = 'urn:x-cast:com.google.cast.receiver';
  static const media = 'urn:x-cast:com.google.cast.media';
}

/// One message of the Cast protocol, whose payload is JSON.
class CastMessage {
  const CastMessage(
    this.source,
    this.destination,
    this.namespace,
    this.payload,
  );

  final String source;
  final String destination;
  final String namespace;
  final Map<String, dynamic> payload;

  /// As the protocol frames it: the length, then the CastMessage protobuf
  /// (cast_channel.proto), all of whose fields used here are text.
  Uint8List encode() {
    final body = BytesBuilder()..add(const [0x08, 0x00]); // CASTV2_1_0
    void text(int field, String value) {
      final bytes = utf8.encode(value);
      body.addByte(field << 3 | 2);
      var length = bytes.length;
      while (length >= 0x80) {
        body.addByte(length & 0x7F | 0x80);
        length >>= 7;
      }
      body
        ..addByte(length)
        ..add(bytes);
    }

    text(2, source);
    text(3, destination);
    text(4, namespace);
    body.add(const [0x28, 0x00]); // a text payload
    text(6, jsonEncode(payload));
    final bytes = body.takeBytes();
    final framed = Uint8List(4 + bytes.length)..setAll(4, bytes);
    ByteData.sublistView(framed).setUint32(0, bytes.length);
    return framed;
  }

  /// The message in one frame, or null for one that carries no JSON.
  static CastMessage? decode(Uint8List body) {
    final fields = <int, String>{};
    var at = 0;
    int varint() {
      var value = 0, shift = 0;
      while (true) {
        final byte = body[at++];
        value |= (byte & 0x7F) << shift;
        if (byte < 0x80) return value;
        shift += 7;
      }
    }

    try {
      while (at < body.length) {
        final key = varint();
        switch (key & 7) {
          case 0:
            varint();
          case 2:
            final length = varint();
            fields[key >> 3] = utf8.decode(
              Uint8List.sublistView(body, at, at + length),
              allowMalformed: true,
            );
            at += length;
          default:
            return null;
        }
      }
      final payload = jsonDecode(fields[6] ?? '');
      if (payload is! Map<String, dynamic>) return null;
      return CastMessage(
        fields[2] ?? '',
        fields[3] ?? '',
        fields[4] ?? '',
        payload,
      );
    } on FormatException {
      return null;
    } on RangeError {
      return null;
    }
  }
}

/// Cuts the frames out of a stream of bytes.
class CastFramer {
  static const _maxFrame = 1 << 20;
  var _buffer = Uint8List(0);

  List<Uint8List> add(List<int> bytes) {
    _buffer =
        (BytesBuilder(copy: false)
              ..add(_buffer)
              ..add(bytes))
            .takeBytes();
    final frames = <Uint8List>[];
    var at = 0;
    while (_buffer.length - at >= 4) {
      final length = ByteData.sublistView(_buffer, at).getUint32(0);
      if (length > _maxFrame) throw const FormatException('not Cast');
      if (_buffer.length - at - 4 < length) break;
      frames.add(Uint8List.sublistView(_buffer, at + 4, at + 4 + length));
      at += 4 + length;
    }
    _buffer = Uint8List.sublistView(_buffer, at);
    return frames;
  }
}

/// The TLS connection to a Cast device.
class CastChannel {
  CastChannel._(this._socket) {
    final framer = CastFramer();
    _socket.listen(
      (bytes) {
        try {
          for (final frame in framer.add(bytes)) {
            final message = CastMessage.decode(frame);
            if (message != null && !_messages.isClosed) {
              _messages.add(message);
            }
          }
        } on FormatException {
          unawaited(close());
        }
      },
      onError: (Object _) => unawaited(close()),
      onDone: () => unawaited(close()),
      cancelOnError: true,
    );
    // A write to a connection that is gone fails here.
    unawaited(_socket.done.then((_) {}, onError: (_) => close()));
  }

  /// A Cast device's certificate is its own, signed by no authority.
  static Future<CastChannel> connect(
    String host,
    int port, {
    Duration timeout = const Duration(seconds: 6),
  }) async => CastChannel._(
    await SecureSocket.connect(
      host,
      port,
      timeout: timeout,
      onBadCertificate: (_) => true,
    ),
  );

  static const sender = 'sender-0';
  static const platform = 'receiver-0';

  final SecureSocket _socket;
  final _messages = StreamController<CastMessage>();
  bool _closed = false;

  /// Ends when the connection does.
  Stream<CastMessage> get messages => _messages.stream;

  /// This device's address on the network the TV is on.
  InternetAddress get localAddress => _socket.address;

  void send(
    String namespace,
    Map<String, dynamic> payload, {
    String destination = platform,
  }) {
    if (_closed) return;
    _socket.add(CastMessage(sender, destination, namespace, payload).encode());
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    unawaited(_messages.close());
    try {
      await _socket.flush().timeout(const Duration(seconds: 1));
    } catch (_) {}
    _socket.destroy();
  }
}
