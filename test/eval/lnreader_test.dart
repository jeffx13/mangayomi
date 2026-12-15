import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/lnreader/js_cheerio.dart';
import 'package:mangayomi/eval/lnreader/js_htmlparser.dart';
import 'package:mangayomi/eval/lnreader/service.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/models/source.dart';

void main() {
  group('LNReader JsCheerio Optimizations', () {
    test('ElementCollection length is a property', () {
      final runtime = getJavascriptRuntime();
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
      final runtime = getJavascriptRuntime();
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
      final runtime = getJavascriptRuntime();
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
        final runtime = getJavascriptRuntime();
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
      final runtime = getJavascriptRuntime();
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
      final runtime = getJavascriptRuntime();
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
      final runtime = getJavascriptRuntime();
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
      final runtime = getJavascriptRuntime();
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
      final runtime = getJavascriptRuntime();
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

    test('ElementCollection batch find, text, and eq work properly', () async {
      final runtime = getJavascriptRuntime();
      final cheerio = JsCheerio(runtime)..init();

      const html = '''
        <div class="chapters">
          <a class="chap" href="/c1">Chapter 1</a>
          <a class="chap" href="/c2">Chapter 2</a>
          <a class="chap" href="/c3">Chapter 3</a>
        </div>
      ''';

      runtime.evaluate('''
        const \$ = load(${jsonStringEscape(html)});
        const links = \$(".chap");
        const joinedText = links.text();
        const firstText = links.eq(0).text();
        const lastText = links.eq(-1).text();
        const secondText = links.eq(1).text();
      ''');

      final joinedText = runtime.evaluate('joinedText').stringResult;
      expect(joinedText, contains('Chapter 1'));
      expect(joinedText, contains('Chapter 2'));
      expect(joinedText, contains('Chapter 3'));

      final firstText = runtime.evaluate('firstText').stringResult;
      expect(firstText.trim(), 'Chapter 1');

      final secondText = runtime.evaluate('secondText').stringResult;
      expect(secondText.trim(), 'Chapter 2');

      final lastText = runtime.evaluate('lastText').stringResult;
      expect(lastText.trim(), 'Chapter 3');

      cheerio.dispose();
      try {
        runtime.dispose();
      } catch (_) {}
    });

    test('ElementCollection each can break early on returning false', () async {
      final runtime = getJavascriptRuntime();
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
