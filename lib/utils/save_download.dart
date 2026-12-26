import 'dart:io';

/// Writes [bytes] to [file] by way of a `.part` beside it, so that [file] is
/// never half a download. Throws when it is not [expected] bytes long.
Future<void> saveDownload(
  Stream<List<int>> bytes,
  File file, {
  int expected = 0,
  void Function(int received)? onReceived,
}) async {
  final part = File('${file.path}.part');
  var received = 0;
  try {
    final sink = part.openWrite();
    try {
      await sink.addStream(
        bytes.map((chunk) {
          onReceived?.call(received += chunk.length);
          return chunk;
        }),
      );
    } finally {
      // Closed even after an error, so that the part can go.
      await sink.close().then((_) {}, onError: (Object _) {});
    }
    if (expected > 0 && await part.length() != expected) {
      throw const HttpException('The download was cut off');
    }
    await part.rename(file.path);
  } finally {
    if (await part.exists()) await part.delete();
  }
}
