import 'dart:typed_data';

class ImageRequestResult {
  final String url;
  final Map<String, String> headers;
  final Uint8List? body;

  const ImageRequestResult({
    required this.url,
    this.headers = const {},
    this.body,
  });
}
