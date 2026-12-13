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

extension ResponseExtexsion on Response {
  // package:http decodes a charset-less body as Latin-1; pages without one are
  // almost always UTF-8.
  String get _text => (headers['content-type'] ?? '').contains('charset')
      ? body
      : utf8.decode(bodyBytes, allowMalformed: true);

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
