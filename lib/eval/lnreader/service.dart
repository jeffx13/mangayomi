import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/eval/javascript/js_errors.dart';
import 'package:mangayomi/eval/lnreader/filters.dart';
import 'package:mangayomi/eval/lnreader/http.dart';
import 'package:mangayomi/eval/lnreader/m_plugin.dart';
import 'package:mangayomi/eval/lnreader/preferences.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/video.dart';

import '../interface.dart';
import '../js_runtime.dart';
import 'js_cheerio.dart';
import 'js_htmlparser.dart';
import 'js_libs.dart';
import 'js_polyfills.dart';
import 'js_require.dart';

class LNReaderExtensionService implements ExtensionService {
  late JavascriptRuntime runtime;
  @override
  late Source source;
  bool _isInitialized = false;
  late JsCheerio _jsCheerio;
  late final _preferences = LnReaderPreferences(source);

  /// How many of a novel's chapter pages are asked for at once.
  static const _pagesAtOnce = 4;

  static final _noSuchPage = RegExp(
    // A host that is not found is no end of the list.
    r'\b404\b|(?<!\bhost )\bnot found',
    caseSensitive: false,
  );

  bool _hasParsePage() =>
      runtime.evaluate('typeof extension.parsePage').stringResult == 'function';

  LNReaderExtensionService(this.source);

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
    runtime = newJsRuntime(stackSize: 4 * 1024 * 1024);
    runtime.evaluate('''
module={},exports=Function("return this")(),Object.defineProperties(module,{namespace:{set:function(a){exports=a}},exports:{set:function(a){for(var b in a)a.hasOwnProperty(b)&&(exports[b]=a[b])},get:function(){return exports}}});
''');
    JsPolyfills(runtime).init();
    JsHttpClient(runtime, site: source.baseUrl).init();
    JsLibs(runtime).init();
    JsHtmlParser(runtime).init();
    _jsCheerio = JsCheerio(runtime)..init();
    _preferences.listen(runtime);
    JsRequire(runtime).init('${source.id ?? source.name ?? 'default'}');
    // evaluate() returns a failure instead of throwing it.
    _throwIfError(
      runtime.evaluate('''
// In a function, as LNReader runs it, so that no name of the plugin's is taken.
const extension = (function (module) {
const exports = module.exports = {};
${source.sourceCode}
return exports.default;
})({});
// Every page is waited for, so that none is left running when the engine
// closes; each answers for itself.
const mangayomiParsePages = async (path, pages) =>
  (await Promise.allSettled(
    pages.map(async (page) => extension.parsePage(path, page))
  )).map((s) =>
    s.status === "fulfilled" ? { page: s.value } : { error: String(s.reason) }
  );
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
      _jsCheerio.dispose();
    } catch (_) {}
    try {
      runtime.dispose();
    } catch (_) {}
  }

  @override
  Map<String, String> getHeaders() {
    _init();
    try {
      final res = runtime.evaluate(
        'JSON.stringify((extension.imageRequestInit && extension.imageRequestInit.headers) ? extension.imageRequestInit.headers : (extension.headers || null))',
      );
      final decoded = jsonDecode(res.stringResult) as Map?;
      if (decoded != null) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  @override
  bool get supportsLatest {
    return true;
  }

  @override
  String get sourceBaseUrl {
    return source.baseUrl!;
  }

  /// The novels [call] returns. The plugins do not say where their lists end.
  Future<MPages> _novels(String call) async => MPages(
    list: [
      for (final e in await _extensionCallAsync<List>(call))
        if (NovelItem.fromJson(e) case final novel)
          MManga(
            name: novel.name,
            imageUrl: novel.cover,
            link: novel.path,
            chapters: [],
          ),
    ],
    hasNextPage: true,
  );

  @override
  Future<MPages> getPopular(int page) => _novels(
    'popularNovels($page, {showLatestNovels: false, filters: extension.filters})',
  );

  @override
  Future<MPages> getLatestUpdates(int page) => _novels(
    'popularNovels($page, {showLatestNovels: true, filters: extension.filters})',
  );

  @override
  Future<MPages> search(String query, int page, List<dynamic> filters) async {
    // searchNovels takes no filters: they apply to browsing, so a search with
    // no text and some filters browses with them.
    final declared = _declaredFilters();
    final browse = query.trim().isEmpty && declared.isNotEmpty;
    final call = browse
        ? 'popularNovels($page, {showLatestNovels: false, filters: '
              '${jsonEncode(lnReaderFilterValues(declared, filters))}})'
        : 'searchNovels(${jsonEncode(query)},$page)';
    return _novels(call);
  }

  @override
  Future<MManga> getDetail(String url) async {
    List<ChapterItem>? chapters = [];
    final item = SourceNovel.fromJson(
      await _extensionCallAsync<Map<String, dynamic>>(
        'parseNovel(${jsonEncode(url)})',
      ),
    );
    chapters = item.chapters ?? [];
    if (chapters.isEmpty || (item.totalPages != null && item.totalPages! > 1)) {
      final paginatedChapters = <ChapterItem>[...chapters];
      int pageNum = paginatedChapters.isEmpty ? 1 : 2;
      final total = item.totalPages;
      // Without a count, a page that brings nothing new is past the last.
      final seen = {for (final c in paginatedChapters) c.path};
      var more = total != null || _hasParsePage();
      while (more && (total == null || pageNum <= total)) {
        // Without a count each page says whether there is another.
        final last = total == null
            ? pageNum
            : min(pageNum + _pagesAtOnce - 1, total);
        final call =
            'mangayomiParsePages(${jsonEncode(item.path)}, '
            '${jsonEncode([for (var i = pageNum; i <= last; i++) '$i'])})';
        final answers =
            jsonDecode(await _stringCall(call, onPlugin: false)) as List;
        for (final answer in answers.cast<Map<String, dynamic>>()) {
          if (answer['error'] case final String error) {
            // A plugin asked past its last page may say so by failing.
            if (total == null &&
                paginatedChapters.isNotEmpty &&
                _noSuchPage.hasMatch(error)) {
              more = false;
              break;
            }
            throw _failure(call, error);
          }
          final sourcePage = SourcePage.fromJson(answer['page']);
          if (sourcePage.chapters.isEmpty ||
              (total == null &&
                  !sourcePage.chapters.any((c) => !seen.contains(c.path)))) {
            more = false;
            break;
          }
          paginatedChapters.addAll(sourcePage.chapters);
          seen.addAll(sourcePage.chapters.map((c) => c.path));
          if (total == null && sourcePage.chapters.length < 5) more = false;
        }
        pageNum = last + 1;
      }
      if (paginatedChapters.isNotEmpty) {
        chapters = paginatedChapters;
      }
    }

    final chaps = chapters
        .map(
          (e) => MChapter(
            name: e.name,
            url: e.path,
            scanlator: e.scanlator,
            dateUpload: e.releaseTime == null
                ? null
                : DateTime.tryParse(e.releaseTime!)?.millisecondsSinceEpoch
                          .toString() ??
                      int.tryParse(e.releaseTime!)?.toString(),
          ),
        )
        .toList();
    return MManga(
      name: item.name,
      imageUrl: item.cover,
      link: item.path,
      artist: item.artist,
      author: item.author,
      description: item.summary,
      status: switch (item.status) {
        "Ongoing" => Status.ongoing,
        "Completed" || "Publishing Finished" => Status.completed,
        "On Hiatus" => Status.onHiatus,
        "Cancelled" => Status.canceled,
        _ => Status.unknown,
      },
      genre: item.genres?.split(","),
      chapters: chaps.reversed.toList(),
    );
  }

  @override
  Future<List<PageUrl>> getPageList(String url) async {
    return [];
  }

  @override
  Future<List<Danmaku>> getDanmaku(String url) async => const [];

  @override
  Future<List<Video>> getVideoList(String url) async {
    return [];
  }

  @override
  Future<String> getHtmlContent(String name, String url) async {
    return _stringCall('parseChapter(${jsonEncode(url)})');
  }

  @override
  Future<String> cleanHtmlContent(String html) async {
    return html;
  }

  @override
  FilterList getFilterList() {
    return FilterList(lnReaderFilterWidgets(_declaredFilters()));
  }

  /// The plugin's `filters` object; empty when it has none.
  Map<String, dynamic> _declaredFilters() {
    try {
      return _extensionCall<Map<String, dynamic>>('filters');
    } catch (_) {
      return {};
    }
  }

  @override
  List<SourcePreference> getSourcePreferences() {
    _init();
    try {
      final res = runtime.evaluate('JSON.stringify(extension.pluginSettings)');
      final decoded = jsonDecode(res.stringResult);
      if (decoded == null) return [];

      return _preferences.fromPluginSettings(decoded);
    } catch (_) {
      return [];
    }
  }

  T _extensionCall<T>(String call) {
    _init();
    final res = runtime.evaluate('JSON.stringify(extension.$call)');
    _throwIfError(res, call);
    return jsonDecode(res.stringResult) as T;
  }

  Future<T> _extensionCallAsync<T>(String call) async =>
      jsonDecode(await _stringCall(call)) as T;

  /// The JSON of the plugin's [call], or of a call of our own.
  Future<String> _stringCall(String call, {bool onPlugin = true}) async {
    _init();
    try {
      final promised = await callSource(
        runtime,
        'jsonStringify(() => ${onPlugin ? 'extension.' : ''}$call)',
        quiet: _quiet,
        check: (evaluated) => _throwIfError(evaluated, call),
      );
      _throwIfError(promised, call);
      return promised.stringResult;
    } on JSError catch (e) {
      throw _failure(call, e.message);
    } on TimeoutException {
      throw _failure(call, 'no answer after ${_quiet.inMinutes} minutes');
    }
  }

  static const _quiet = Duration(minutes: 3);

  void _throwIfError(JsEvalResult result, String what) {
    if (result.isError) throw _failure(what, result.stringResult);
  }

  Exception _failure(String what, String reported) => Exception(
    jsExtensionErrorMessage(
      sourceName: source.name ?? 'unknown',
      whileDoing: what,
      reported: reported,
    ),
  );
}
