import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/eval/lnreader/js_cheerio.dart';
import 'package:mangayomi/eval/lnreader/js_htmlparser.dart';
import 'package:mangayomi/eval/lnreader/service.dart';
import 'package:mangayomi/eval/source_deadline.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/eval/js_runtime.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/eval/lnreader/preferences.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';

import 'package:mangayomi/services/source_failure.dart';

import '../support/test_db.dart';

void main() {
  group('LNReader JsCheerio Optimizations', () {
    test('ElementCollection length is a property', () {
      final runtime = newJsRuntime();
      final cheerio = JsCheerio(runtime)..init();

      final result = runtime.evaluate('''
        const \$ = load('<a class="next">1</a><a class="next">2</a>');
        JSON.stringify([\$("a.next").length, \$("a.none").length]);
      ''').stringResult;
      expect(result, '[2,0]');

      cheerio.dispose();
      runtime.dispose();
    });

    test('elements from an earlier load stay valid after many more', () {
      final runtime = newJsRuntime();
      final cheerio = JsCheerio(runtime)..init();

      final result = runtime.evaluate(r'''
        const $ = load('<p>first</p>' + '<i>x</i>'.repeat(6000));
        const held = $('p');
        $('i');
        load('<b>other</b>');
        held.text();
      ''').stringResult;
      expect(result, 'first');

      cheerio.dispose();
      runtime.dispose();
    });

    test('head elements and the whole document are reachable', () {
      final runtime = newJsRuntime();
      final cheerio = JsCheerio(runtime)..init();

      final result = runtime.evaluate(r'''
        const $ = load('<html><head><title>T</title>'
          + '<meta property="og:image" content="c.jpg"></head>'
          + '<body><p>b</p></body></html>');
        JSON.stringify([
          $('title').text(),
          $('meta[property="og:image"]').attr('content'),
          $.html().includes('<title>T</title>'),
        ]);
      ''').stringResult;
      expect(result, '["T","c.jpg",true]');

      cheerio.dispose();
      runtime.dispose();
    });

    test(
      'append and prepend insert the fragment without a document wrapper',
      () {
        final runtime = newJsRuntime();
        final cheerio = JsCheerio(runtime)..init();

        final result = runtime.evaluate(r'''
        const $ = load('<div id="a">hello</div>');
        $('#a').append('<p>x</p>');
        $('#a').prepend('<i>y</i>');
        $('#a').html();
      ''').stringResult;
        expect(result, '<i>y</i>hello<p>x</p>');

        cheerio.dispose();
        runtime.dispose();
      },
    );

    test('htmlparser2 Parser decodes entities in text and attributes', () {
      final runtime = newJsRuntime();
      JsHtmlParser(runtime).init();

      final result = runtime.evaluate(r'''
        const events = [];
        new Parser({
          onopentag: (n, a) => events.push(a.title),
          ontext: (t) => events.push(t),
        }).write('<p title="a &amp; b">It&#8217;s &lt;ok&gt;&nbsp;&#x41;</p>');
        events.join("|");
      ''').stringResult;
      expect(result, 'a & b|It\u2019s <ok>\u00a0A');

      runtime.dispose();
    });

    test('find over nested elements gives each match once', () {
      final runtime = newJsRuntime();
      final cheerio = JsCheerio(runtime)..init();

      final result = runtime.evaluate(r'''
        const $ = load('<div><div><p>a</p></div><p>b</p></div><div><p>c</p></div>');
        JSON.stringify([$('div').length, $('div').find('p').map((i, el) => $(el).text()).get()]);
      ''').stringResult;
      expect(result, '[3,["a","b","c"]]');

      cheerio.dispose();
      runtime.dispose();
    });

    test('empty and single-node chains behave like cheerio', () {
      final runtime = newJsRuntime();
      final cheerio = JsCheerio(runtime)..init();

      final result = runtime.evaluate(r'''
        const $ = load('<ul><li><a href="/1">one</a></li><li><a href="/2">two</a></li></ul>');
        const seen = [];
        $('a').each(function () { seen.push($(this).text()); });
        const texts = $('a').map((i, el) => $(el).text()).get();
        const el = $('a').get(1);
        $('a').first().attr('href', '/new');
        JSON.stringify([
          seen,
          texts,
          $('.none').first().find('a').length,
          $('li').last().next().text(),
          $('ul').parent().parent().length,
          $(el).eq(0).text(),
          $(el).length,
          $('a').first().attr('href'),
          $('a').get().length,
        ]);
      ''').stringResult;
      expect(result, '[["one","two"],["one","two"],0,"",1,"two",1,"/new",2]');

      cheerio.dispose();
      runtime.dispose();
    });

    test('htmlparser2 Parser keeps tags after apostrophes in text', () {
      final runtime = newJsRuntime();
      JsHtmlParser(runtime).init();

      final result = runtime.evaluate('''
        const events = [];
        const parser = new Parser({
          onopentagname: (n) => events.push("open:" + n),
          onclosetag: (n) => events.push("close:" + n),
        });
        parser.write("<p>It's <b>bold</b> text</p>");
        events.join(",");
      ''').stringResult;
      expect(result, 'open:p,open:b,close:b,close:p');

      runtime.dispose();
    });

    test('htmlparser2 Parser keeps text after self-closing and void tags', () {
      final runtime = newJsRuntime();
      JsHtmlParser(runtime).init();

      final result = runtime.evaluate(r'''
        const events = [];
        const parser = new Parser({
          onopentag: (n) => events.push("O:" + n),
          ontext: (t) => events.push("T:" + t),
          onclosetag: (n) => events.push("C:" + n),
          oncomment: (t) => events.push("M:" + t),
        });
        parser.write("<p>one<br/>two <i>x</i> <img src='a'/>y<!-- c --> a < b</p>");
        parser.write("<script>if (a<b) {}</script><p>z</p>");
        events.join("|");
      ''').stringResult;
      expect(
        result,
        'O:p|T:one|O:br|C:br|T:two |O:i|T:x|C:i|T: |O:img|C:img|T:y|M: c |'
        'T: a < b|C:p|O:script|T:if (a<b) {}|C:script|O:p|T:z|C:p',
      );

      runtime.dispose();
    });

    test('a failing plugin call surfaces its error instead of an empty list', () async {
      final source = Source()
        ..id = 6
        ..name = 'Failing'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode =
            'exports.default = {popularNovels: async () => { throw new Error("site down"); }};';
      final service = LNReaderExtensionService(source);

      await expectLater(
        service.getPopular(1),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('site down'),
          ),
        ),
      );
      service.dispose();
    });

    test('a plugin that fails to load says so on every call', () async {
      final source = Source()
        ..id = 7
        ..name = 'Broken'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = 'exports.default = {';
      final service = LNReaderExtensionService(source);

      for (final call in [
        () => service.getPopular(1),
        () => service.getHtmlContent('n', '/c'),
      ]) {
        await expectLater(
          call(),
          throwsA(
            isA<Exception>().having(
              (e) => e.toString(),
              'message',
              contains('loading the source'),
            ),
          ),
        );
      }
      service.dispose();
    });

    test('a chapter that throws is an error, not the chapter text', () async {
      final source = Source()
        ..id = 8
        ..name = 'NoChapter'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode =
            'exports.default = {parseChapter: async () => { throw new Error("gone"); }};';
      final service = LNReaderExtensionService(source);

      await expectLater(
        service.getHtmlContent('n', '/c'),
        throwsA(predicate((e) => e.toString().contains('gone'))),
      );
      service.dispose();
    });

    test('the chosen filters reach the plugin when browsing', () async {
      final source = Source()
        ..id = 9
        ..name = 'Filtered'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          const list = (name) => [{name, path: "/" + name, cover: ""}];
          exports.default = {
            filters: {
              sort: {
                type: "Picker", label: "Sort", value: "new",
                options: [{label: "New", value: "new"}, {label: "Top", value: "top"}],
              },
              genres: {
                type: "ExcludableCheckboxGroup", label: "Genres",
                value: {include: [], exclude: []},
                options: [{label: "Action", value: "act"}, {label: "Drama", value: "dra"}],
              },
            },
            popularNovels: async (page, {filters}) =>
              list(filters.sort.value + ":" + filters.genres.value.include + ":" + filters.genres.value.exclude),
            searchNovels: async (query) => list("search:" + query),
          };
        ''';
      final service = LNReaderExtensionService(source);

      final filters = service.getFilterList().filters;
      expect(filters, hasLength(2));
      (filters[0] as SelectFilter).state = 1;
      final genres = (filters[1] as GroupFilter).state;
      (genres[0] as TriStateFilter).state = 1;
      (genres[1] as TriStateFilter).state = 2;

      final browsed = await service.search('', 1, filters);
      expect(browsed.list.single.name, 'top:act:dra');
      final searched = await service.search('dune', 1, filters);
      expect(searched.list.single.name, 'search:dune');
      service.dispose();
    });

    test('dispose closes the engine and a later call starts a new one', () {
      final source = Source()
        ..id = 5
        ..name = 'Dispose'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = 'exports.default = {};';
      final service = LNReaderExtensionService(source);
      service.getHeaders();
      final old = service.runtime;
      service.dispose();

      expect(old.evaluate('typeof extension').stringResult, 'undefined');
      service.getHeaders();
      expect(
        service.runtime.evaluate('typeof extension').stringResult,
        'object',
      );
      service.dispose();
    });

    test('ElementCollection each can break early on returning false', () async {
      final runtime = newJsRuntime();
      final cheerio = JsCheerio(runtime)..init();

      const html = '''
        <ul>
          <li>Item 1</li>
          <li>Item 2</li>
          <li>Item 3</li>
        </ul>
      ''';

      runtime.evaluate('''
        const \$ = load(${jsonStringEscape(html)});
        let count = 0;
        \$("li").each((i, el) => {
          count++;
          if (i === 1) return false;
        });
      ''');

      final count = runtime.evaluate('count').rawResult;
      expect(count, 2);

      cheerio.dispose();
      try {
        runtime.dispose();
      } catch (_) {}
    });
  });

  group('LNReader cheerio', () {
    const fruits =
        '<ul id="fruits"><li class="apple">Apple</li>'
        '<li class="orange">Orange</li><li class="pear">Pear</li></ul>';

    /// What each of [codes] gives, one after the other on the same [html].
    List<Object?> onPage(String html, Iterable<String> codes) {
      final runtime = newJsRuntime();
      final cheerio = JsCheerio(runtime)..init();
      runtime.evaluate('const \$ = load(${jsonEncode(html)});');
      final answers = [
        for (final code in codes)
          runtime.evaluate('JSON.stringify([$code])').stringResult,
      ];
      cheerio.dispose();
      runtime.dispose();
      return [
        for (final answer in answers)
          answer.startsWith('[') ? (jsonDecode(answer) as List).single : answer,
      ];
    }

    test('reads and walks a page as cheerio does', () {
      const answers = {
        r'$("li").text()': 'AppleOrangePear',
        r'$("li").parent().length': 1,
        r'$(".apple").parents().map((i, el) => el.name).get()': [
          'ul',
          'body',
          'html',
        ],
        r'$(".apple").parentsUntil("body").length': 1,
        r'$(".pear").closest("ul").attr("id")': 'fruits',
        r'$(".pear").closest(".pear").length': 1,
        r'$(".apple").nextAll().text()': 'OrangePear',
        r'$(".apple").nextUntil(".pear").text()': 'Orange',
        r'$(".apple").next(".pear").length': 0,
        r'$(".pear").prevAll().text()': 'OrangeApple',
        r'$(".orange").siblings(".pear").text()': 'Pear',
        r'$(".orange").index()': 1,
        r'$("li").index($(".pear"))': 2,
        r'$("li").filter(".orange").attr("class")': 'orange',
        r'$("li").not(".apple").first().text()': 'Orange',
        r'$("li").slice(1, 2).text()': 'Orange',
        r'$("li").eq(-2).text()': 'Orange',
        r'$("ul").children(".pear").end().attr("id")': 'fruits',
        r'$(".pear").add(".apple").first().text()': 'Apple',
        r'$(".apple").next().addBack().text()': 'AppleOrange',
        r'$("li").is(".pear")': true,
        r'$("li").first().is($(".pear"))': false,
        r'$("ul, li").has("li").length': 1,
        r'$("li", "#fruits").length': 3,
        r'$("li:first").text()': 'Apple',
        r'$("ul:last li:last").text()': 'Pear',
        r'$("li:gt(0):first, .pear").text()': 'OrangePear',
        r'$("li").filter(":eq(1)").text()': 'Orange',
        r'$("li:first-child").text()': 'Apple',
        r'$("li:contains(\"Pear\")").length': 1,
        r'$("li:contains(\"pear\")").length': 0,
        r'$("li").map((i, el) => i === 1 ? null : $(el).text()).get()': [
          'Apple',
          'Pear',
        ],
        r'$("li").hasClass("pear")': true,
        r'$("li").get(9) === undefined': true,
        r'$("li").attr("title") === undefined': true,
        r'$(".none").html()': null,
        r'$("ul")[0].attribs.id': 'fruits',
        r'$("ul")[0].children[1].prev.children[0].data': 'Apple',
        r'$("ul").contents()[0] === $(".apple").get(0)': true,
        r'$(".apple").prop("tagName")': 'LI',
        r'$(".pear").prop("outerHTML")': '<li class="pear">Pear</li>',
        r'$.html(".pear")': '<li class="pear">Pear</li>',
        r'$.root().children()[0].name': 'html',
        r'$.contains($("ul")[0], $("li")[0])': true,
      };
      expect(
        Map.fromIterables(answers.keys, onPage(fruits, answers.keys)),
        answers,
      );
    });

    test('changes a page as cheerio does', () {
      const changes = {
        r'$("p:first").replaceWith("<i>c</i>")': '<i>c</i><p>b</p>',
        r'$("p:first").replaceWith($("p:first").contents())': 'a<p>b</p>',
        r'$("p").replaceWith((i, el) => $(el).text() + i)': 'a0b1',
        r'$("p").before("1").after("2")': '1<p>a</p>21<p>b</p>2',
        r'$("p").wrap("<b></b>")': '<b><p>a</p></b><b><p>b</p></b>',
        r'$("p").contents().unwrap()': 'ab',
        r'$("p:first").insertAfter("p:last")': '<p>b</p><p>a</p>',
        r'$("p").append($("<i>c</i>"))': '<p>a<i>c</i></p><p>b<i>c</i></p>',
        r'$("p").prepend("c", "d")': '<p>cda</p><p>cdb</p>',
        r'$("p").text("<c>")': '<p>&lt;c&gt;</p><p>&lt;c&gt;</p>',
        r'$("p").html("<b>c</b>")': '<p><b>c</b></p><p><b>c</b></p>',
        r'$("p").empty()': '<p></p><p></p>',
        r'$("p").remove(":first")': '<p>b</p>',
        r'$("p:first").addClass("c d").removeClass("c")':
            '<p class="d">a</p><p>b</p>',
        r'$("p").attr("id", i => i).last().removeAttr("id")':
            '<p id="0">a</p><p>b</p>',
        r'($("p").contents()[0].data = "c")': '<p>c</p><p>b</p>',
        r'($("p")[0].attribs.id = 1)': '<p id="1">a</p><p>b</p>',
        r'$("div").clone().children().remove()': '<p>a</p><p>b</p>',
      };
      for (final MapEntry(key: code, value: html) in changes.entries) {
        expect(
          onPage('<div><p>a</p><p>b</p></div>', [
            '($code, null)',
            r'$("div").html()',
          ]),
          [null, html],
          reason: code,
        );
      }
    });

    test('a plugin may name its own things as ours are named', () async {
      final service = LNReaderExtensionService(
        Source()
          ..id = 10
          ..name = 'Names'
          ..sourceCodeLanguage = SourceCodeLanguage.lnreader
          ..sourceCode = r'''
            "use strict";
            const { load } = require("cheerio");
            class Parser {}
            let extension = load("<p>a chapter</p>").root().text();
            exports.default = { parseChapter: async () => extension };
          ''',
      );
      expect(await service.getHtmlContent('n', '/c'), '"a chapter"');
      service.dispose();
    });
  });

  group('LNReaderExtensionService storage and headers', () {
    test('storage get and set persist within session', () async {
      final source = Source()
        ..id = 12345
        ..name = 'TestNovelSource'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          const storage = require("@libs/storage").storage;
          storage.set("token", "my_secret_token");
          exports.default = {
            headers: {
              "Authorization": "Bearer " + storage.get("token"),
              "Referer": "https://example.com"
            }
          };
        ''';

      final service = LNReaderExtensionService(source);
      final headers = service.getHeaders();
      expect(headers['Authorization'], 'Bearer my_secret_token');
      expect(headers['Referer'], 'https://example.com');

      service.dispose();
    });

    test('localStorage is what the site holds in the web view', () async {
      await openTestDb();
      await sourceRepository.save(
        Source()
          ..id = 77
          ..name = 'Signed'
          ..isAdded = true
          ..baseUrl = 'https://www.novel.example/'
          ..sourceCodeLanguage = SourceCodeLanguage.lnreader,
      );
      await LnReaderPreferences.keepWebStorage(
        'https://novel.example/account',
        (_) async => '[{"token":"abc"},{"visit":"1"}]',
      );
      await sourcePreferenceRepository.saveStringValue(77, 'earlier', '1');

      final service = LNReaderExtensionService(
        Source()
          ..id = 77
          ..name = 'Signed'
          ..sourceCodeLanguage = SourceCodeLanguage.lnreader
          ..sourceCode = '''
            const lib = require("@libs/storage");
            exports.default = {
              headers: {
                "Token": lib.localStorage.get().token,
                "Visit": lib.sessionStorage.get().visit,
                "Keys": lib.storage.getAllKeys().join(),
              }
            };
          ''',
      );
      expect(service.getHeaders(), {
        'Token': 'abc',
        'Visit': '1',
        'Keys': 'earlier',
      });
      service.dispose();
    });

    test('signing out drops the site\'s storage, clearAll the keys', () async {
      await openTestDb();
      await sourceRepository.save(
        Source()
          ..id = 78
          ..name = 'Signed'
          ..isAdded = true
          ..baseUrl = 'https://www.novel.example/'
          ..sourceCodeLanguage = SourceCodeLanguage.lnreader,
      );
      await LnReaderPreferences.keepWebStorage(
        'https://novel.example/account',
        (_) async => '[{"token":"abc"},{}]',
      );
      final preferences = LnReaderPreferences(Source()..id = 78);
      await sourcePreferenceRepository.saveStringValue(78, 'seen', '1');

      await MClient.deleteAllCookies('https://novel.example/');
      expect(preferences.read('_LocalStorage'), isNull);
      expect(preferences.keys(), ['seen']);

      await preferences.clear();
      expect(preferences.keys(), isEmpty);
    });

    test('imageRequestInit headers take precedence', () async {
      final source = Source()
        ..id = 12345
        ..name = 'TestNovelSource'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          exports.default = {
            headers: {
              "User-Agent": "LegacyUA"
            },
            imageRequestInit: {
              headers: {
                "User-Agent": "CustomLNReaderUA",
                "Referer": "https://novel.com"
              }
            }
          };
        ''';

      final service = LNReaderExtensionService(source);
      final headers = service.getHeaders();
      expect(headers['User-Agent'], 'CustomLNReaderUA');
      expect(headers['Referer'], 'https://novel.com');

      service.dispose();
    });

    test(
      'storage full API supports delete, clearAll, and getAllKeys',
      () async {
        final source = Source()
          ..id = 999
          ..name = 'StorageSource'
          ..sourceCodeLanguage = SourceCodeLanguage.lnreader
          ..sourceCode = '''
          const storageLib = require("@libs/storage");
          const storage = storageLib.storage;
          storage.set("k1", "val1");
          storage.set("k2", "val2");
          const val1 = storage.get("k1");
          const allBefore = storage.getAllKeys();
          storage.delete("k1");
          const afterDelete = storage.getAllKeys();
          storage.clearAll();
          const afterClear = storage.getAllKeys();

          exports.default = {
            val1: val1,
            allBefore: allBefore,
            afterDelete: afterDelete,
            afterClear: afterClear
          };
        ''';

        final service = LNReaderExtensionService(source);
        service.getHeaders(); // triggers _init
        final res = service.runtime
            .evaluate('JSON.stringify(extension)')
            .stringResult;
        expect(res, contains('val1'));
        expect(res, contains('"afterClear":[]'));

        service.dispose();
      },
    );

    test('fetch helpers: headers.get, repeated form keys, unknown modules', () {
      final source = Source()
        ..id = 889
        ..name = 'HelpersSource'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = 'exports.default = {};';
      final service = LNReaderExtensionService(source);
      service.getHeaders();
      final res = service.runtime.evaluate(r'''
        const r = new Response('u', JSON.stringify({headers: {'Content-Type': 'text/x'}}));
        const f = new FormData();
        f.append('genres[]', 'a');
        f.append('genres[]', 2);
        let msg = '';
        try { require('@libs/nope').thing; } catch (e) { msg = e.message; }
        JSON.stringify([r.headers.get('content-type'), JSON.stringify(f), msg]);
      ''').stringResult;
      expect(
        res,
        '["text/x","{\\"_data\\":[[\\"genres[]\\",\\"a\\"],[\\"genres[]\\",\\"2\\"]]}",'
        '"Unsupported module @libs/nope"]',
      );
      service.dispose();
    });

    test('a plugin falls back to the @libs/pluginError it bundles', () {
      final source = Source()
        ..id = 890
        ..name = 'BundledErrors'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          var e = {checkResponse: (r) => r + " checked"};
          var i = require("@libs/pluginError") || e;
          exports.default = {checked: (0, i.checkResponse)("ok")};
        ''';
      final service = LNReaderExtensionService(source);
      service.getHeaders();
      expect(
        service.runtime.evaluate('JSON.stringify(extension)').stringResult,
        '{"checked":"ok checked"}',
      );
      service.dispose();
    });

    test('@libs/fetch exports fetchText and fetchApi', () async {
      final source = Source()
        ..id = 888
        ..name = 'FetchSource'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          const fetchLib = require("@libs/fetch");
          exports.default = {
            hasFetchApi: typeof fetchLib.fetchApi === "function",
            hasFetchText: typeof fetchLib.fetchText === "function"
          };
        ''';

      final service = LNReaderExtensionService(source);
      service.getHeaders();
      final res = service.runtime
          .evaluate('JSON.stringify(extension)')
          .stringResult;
      expect(res, contains('"hasFetchApi":true'));
      expect(res, contains('"hasFetchText":true'));

      service.dispose();
    });

    test('@libs/novelStatus includes STUB and Inactive', () async {
      final source = Source()
        ..id = 777
        ..name = 'StatusSource'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          const statusLib = require("@libs/novelStatus");
          exports.default = {
            stub: statusLib.NovelStatus.STUB,
            inactive: statusLib.NovelStatus.Inactive,
            finished: statusLib.NovelStatus.PublishingFinished
          };
        ''';

      final service = LNReaderExtensionService(source);
      service.getHeaders();
      final res = service.runtime
          .evaluate('JSON.stringify(extension)')
          .stringResult;
      expect(res, contains('"stub":"STUB"'));
      expect(res, contains('"inactive":"Inactive"'));
      expect(res, contains('"finished":"Publishing Finished"'));

      service.dispose();
    });

    test('getDetail handles totalPages pagination and scanlator', () async {
      final source = Source()
        ..id = 555
        ..name = 'PagedNovelSource'
        ..baseUrl = 'https://pagednovel.com'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          exports.default = {
            parseNovel: async (url) => {
              return {
                name: "Test Novel",
                path: url,
                cover: "https://cover.jpg",
                status: "Publishing Finished",
                totalPages: 2,
                chapters: [
                  { name: "Chapter 1", path: "/c1", scanlator: "Group A" }
                ]
              };
            },
            parsePage: async (novelPath, page) => {
              if (page === "2") {
                return {
                  chapters: [
                    { name: "Chapter 2", path: "/c2", scanlator: ["Group B", "Group C"] }
                  ]
                };
              }
              return { chapters: [] };
            }
          };
        ''';

      final service = LNReaderExtensionService(source);
      final manga = await service.getDetail('/novel/1');
      expect(manga.name, 'Test Novel');
      expect(manga.chapters!.length, 2);
      // reversed order: Chapter 2 first, Chapter 1 second
      expect(manga.chapters![0].name, 'Chapter 2');
      expect(manga.chapters![0].scanlator, 'Group B, Group C');
      expect(manga.chapters![1].name, 'Chapter 1');
      expect(manga.chapters![1].scanlator, 'Group A');

      service.dispose();
    });

    test('getDetail fails when a known chapter page fails', () async {
      final source = Source()
        ..id = 556
        ..name = 'FailingPageSource'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          exports.default = {
            parseNovel: async (url) => ({
              name: "N", path: url, totalPages: 3,
              chapters: [{ name: "Chapter 1", path: "/c1" }]
            }),
            parsePage: async () => { throw new Error("page down"); }
          };
        ''';
      final service = LNReaderExtensionService(source);
      await expectLater(
        service.getDetail('/novel/1'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('page down'),
          ),
        ),
      );
      service.dispose();
    });

    LNReaderExtensionService countless(String beyond) =>
        LNReaderExtensionService(
          Source()
            ..id = 560
            ..name = 'Countless'
            ..sourceCodeLanguage = SourceCodeLanguage.lnreader
            ..sourceCode =
                '''
          exports.default = {
            parseNovel: async (url) => ({ name: "N", path: url }),
            parsePage: async (path, page) => {
              if (+page > 60) $beyond;
              return { chapters: [1, 2, 3, 4, 5].map(
                (i) => ({ name: page + "." + i, path: page + "." + i })) };
            },
          };
        ''',
        );

    for (final (what, beyond) in [
      ('an empty page', 'return { chapters: [] }'),
      ('a 404', 'throw new Error("HTTP 404")'),
      (
        'the last page again',
        'return { chapters: [{ name: "60.1", path: "60.1" }] }',
      ),
    ]) {
      test('chapter pages without a count end at $what', () async {
        final service = countless(beyond);
        final manga = await service.getDetail('/n');
        expect(manga.chapters, hasLength(300));
        service.dispose();
      });
    }

    test('a failed chapter page is not taken for the last one', () async {
      for (final error in ['too many requests', 'Host not found']) {
        final service = countless('throw new Error("$error")');
        await expectLater(
          service.getDetail('/n'),
          throwsA(predicate((e) => '$e'.contains(error))),
        );
        service.dispose();
      }
    });

    test('known chapter pages are asked for a few at a time', () async {
      final source = Source()
        ..id = 558
        ..name = 'ManyPagesSource'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          let running = 0, most = 0;
          exports.default = {
            parseNovel: async (url) => ({
              name: "N", path: url, totalPages: 7,
              chapters: [{ name: "1", path: "/c1" }]
            }),
            parsePage: async (path, page) => {
              most = Math.max(most, ++running);
              await null;
              running--;
              // The site's count runs one past its last page.
              if (page === "7") return { chapters: [] };
              return { chapters: [{ name: page, path: "/c" + page }] };
            },
            most: () => most
          };
        ''';
      final service = LNReaderExtensionService(source);

      final manga = await service.getDetail('/novel/1');

      expect(manga.chapters!.map((c) => c.name), [
        '6',
        '5',
        '4',
        '3',
        '2',
        '1',
      ]);
      expect(service.runtime.evaluate('extension.most()').stringResult, '4');
      service.dispose();
    });

    test('a site that refuses is a failure, not an empty list', () async {
      final createClient = MClient.createRhttpClient;
      MClient.rhttpPool.clear();
      MClient.createRhttpClient = (_) => MockClient(
        (request) async => http.Response('no', 403, request: request),
      );
      addTearDown(() {
        MClient.createRhttpClient = createClient;
        MClient.rhttpPool.clear();
      });
      final service = LNReaderExtensionService(
        Source()
          ..id = 560
          ..name = 'Refused'
          ..sourceCodeLanguage = SourceCodeLanguage.lnreader
          ..sourceCode = '''
            const lib = require("@libs/fetch");
            exports.default = {
              popularNovels: async () => {
                await lib.fetchApi("https://novel.example/list");
                return [];
              }
            };
          ''',
      );
      addTearDown(service.dispose);

      await expectLater(
        explainingSourceFailures(
          () => service.getPopular(1),
          nothing: (pages) => pages.list.isEmpty,
          errorFails: true,
        ),
        throwsA(
          isA<SourceFailure>().having(
            (e) => e.problem,
            'problem',
            SourceProblem.refused,
          ),
        ),
      );
    });

    test('each request is announced and asks as a browser does', () async {
      final sent = <String?>[];
      final createClient = MClient.createRhttpClient;
      MClient.rhttpPool.clear();
      MClient.createRhttpClient = (_) => MockClient((request) async {
        sent.add(request.headers['user-agent']);
        return http.Response('ok', 200);
      });
      addTearDown(() {
        MClient.createRhttpClient = createClient;
        MClient.rhttpPool.clear();
      });
      final source = Source()
        ..id = 559
        ..name = 'Fetching'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          const lib = require("@libs/fetch");
          exports.default = {
            parseChapter: async () =>
              await lib.fetchText("https://novel.example/a") +
              await lib.fetchText("https://novel.example/b",
                {headers: {"User-Agent": "Own"}}),
          };
        ''';
      var answered = 0;
      final service = LNReaderExtensionService(source);

      await hearingAnswers(
        () => answered++,
        () => service.getHtmlContent('n', '/c'),
      );

      expect(answered, 2);
      expect(sent, [defaultUserAgent, 'Own']);
      service.dispose();
    });

    test('Headers, base64 and text bytes work as in a browser', () {
      final service = LNReaderExtensionService(
        Source()
          ..id = 11
          ..name = 'Browser'
          ..sourceCodeLanguage = SourceCodeLanguage.lnreader
          ..sourceCode = 'exports.default = {};',
      )..getHeaders();
      const answers = {
        r'''(h => { h.append("a", 3); return h; })(new Headers({A: 1, b: 2}))''':
            {'a': '1, 3', 'b': '2'},
        'new Headers([["X-Y", "z"]]).get("x-y")': 'z',
        'new Headers().get("a")': null,
        'btoa("a") + btoa("ab") + btoa("abc") + btoa("\\xff\\0")':
            'YQ==YWI=YWJj/wA=',
        'atob("YQ==") + atob("YWI") + atob("YWJj\\n") + atob("/wA=").length':
            'aababc2',
        'new TextDecoder("utf-8").decode(new TextEncoder().encode("aé読😀"))':
            'aé読😀',
        'new TextDecoder().decode(Uint8Array.of(97, 0xe8, 98, 0xff))':
            'a\ufffdb\ufffd',
      };
      for (final MapEntry(key: code, :value) in answers.entries) {
        final answer = service.runtime.evaluate('JSON.stringify([$code])');
        expect(jsonDecode(answer.stringResult), [value], reason: code);
      }
      service.dispose();
    });

    test('URL reads addresses as a browser does', () {
      final source = Source()
        ..id = 560
        ..name = 'Addresses'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = 'exports.default = {};';
      final service = LNReaderExtensionService(source);
      service.getHeaders();

      final result = service.runtime.evaluate(r'''
        const base = "https://x.com/list/page?old=1";
        const search = new URL("search", base);
        search.searchParams.append("q", "a&b #c");
        search.searchParams.set("page", 2);
        let refused = false;
        try { new URL("/novel/1"); } catch (e) { refused = e instanceof TypeError; }
        JSON.stringify([
          new URL("/novel/1", base).href,
          new URL("chapter-2", base).toString(),
          new URL("//cdn.example/a.jpg", base).href,
          search.toString(),
          search.searchParams.get("q"),
          new URL("https://x.com:8080?k=v#top").host,
          refused,
        ]);
      ''').stringResult;

      expect(jsonDecode(result), [
        'https://x.com/novel/1',
        'https://x.com/list/chapter-2',
        'https://cdn.example/a.jpg',
        'https://x.com/list/search?q=a%26b+%23c&page=2',
        'a&b #c',
        'x.com:8080',
        true,
      ]);
      service.dispose();
    });

    test('a chapter without a release time keeps no date', () async {
      final source = Source()
        ..id = 557
        ..name = 'UndatedSource'
        ..sourceCodeLanguage = SourceCodeLanguage.lnreader
        ..sourceCode = '''
          exports.default = {
            parseNovel: async (url) => ({
              name: "N", path: url,
              chapters: [
                { name: "A", path: "/a" },
                { name: "B", path: "/b", releaseTime: "not a date" }
              ]
            })
          };
        ''';
      final service = LNReaderExtensionService(source);
      final manga = await service.getDetail('/novel/1');
      expect(manga.chapters!.map((c) => c.dateUpload), [null, null]);
      service.dispose();
    });

    test(
      'getSourcePreferences maps LNReader pluginSettings correctly',
      () async {
        final source = Source()
          ..id = 444
          ..name = 'SettingsNovelSource'
          ..sourceCodeLanguage = SourceCodeLanguage.lnreader
          ..sourceCode = '''
          exports.default = {
            pluginSettings: {
              enableRomance: {
                label: "Enable Romance Filter",
                value: true,
                type: "Switch"
              },
              theme: {
                label: "Reader Theme",
                value: "dark",
                type: "Select",
                options: [
                  { label: "Light Theme", value: "light" },
                  { label: "Dark Theme", value: "dark" }
                ]
              },
              tags: {
                label: "Select Tags",
                value: ["isekai"],
                type: "CheckboxGroup",
                options: [
                  { label: "Isekai", value: "isekai" },
                  { label: "Fantasy", value: "fantasy" }
                ]
              },
              apiKey: {
                label: "Custom API Key",
                value: "abc-123",
                type: "Text"
              }
            }
          };
        ''';

        final service = LNReaderExtensionService(source);
        final prefs = service.getSourcePreferences();

        expect(prefs.length, 4);

        final switchPref = prefs.firstWhere((p) => p.key == 'enableRomance');
        expect(switchPref.switchPreferenceCompat, isNotNull);
        expect(
          switchPref.switchPreferenceCompat!.title,
          'Enable Romance Filter',
        );
        expect(switchPref.switchPreferenceCompat!.value, true);

        final selectPref = prefs.firstWhere((p) => p.key == 'theme');
        expect(selectPref.listPreference, isNotNull);
        expect(selectPref.listPreference!.title, 'Reader Theme');
        expect(selectPref.listPreference!.entries, [
          'Light Theme',
          'Dark Theme',
        ]);
        expect(selectPref.listPreference!.entryValues, ['light', 'dark']);
        expect(selectPref.listPreference!.valueIndex, 1);

        final checkPref = prefs.firstWhere((p) => p.key == 'tags');
        expect(checkPref.multiSelectListPreference, isNotNull);
        expect(checkPref.multiSelectListPreference!.title, 'Select Tags');
        expect(checkPref.multiSelectListPreference!.entries, [
          'Isekai',
          'Fantasy',
        ]);
        expect(checkPref.multiSelectListPreference!.values, ['isekai']);

        final textPref = prefs.firstWhere((p) => p.key == 'apiKey');
        expect(textPref.editTextPreference, isNotNull);
        expect(textPref.editTextPreference!.title, 'Custom API Key');
        expect(textPref.editTextPreference!.value, 'abc-123');

        service.dispose();
      },
    );

    test(
      'storage.get falls back to pluginSettings default if not overridden',
      () async {
        final source = Source()
          ..id = 333
          ..name = 'FallbackSource'
          ..sourceCodeLanguage = SourceCodeLanguage.lnreader
          ..sourceCode = '''
          const storage = require("@libs/storage").storage;
          exports.default = {
            pluginSettings: {
              serverUrl: {
                label: "Server URL",
                value: "https://fallback.domain.com",
                type: "Text"
              }
            },
            getServerUrl: () => storage.get("serverUrl")
          };
        ''';

        final service = LNReaderExtensionService(source);
        service.getHeaders(); // triggers _init
        final res = service.runtime
            .evaluate('extension.getServerUrl()')
            .stringResult;
        expect(res, 'https://fallback.domain.com');

        service.dispose();
      },
    );
  });
}

String jsonStringEscape(String s) {
  return '"${s.replaceAll(r'\', r'\\').replaceAll('"', r'\"').replaceAll('\n', r'\n')}"';
}
