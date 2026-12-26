import 'dart:convert';
import 'dart:io';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/eval/http_response_extensions.dart';
import 'package:mangayomi/eval/source_deadline.dart';
import 'package:mangayomi/services/http/m_client.dart';

class JsHttpClient {
  late JavascriptRuntime runtime;

  /// The source's own address.
  final String? site;
  JsHttpClient(this.runtime, {this.site});

  void init() {
    // Building a client reads the settings, too slow to do for every request.
    final clientCache = <String, InterceptedClient>{};
    InterceptedClient client(dynamic reqcopyWith) {
      final map = (reqcopyWith as Map?)?.toMapStringDynamic;
      return clientCache.putIfAbsent(
        jsonEncode(map ?? const <String, dynamic>{}),
        // Linux source catalogue requests otherwise carry no browser identity.
        // Keep other platforms unchanged and preserve any explicit source UA.
        () => MClient.init(
          reqcopyWith: map,
          useDefaultUserAgent: Platform.isLinux,
        ),
      );
    }

    for (final method in ['head', 'get', 'post', 'put', 'delete', 'patch']) {
      runtime.onMessage(
        'http_$method',
        (dynamic args) =>
            _toHttpResponse(client(args[1]), method.toUpperCase(), args, site),
      );
    }
    runtime.evaluate('''
class Client {
    constructor(reqcopyWith) {
        this.reqcopyWith = reqcopyWith;
    }
}
for (const method of ["head", "get", "post", "put", "delete", "patch"]) {
    const takesBody = method !== "head" && method !== "get";
    Client.prototype[method] = async function (url, headers, body) {
        const result = await sendMessage(
            "http_" + method,
            JSON.stringify([null, this.reqcopyWith, url, headers, takesBody ? body : null])
        );
        return JSON.parse(result);
    };
}
''');
  }
}

Future<String> _toHttpResponse(
  Client client,
  String method,
  List args,
  String? site,
) {
  final body = switch (args[4]) {
    final Map map => map.toMapStringDynamic,
    final body => body,
  };
  return sendBridgeRequest(
    client,
    method,
    args[2] as String,
    (args[3] as Map?)?.toMapStringString ?? {},
    body,
    site: site,
  ).whenComplete(sourceAnswered);
}
