import 'dart:io';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:flutter_qjs/quickjs/ffi.dart' show runtimeOpaques;
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/javascript/service.dart';
import 'package:mangayomi/eval/source_deadline.dart';
import 'package:mangayomi/models/source.dart';

JsExtensionService _service([
  String code = 'class DefaultExtension extends MProvider {}',
]) {
  final source = Source()
    ..id = 1
    ..name = 'Dom'
    ..sourceCodeLanguage = SourceCodeLanguage.javascript
    ..sourceCode = code;
  final service = JsExtensionService(source);
  service.getHeaders();
  return service;
}

void main() {
  test('Element xpath, xpathFirst and hasAttr reach their handlers', () {
    final service = _service();
    final result = service.runtime.evaluate('''
      const el = new Document('<div><p class="a" id="x">hi</p><p>yo</p></div>').selectFirst('div');
      JSON.stringify([
        el.xpath('//p/text()'),
        el.xpath('//p/@id'),
        el.xpathFirst('//p/@class'),
        new Document('<p id="z">one</p>').xpath('//p/@id'),
        el.selectFirst('p').hasAttr('class'),
        el.selectFirst('p').hasAttr('nope'),
      ]);
    ''').stringResult;
    expect(result, '[["hi","yo"],["x"],"a",["z"],true,false]');
    service.dispose();
  });

  test('Element parent is the enclosing element', () {
    final service = _service();
    final result = service.runtime.evaluate('''
      const p = new Document('<div id="d"><p>hi</p></div>').selectFirst('p');
      p.parent.attr('id');
    ''').stringResult;
    expect(result, 'd');
    service.dispose();
  });

  test('dispose closes the engine and a later call starts a new one', () {
    final service = _service();
    final old = service.runtime;
    service.dispose();

    expect(old.evaluate('typeof extention').stringResult, 'undefined');
    service.getHeaders();
    expect(service.runtime.evaluate('typeof extention').stringResult, 'object');
    service.dispose();
  });

  test('a Document answers every call from one parse', () {
    final service = _service();
    final result = service.runtime.evaluate('''
      const doc = new Document('<html><body><p id="a" class="c">x</p><p>y</p></body></html>');
      JSON.stringify([
        doc.select('p').length,
        doc.selectFirst('#a').text,
        doc.getElementById('a').className,
        doc.getElementsByTagName('p').length,
        doc.body.text,
      ]);
    ''').stringResult;
    expect(result, '[2,"x","c",2,"xy"]');
    service.dispose();
  });

  test('getHtmlContent and cleanHtmlContent report a source that throws', () {
    final service = _service('''
      class DefaultExtension extends MProvider {
        async getHtmlContent(name, url) { throw new Error('site changed'); }
        async cleanHtmlContent(html) { throw new Error('site changed'); }
      }
    ''');
    expect(
      service.getHtmlContent('n', '/u'),
      throwsA(predicate((e) => e.toString().contains('site changed'))),
    );
    expect(
      service.cleanHtmlContent('<p>x</p>'),
      throwsA(predicate((e) => e.toString().contains('site changed'))),
    );
  });

  test('extractors accept the headers object a source passes', () async {
    final service = _service();
    final evaluated = await service.runtime.evaluateAsync('''
      jsonStringify(async () => {
        const out = [];
        for (const f of [
          () => sendVidExtractor('http://127.0.0.1:1/', {a: 'b'}, 'p'),
          () => yourUploadExtractor('http://127.0.0.1:1/', {a: 'b'}, 'n', 'p'),
          () => mp4UploadExtractor('http://127.0.0.1:1/', {a: 'b'}, 'p', 's'),
        ]) {
          try { await f(); out.push('ok'); } catch (e) { out.push(String(e)); }
        }
        return out;
      })
    ''');
    final result = await service.runtime.handlePromise(evaluated);
    expect(result.stringResult, isNot(contains('is not a subtype')));
    service.dispose();
  });

  test('console accepts undefined, several arguments and circular objects', () {
    final service = _service();
    final result = service.runtime.evaluate('''
      const c = {}; c.self = c;
      console.log(undefined, 'a', {b: 1}, c);
      console.info(null);
      console.debug('x');
      'ok'
    ''');
    expect(result.isError, isFalse, reason: result.stringResult);
    service.dispose();
  });

  test('getDanmaku skips entries that are not objects', () async {
    final service = _service('''
      class DefaultExtension extends MProvider {
        async getDanmaku(url) { return [null, {time: 1, text: 'hi'}, 3]; }
      }
    ''');
    expect((await service.getDanmaku('u')).map((d) => d.text), ['hi']);
    service.dispose();
  });

  test(
    'a repeated page stays and a video without originalUrl keeps its url',
    () async {
      final service = _service('''
      class DefaultExtension extends MProvider {
        async getPageList(url) { return ['a.jpg', 'blank.jpg', 'blank.jpg']; }
        async getVideoList(url) {
          return [{url: 'v.m3u8', quality: '1080p'}, {quality: 'none'}];
        }
      }
    ''');
      expect((await service.getPageList('u')).map((p) => p.url), [
        'a.jpg',
        'blank.jpg',
        'blank.jpg',
      ]);
      final videos = await service.getVideoList('u');
      expect(videos.map((v) => v.originalUrl), ['v.m3u8']);
      service.dispose();
    },
  );

  test('getFilterList reports a source that throws, by operation', () {
    final service = _service('''
      class DefaultExtension extends MProvider {
        getFilterList() { throw new Error('bad filters'); }
      }
    ''');
    expect(
      service.getFilterList,
      throwsA(
        predicate(
          (e) =>
              e.toString().contains('loading filters') &&
              e.toString().contains('bad filters') &&
              !e.toString().contains('getFilterList()'),
        ),
      ),
    );
    service.dispose();
  });

  test('the engine of a source has a limit that ends an endless loop', () {
    final service = _service();
    expect((service.runtime as QuickJsRuntime2).timeout, greaterThan(0));
    service.dispose();
  });

  test("a source's requests are heard by the call's deadline", () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) => request.response.close());
    final url = 'http://127.0.0.1:${server.port}/';
    final service = _service('''
      class DefaultExtension extends MProvider {
        async getHtmlContent(name, url) {
          const client = new Client({"useDartHttpClient": true});
          await client.get(url);
          await client.get(url);
          return 'ok';
        }
      }
    ''');
    var heard = 0;
    await hearingAnswers(() => heard++, () => service.getHtmlContent('n', url));
    expect(heard, 2);
    service.dispose();
    await server.close(force: true);
  });

  // Left running, the engine's timer wakes the app 50 times a second. The
  // framework fails a test that ends with a timer.
  testWidgets('a call that fails or never answers leaves no timer', (
    tester,
  ) async {
    final service = _service('''
      class DefaultExtension extends MProvider {
        async getHtmlContent(name, url) { throw new Error('site changed'); }
        async cleanHtmlContent(html) { return new Promise(() => {}); }
      }
    ''');
    final failed = expectLater(
      service.getHtmlContent('n', '/u'),
      throwsA(predicate((e) => e.toString().contains('site changed'))),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await failed;

    final silent = expectLater(
      service.cleanHtmlContent('<p>x</p>'),
      throwsA(predicate((e) => e.toString().contains('no answer'))),
    );
    await tester.pump(const Duration(minutes: 3));
    await silent;
    service.dispose();
  });

  // Each call makes an engine: kept, its handlers held the source's code too.
  testWidgets('closing the engine leaves nothing, and its late timer starts '
      'no other', (tester) async {
    final engines = runtimeOpaques.length;
    final handlers = JavascriptRuntime.channelFunctionsRegistered.length;
    final service = _service('''
      class DefaultExtension extends MProvider {
        async cleanHtmlContent(html) {
          setTimeout(() => {}, 1000);
          return html;
        }
      }
    ''');
    final cleaned = service.cleanHtmlContent('x');
    await tester.pump(const Duration(milliseconds: 100));
    expect(await cleaned, '"x"');
    service.dispose();
    await tester.pump(const Duration(seconds: 1));

    expect(runtimeOpaques, hasLength(engines));
    expect(JavascriptRuntime.channelFunctionsRegistered, hasLength(handlers));
  });
}
