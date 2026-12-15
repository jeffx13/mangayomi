import 'dart:async';
import 'dart:collection';
import 'dart:convert';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:mangayomi/eval/javascript/dom_selector.dart';
import 'package:mangayomi/eval/javascript/js_errors.dart';
import 'package:mangayomi/eval/http_response_extensions.dart';
import 'package:mangayomi/eval/javascript/extractors.dart';
import 'package:mangayomi/eval/javascript/http.dart';
import 'package:mangayomi/eval/javascript/preferences.dart';
import 'package:mangayomi/eval/javascript/utils.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/utils/log/log.dart';

import '../interface.dart';

class JsExtensionService implements ExtensionService {
  late JavascriptRuntime runtime;
  @override
  late Source source;
  bool _isInitialized = false;
  late JsDomSelector _jsDomSelector;

  JsExtensionService(this.source);

  void _init() {
    if (_isInitialized) return;
    try {
      _load();
    } catch (_) {
      _release();
      rethrow;
    }
  }

  void _load() {
    runtime = getJavascriptRuntime();
    JsHttpClient(runtime).init();
    _jsDomSelector = JsDomSelector(runtime)..init();
    JsUtils(runtime).init();
    JsVideosExtractors(runtime).init();
    JsPreferences(runtime, source).init();
    final sourceJson = jsonEncode(source.toMSource().toJson());

    runtime.evaluate('''
class MProvider {
    get source() {
        return $sourceJson;
    }
    get supportsLatest() {
        throw new Error("supportsLatest not implemented");
    }
    getHeaders(url) {
        throw new Error("getHeaders not implemented");
    }
    async getPopular(page) {
        throw new Error("getPopular not implemented");
    }
    async getLatestUpdates(page) {
        throw new Error("getLatestUpdates not implemented");
    }
    async search(query, page, filters) {
        throw new Error("search not implemented");
    }
    async getDetail(url) {
        throw new Error("getDetail not implemented");
    }
    async getPageList() {
        throw new Error("getPageList not implemented");
    }
    async getVideoList(url) {
        throw new Error("getVideoList not implemented");
    }
    // [{time: seconds, text, mode?: 1-3 scroll/4 bottom/5 top, color?: 0xRRGGBB, weight?: 0-11, colorful?}]
    async getDanmaku(url) {
        return [];
    }
    async getHtmlContent(name, url) {
        throw new Error("getHtmlContent not implemented");
    }
    async cleanHtmlContent(html) {
        throw new Error("cleanHtmlContent not implemented");
    }
    getFilterList() {
        throw new Error("getFilterList not implemented");
    }
    getSourcePreferences() {
        throw new Error("getSourcePreferences not implemented");
    }
}
async function jsonStringify(fn) {
    return JSON.stringify(await fn());
}
''');
    // evaluate() reports a failure by returning a result with isError set; it
    // does not throw. Ignoring that meant a source which failed to evaluate
    // still set _isInitialized, so `extention` was never created and every
    // later call answered its default. That is what "Video list is empty"
    // was: not an empty list from the source, but a source that never loaded.
    // See #873.
    _throwIfError(
      runtime.evaluate('''${source.sourceCode}
var extention = new DefaultExtension();
'''),
      'loading the source',
    );
    _isInitialized = true;
  }

  @override
  void dispose() {
    if (!_isInitialized) return;
    _release();
  }

  void _release() {
    _isInitialized = false;
    try {
      _jsDomSelector.dispose();
    } catch (_) {}
    try {
      runtime.dispose();
    } catch (_) {}
  }

  @override
  Map<String, String> getHeaders() {
    return _extensionCall<Map>(
      'getHeaders(${jsonEncode(source.baseUrl ?? '')})',
      {},
    ).toMapStringString!;
  }

  @override
  bool get supportsLatest {
    return _extensionCall<bool>('supportsLatest', true);
  }

  @override
  String get sourceBaseUrl {
    return source.baseUrl!;
  }

  @override
  Future<MPages> getPopular(int page) async {
    return MPages.fromJson(
      await _extensionCallAsync('getPopular($page)', 'loading Popular'),
    );
  }

  @override
  Future<MPages> getLatestUpdates(int page) async {
    return MPages.fromJson(
      await _extensionCallAsync('getLatestUpdates($page)', 'loading Latest'),
    );
  }

  @override
  Future<MPages> search(String query, int page, List<dynamic> filters) async {
    return MPages.fromJson(
      await _extensionCallAsync(
        'search(${jsonEncode(query)},$page,${jsonEncode(filterValuesListToJson(filters))})',
        'searching',
      ),
    );
  }

  @override
  Future<MManga> getDetail(String url) async {
    return MManga.fromJson(
      await _extensionCallAsync(
        'getDetail(${jsonEncode(url)})',
        'loading details',
      ),
    );
  }

  @override
  Future<List<PageUrl>> getPageList(String url) async {
    final pages = <PageUrl>[];

    for (final e in await _extensionCallAsync<List>(
      'getPageList(${jsonEncode(url)})',
      'loading pages',
    )) {
      if (e != null) {
        final page = e is String
            ? PageUrl(e.trim())
            : PageUrl.fromJson((e as Map).toMapStringDynamic!);
        pages.add(page);
      }
    }

    return pages;
  }

  @override
  Future<List<Video>> getVideoList(String url) async {
    final videos = LinkedHashSet<Video>(
      equals: (a, b) => a.url == b.url && a.originalUrl == b.originalUrl,
      hashCode: (v) => Object.hash(v.url, v.originalUrl),
    );

    for (final element in await _extensionCallAsync<List>(
      'getVideoList(${jsonEncode(url)})',
      'loading videos',
    )) {
      if (element['url'] != null) {
        videos.add(
          Video.fromJson({
            ...element,
            'originalUrl': element['originalUrl'] ?? element['url'],
          }),
        );
      }
    }
    return videos.toList();
  }

  @override
  Future<List<Danmaku>> getDanmaku(String url) async {
    final raw = await _extensionCallAsync<List>(
      'getDanmaku(${jsonEncode(url)})',
      'loading danmaku',
    );
    final list = <Danmaku>[];
    for (final e in raw) {
      try {
        list.add(Danmaku.fromJson(e as Map));
      } on TypeError {
        // Counted below.
      }
    }
    if (list.length < raw.length) {
      Logger.add(
        LoggerLevel.warning,
        'Extension "${source.name}" returned ${raw.length - list.length} '
        'malformed danmaku entries',
      );
    }
    return list;
  }

  @override
  Future<String> getHtmlContent(String name, String url) async {
    return _stringCall(
      'getHtmlContent(${jsonEncode(name)}, ${jsonEncode(url)})',
      what: 'loading content',
    );
  }

  @override
  Future<String> cleanHtmlContent(String html) async {
    return _stringCall(
      'cleanHtmlContent(${jsonEncode(html)})',
      what: 'cleanHtmlContent',
    );
  }

  @override
  FilterList getFilterList() {
    return FilterList(
      fromJsonFilterValuesToList(
        _extensionCall('getFilterList()', [], 'loading filters'),
      ),
    );
  }

  @override
  List<SourcePreference> getSourcePreferences() {
    return _extensionCall(
      'getSourcePreferences()',
      [],
    ).map((e) => SourcePreference.fromJson(e)..sourceId = source.id).toList();
  }

  T _extensionCall<T>(String call, T def, [String? what]) {
    _init();

    final res = runtime.evaluate('JSON.stringify(extention.$call)');
    if (res.isError) {
      // A source that simply does not implement an optional method is not a
      // failure, and falling back is the whole point of `def`. Anything else
      // is a real error and used to arrive as a JSON parse failure, or as
      // silence when def was non-null.
      if (_isNotImplemented(res) && def != null) return def;
      _throwIfError(res, what ?? call, call);
    }

    try {
      return jsonDecode(res.stringResult) as T;
    } catch (_) {
      if (def != null) return def;
      rethrow;
    }
  }

  Future<String> _stringCall(String call, {String? what}) async {
    _init();
    final evaluated = await runtime.evaluateAsync(
      'jsonStringify(() => extention.$call)',
    );
    _throwIfError(evaluated, what ?? call, call);

    final JsEvalResult promised;
    try {
      promised = await runtime.handlePromise(evaluated, timeout: _callDeadline);
    } on TimeoutException {
      throw Exception(
        jsExtensionErrorMessage(
          sourceName: source.name ?? 'unknown',
          whileDoing: what ?? call,
          reported: 'no answer after ${_callDeadline.inMinutes} minutes',
        ),
      );
    }
    _throwIfError(promised, what ?? call, call);
    return promised.stringResult;
  }

  // Each request has its own timeout; this bounds a source that never settles.
  static const _callDeadline = Duration(minutes: 3);

  Future<T> _extensionCallAsync<T>(String call, [String? what]) async =>
      jsonDecode(await _stringCall(call, what: what)) as T;

  /// Turns a failed evaluation into an error that says what the source
  /// actually reported.
  ///
  /// Without this the message reaching the reader is either nothing at all or
  /// a JSON parse failure, neither of which says which source broke or why.
  void _throwIfError(JsEvalResult result, String what, [String? call]) {
    if (!result.isError) return;
    if (call != null && call != what) {
      Logger.add(
        LoggerLevel.warning,
        'Extension "${source.name}" failed in $call: ${result.stringResult}',
      );
    }
    throw Exception(
      jsExtensionErrorMessage(
        sourceName: source.name ?? 'unknown',
        whileDoing: what,
        reported: result.stringResult,
      ),
    );
  }

  /// Whether this is the base class saying the source does not implement
  /// something, rather than the source going wrong.
  bool _isNotImplemented(JsEvalResult result) =>
      isNotImplementedError(result.stringResult);
}
