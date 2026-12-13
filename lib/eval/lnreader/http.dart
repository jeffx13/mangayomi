import 'package:d4rt/d4rt.dart';
import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/eval/http_response_extensions.dart';
import 'package:mangayomi/services/http/m_client.dart';

class JsHttpClient {
  late JavascriptRuntime runtime;
  JsHttpClient(this.runtime);

  void init() {
    InterceptedClient? shared;
    InterceptedClient client() => shared ??= MClient.init();

    runtime.onMessage('http_head', (dynamic args) async {
      return await _toHttpResponse(client(), "HEAD", args);
    });
    runtime.onMessage('http_get', (dynamic args) async {
      return await _toHttpResponse(client(), "GET", args);
    });
    runtime.onMessage('http_post', (dynamic args) async {
      return await _toHttpResponse(client(), "POST", args);
    });
    runtime.onMessage('http_put', (dynamic args) async {
      return await _toHttpResponse(client(), "PUT", args);
    });
    runtime.onMessage('http_delete', (dynamic args) async {
      return await _toHttpResponse(client(), "DELETE", args);
    });
    runtime.onMessage('http_patch', (dynamic args) async {
      return await _toHttpResponse(client(), "PATCH", args);
    });
    runtime.evaluate('''
class Response {
  constructor(url, result) {
    this.url = url;
    this.response = JSON.parse(result);
    const headers = this.response.headers;
    if (headers && typeof headers === "object") {
      const find = (name) => Object.keys(headers).find(
        (k) => k.toLowerCase() === String(name).toLowerCase());
      Object.defineProperty(headers, "get", {
        value: (name) => { const k = find(name); return k === undefined ? null : headers[k]; },
      });
      Object.defineProperty(headers, "has", {
        value: (name) => find(name) !== undefined,
      });
    }
  }
  get status() {
    return this.response.statusCode;
  }
  get statusText() {
    return this.response.reasonPhrase;
  }
  get ok() {
    return this.status >= 200 && this.status <= 299;
  }
  get redirected() {
    return this.response.isRedirect;
  }
  get headers() {
    return this.response.headers;
  }
  get body() {
    return this.response.body;
  }
  json() {
    const val = JSON.parse(this.body);
    return new Promise(function(resolve, reject) {
      resolve(val);
    });
  }
  text() {
    const val = this.body;
    return new Promise(function(resolve, reject) {
      resolve(val);
    });
  }
}

async function fetchApi(url, init) {
  const method = init?.method ? init.method.toLowerCase() : "get";
  const result = await sendMessage(
    "http_" + method,
    JSON.stringify([url, init?.headers, init?.body])
  );
  return new Response(url, result);
}

async function fetchText(url, init, encoding) {
  const res = await fetchApi(url, init);
  return await res.text();
}
''');
  }
}

Future<String> _toHttpResponse(Client client, String method, List args) {
  final headers = (args[1] as Map?)?.toMapStringString ?? {};
  final raw = args.length >= 3
      ? args[2] is List
            ? args[2] as List
            : args[2] is String
            ? args[2] as String
            : (args[2] as Map?)?.toMapStringDynamic
      : null;
  Object? body = raw;
  if (raw is Map && raw.containsKey("_data")) {
    body = (raw.get("_data") as List<dynamic>)
        .map(
          (e) =>
              "${Uri.encodeQueryComponent(e[0])}"
              "=${Uri.encodeQueryComponent(e[1])}",
        )
        .join("&");
    headers["content-type"] =
        "application/x-www-form-urlencoded; charset=UTF-8";
  }
  return sendBridgeRequest(client, method, args[0] as String, headers, body);
}
