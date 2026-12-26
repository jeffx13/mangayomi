// What the JS and LNReader HTTP bridges share: a Response as the JSON JS expects.
import 'dart:convert';

import 'package:http/http.dart';
import 'package:mangayomi/services/http/request_headers.dart';
import 'package:mangayomi/utils/text_decoder.dart';

/// Sends one request for a JS bridge. A JSON content type sends a String body
/// as is and encodes anything else.
Future<String> sendBridgeRequest(
  Client client,
  String method,
  String url,
  Map<String, String> headers,
  Object? body, {
  String? site,
  String? charset,
}) async {
  final uri = Uri.parse(url);
  final isJson = _contentType(headers)?.contains('application/json') ?? false;
  if (isJson) {
    final request = Request(method, uri)..headers.addAll(headers);
    if (body != null) {
      request.body = body is String ? body : json.encode(body);
    }
    final response = await Response.fromStream(await client.send(request));
    return jsonEncode(response.toJson(site: site, charset: charset));
  }
  final response = await switch (method) {
    'HEAD' => client.head(uri, headers: headers),
    'GET' => client.get(uri, headers: headers),
    'POST' => client.post(uri, headers: headers, body: body),
    'PUT' => client.put(uri, headers: headers, body: body),
    'DELETE' => client.delete(uri, headers: headers, body: body),
    _ => client.patch(uri, headers: headers, body: body),
  };
  return jsonEncode(response.toJson(site: site, charset: charset));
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
  /// The body by [named], the charset the source says it is in, else by the
  /// response's own word.
  String textAs(String? named) =>
      (named == null ? null : decodeChinese(named, bodyBytes)) ?? text;

  // package:http reads a body without a charset as Latin-1 and throws on one it
  // does not know. Binary bodies (Bilibili's protobuf danmaku) stay byte per byte.
  String get text {
    final type = headers['content-type'] ?? '';
    final charset = _charset.firstMatch(type)?[1]!.toLowerCase();
    if (charset != null) {
      if (decodeChinese(charset, bodyBytes) case final text?) return text;
    }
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

  /// As a script gets it. [site] is the source's own address: a request to
  /// another one shows without the cookies the app put on it.
  Map<String, dynamic> toJson({String? site, String? charset}) => {
    'body': textAs(charset),
    'headers': headers,
    'isRedirect': isRedirect,
    'persistentConnection': persistentConnection,
    'reasonPhrase': reasonPhrase,
    'statusCode': statusCode,
    'request': {
      'contentLength': request?.contentLength,
      'finalized': request?.finalized,
      'followRedirects': request?.followRedirects,
      'headers': request == null ? null : shownHeaders(request!, site: site),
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
