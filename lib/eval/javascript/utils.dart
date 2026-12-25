import 'dart:convert';
import 'dart:io';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:mangayomi/eval/javascript/epub_cache.dart';
import 'package:mangayomi/eval/javascript/js_common.dart';
import 'package:flutter_qjs/quickjs/ffi.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:path/path.dart' as p;
import 'package:js_packer/js_packer.dart';
import 'package:mangayomi/eval/http_response_extensions.dart';
import 'package:mangayomi/eval/chapter_date.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/webview_server.dart';
import 'package:mangayomi/services/http/hls_proxy.dart';
import 'package:mangayomi/utils/cryptoaes/js_unpacker.dart';

class JsUtils {
  late JavascriptRuntime runtime;
  final _books = <String, Future<EpubNovel>>{};
  JsUtils(this.runtime);

  void init() {
    registerJsCommon(runtime);
    runtime.onMessage('cryptoHandler', (dynamic args) {
      return MBridge.cryptoHandler(args[0], args[1], args[2], args[3]);
    });
    runtime.onMessage('encryptAESCryptoJS', (dynamic args) {
      return MBridge.encryptAESCryptoJS(args[0], args[1]);
    });
    runtime.onMessage('decryptAESCryptoJS', (dynamic args) {
      return MBridge.decryptAESCryptoJS(args[0], args[1]);
    });
    runtime.onMessage('decryptAESGCM', (dynamic args) {
      // tagHex is optional (empty when already appended); coerce null → "".
      return MBridge.decryptAESGCM(args[0], args[1], args[2], args[3] ?? '');
    });
    runtime.onMessage('deobfuscateJsPassword', (dynamic args) {
      return MBridge.deobfuscateJsPassword(args[0]);
    });
    runtime.onMessage('unpackJsAndCombine', (dynamic args) {
      return JsUnpacker.unpackAndCombine(args[0]) ?? "";
    });
    runtime.onMessage('unpackJs', (dynamic args) {
      return JSPacker(args[0]).unpack() ?? "";
    });
    runtime.onMessage('parseDates', (dynamic args) {
      final list = args[0] as List? ?? [];
      final format = args[1]?.toString() ?? '';
      final locale = args[2]?.toString() ?? '';
      return parseDates(list, format, locale);
    });
    runtime.onMessage('evaluateJavascriptViaWebview', (dynamic args) async {
      return http
          .post(
            Uri.parse('http://localhost:$cfPort/evaluateJavascriptViaWebview'),
            headers: webviewServerHeaders,
            body: jsonEncode({
              'url': args[0]!,
              'headers': (args[1]! as Map).toMapStringString!,
              'scripts': (args[2]! as List).map((e) => e.toString()).toList(),
              "time": args.length > 3 ? args[3] ?? 30 : 30,
            }),
          )
          .then((res) {
            if (res.statusCode == 200) {
              final data = jsonDecode(res.body) as Map<String, dynamic>;
              return data['result']?.toString() ?? '';
            }
            return '';
          });
    });
    runtime.onMessage('createHlsProxyUrl', (dynamic args) async {
      final url = args[0]?.toString() ?? '';
      final headers =
          (args.length > 1 ? args[1] as Map? : null)?.toMapStringString ??
          const <String, String>{};
      return HlsProxyService.instance.createUrl(url, headers);
    });
    runtime.onMessage('parseEpub', (dynamic args) async {
      final book = await _openBook(args);
      return jsonEncode({
        "title": book.name,
        "author": book.author,
        "chapters": [for (final chapter in book.chapters) chapter.name],
      });
    });
    runtime.onMessage('parseEpubChapter', (dynamic args) async {
      final book = await _openBook(args);
      final chapter = book.chapters.firstWhereOrNull(
        (element) => element.name == args[3],
      );
      return chapter?.content;
    });

    runtime.evaluate('''
function cryptoHandler(text, iv, secretKeyString, encrypt) {
    return sendMessage(
        "cryptoHandler",
        JSON.stringify([text, iv, secretKeyString, encrypt])
    );
}
function encryptAESCryptoJS(plainText, passphrase) {
    return sendMessage(
        "encryptAESCryptoJS",
        JSON.stringify([plainText, passphrase])
    );
}
function decryptAESCryptoJS(encrypted, passphrase) {
    return sendMessage(
        "decryptAESCryptoJS",
        JSON.stringify([encrypted, passphrase])
    );
}
function decryptAESGCM(encrypted, keyHex, ivHex, tagHex = "") {
    return sendMessage(
        "decryptAESGCM",
        JSON.stringify([encrypted, keyHex, ivHex, tagHex])
    );
}
function deobfuscateJsPassword(inputString) {
    return sendMessage(
        "deobfuscateJsPassword",
        JSON.stringify([inputString])
    );
}
function unpackJsAndCombine(scriptBlock) {
    return sendMessage(
        "unpackJsAndCombine",
        JSON.stringify([scriptBlock])
    );
}
function unpackJs(packedJS) {
    return sendMessage(
        "unpackJs",
        JSON.stringify([packedJS])
    );
}
function parseDates(value, dateFormat, dateFormatLocale) {
    return sendMessage(
        "parseDates",
        JSON.stringify([value, dateFormat, dateFormatLocale])
    );
}
async function evaluateJavascriptViaWebview(url, headers, scripts, time = 30) {
    return await sendMessage(
        "evaluateJavascriptViaWebview",
        JSON.stringify([url, headers, scripts, time])
    );
}
async function createHlsProxyUrl(url, headers = {}) {
    return await sendMessage(
        "createHlsProxyUrl",
        JSON.stringify([url, headers])
    );
}
async function parseEpub(bookName, url, headers) {
    return JSON.parse(await sendMessage(
        "parseEpub",
        JSON.stringify([bookName, url, headers])
    ));
}
async function parseEpubChapter(bookName, url, headers, chapterTitle) {
    return await sendMessage(
        "parseEpubChapter",
        JSON.stringify([bookName, url, headers, chapterTitle])
    );
}
''');
  }

  Future<EpubNovel> _openBook(List args) async {
    final url = args[1] as String;
    final pending = _books[url] ??= _loadBook(
      url,
      (args[2] as Map?)?.toMapStringString,
    );
    try {
      return await pending;
    } catch (_) {
      _books.remove(url);
      rethrow;
    }
  }

  Future<EpubNovel> _loadBook(String url, Map<String, String>? headers) async {
    final tmpDirectory = (await StorageProvider().getTmpDirectory())!;
    if (Platform.isAndroid) {
      final nomedia = File(p.join(tmpDirectory.path, ".nomedia"));
      if (!await nomedia.exists()) await nomedia.create();
    }
    final bytes = await fetchEpubBytes(
      MClient.init(),
      tmpDirectory,
      url,
      headers,
    );
    return parseEpubFromBytes(epubBytes: bytes, fullData: true);
  }
}
