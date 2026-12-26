import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:mangayomi/eval/aidoku/aidoku_ext_dart.dart' as aidoku;
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/src/rust/api/aidoku_wasm.dart' as rust;

const _maxResponseBytes = 128 * 1024 * 1024;

/// Sends what the guest of [source] asks for.
Future<rust.AidokuNetResponse> answerAidokuRequest(
  Source source,
  rust.AidokuNetRequest req,
) async {
  try {
    aidoku.AidokuLogger.log(
      'AidokuService:HTTP',
      'Request: ${req.method} ${req.url} (headers: ${req.headers.length}, body: ${req.body?.length})',
    );
    http.Client client;
    try {
      client = MClient.init(source: source.toMSource());
    } catch (_) {
      client = http.Client();
    }
    final uri = Uri.parse(req.url);
    final request = http.Request(req.method.toUpperCase(), uri);
    for (final (k, v) in req.headers) {
      request.headers[k] = v;
    }
    if (req.body != null && req.body!.isNotEmpty) {
      request.bodyBytes = req.body!;
    }
    final timeout = req.timeoutMs > BigInt.zero
        ? Duration(milliseconds: req.timeoutMs.toInt())
        : const Duration(seconds: 60);
    var abandoned = false;
    final (
      streamed,
      body,
    ) = await () async {
      final streamed = await client.send(request);
      final chunks = BytesBuilder(copy: false);
      await for (final chunk in streamed.stream) {
        if (abandoned) break;
        if (chunks.length + chunk.length > _maxResponseBytes) {
          throw StateError('response is larger than $_maxResponseBytes bytes');
        }
        chunks.add(chunk);
      }
      return (streamed, chunks.takeBytes());
    }().timeout(
      timeout,
      onTimeout: () {
        abandoned = true;
        throw TimeoutException('no complete response in $timeout', timeout);
      },
    );
    aidoku.AidokuLogger.log(
      'AidokuService:HTTP',
      'Response: ${streamed.statusCode} (${body.length} bytes) for ${req.url}',
    );
    final headers = streamed.headers.entries
        .map((e) => (e.key, e.value))
        .toList();
    return rust.AidokuNetResponse(
      statusCode: streamed.statusCode,
      headers: headers,
      body: body,
      error: null,
    );
  } catch (e, st) {
    aidoku.AidokuLogger.error(
      'AidokuService:HTTP',
      'Error fetching ${req.url}: $e',
      e,
      st,
    );
    return rust.AidokuNetResponse(
      statusCode: 0,
      headers: const [],
      body: Uint8List(0),
      error: e.toString(),
    );
  }
}
