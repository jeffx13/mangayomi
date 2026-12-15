// Wire-serialization helpers shared by the eval backends' JS-bridge HTTP
// glue (eval/javascript/http.dart, eval/lnreader/http.dart): turning a
// package:http Response into the JSON shape the JS side expects, and
// normalizing whatever key/value types come back from the JS runtime's
// maps. Pure data mapping, so unlike the rest of that glue - which differs
// per backend in argument order and client-caching strategy - this part is
// safe to share.
import 'dart:convert';

import 'package:http/http.dart';

/// Sends one request for a JS bridge. A JSON content type sends a String body
/// as is and encodes anything else.
Future<String> sendBridgeRequest(
  Client client,
  String method,
  String url,
  Map<String, String> headers,
  Object? body,
) async {
  final uri = Uri.parse(url);
  final isJson = _contentType(headers)?.contains('application/json') ?? false;
  if (isJson) {
    final request = Request(method, uri)..headers.addAll(headers);
    if (body != null) {
      request.body = body is String ? body : json.encode(body);
    }
    final response = await Response.fromStream(await client.send(request));
    return jsonEncode(response.toJson());
  }
  final response = await switch (method) {
    'HEAD' => client.head(uri, headers: headers),
    'GET' => client.get(uri, headers: headers),
    'POST' => client.post(uri, headers: headers, body: body),
    'PUT' => client.put(uri, headers: headers, body: body),
    'DELETE' => client.delete(uri, headers: headers, body: body),
    _ => client.patch(uri, headers: headers, body: body),
  };
  return jsonEncode(response.toJson());
}

String? _contentType(Map<String, String> headers) {
  for (final e in headers.entries) {
    if (e.key.toLowerCase() == 'content-type') return e.value;
  }
  return null;
}

/// Content types whose body is text even when it is not quite UTF-8: text/*,
/// and JSON, XML, JavaScript, form data and HLS playlists under any type.
final _textType = RegExp(
  r'^\s*(text/|[^/;]+/([^;]*[.+-])?(json|xml|javascript|ecmascript|urlencoded|mpegurl)\s*(;|$))',
  caseSensitive: false,
);
final _charset = RegExp(
  r'(?:^|;)\s*charset\s*=\s*"?([^";,\s]+)',
  caseSensitive: false,
);

extension ResponseExtexsion on Response {
  // What the JS side reads as the body. package:http takes one without a
  // charset as Latin-1 (JSON as UTF-8), and throws on a charset or header it
  // cannot read. Here a charset Dart knows is honoured; otherwise UTF-8 is
  // read as UTF-8, and a body that is not stays one character per byte, which
  // sources parsing binary bodies rely on (Bilibili's protobuf danmaku),
  // unless it says it is UTF-8 or is text without a charset: those keep what
  // they can.
  String get _text {
    final type = headers['content-type'] ?? '';
    final charset = _charset.firstMatch(type)?[1]!.toLowerCase();
    final declared = charset == null ? null : Encoding.getByName(charset);
    if (declared != null && declared != utf8) {
      try {
        return declared.decode(bodyBytes);
      } on FormatException {
        // us-ascii with bytes above 127: the bytes decide
      }
    }
    try {
      return utf8.decode(bodyBytes);
    } on FormatException {
      final text = charset == null
          ? _textType.hasMatch(type)
          : declared == utf8 || charset == 'utf8';
      return text
          ? utf8.decode(bodyBytes, allowMalformed: true)
          : latin1.decode(bodyBytes);
    }
  }

  Map<String, dynamic> toJson() => {
    'body': _text,
    'headers': headers,
    'isRedirect': isRedirect,
    'persistentConnection': persistentConnection,
    'reasonPhrase': reasonPhrase,
    'statusCode': statusCode,
    'request': {
      'contentLength': request?.contentLength,
      'finalized': request?.finalized,
      'followRedirects': request?.followRedirects,
      'headers': request?.headers,
      'maxRedirects': request?.maxRedirects,
      'method': request?.method,
      'persistentConnection': request?.persistentConnection,
      'url': request?.url.toString(),
    },
  };
}

extension ToMapExtension on Map? {
  Map<String, dynamic>? get toMapStringDynamic {
    return this?.map((key, value) => MapEntry(key.toString(), value));
  }

  Map<String, String>? get toMapStringString {
    return this?.map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    );
  }
}
