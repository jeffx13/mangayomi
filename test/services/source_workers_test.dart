import 'dart:async';
import 'dart:io';

import 'package:flutter_qjs/quickjs/ffi.dart' show runtimeOpaques;
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/services/http/source_answers.dart';
import 'package:mangayomi/services/source_workers.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/log/log.dart';

import '../support/test_db.dart';

const _dartSource = r'''
import 'package:mangayomi/bridge_lib.dart';

class Test extends MProvider {
  Test({required this.source});
  MSource source;

  @override
  Future<MPages> getPopular(int page) async {
    List<MChapter> chapters = [];
    chapters.add(MChapter(name: "Chapter 1", url: "/c1"));
    MManga manga = MManga();
    manga.name = "Title $page";
    manga.link = "/t$page";
    manga.chapters = chapters;
    List<MManga> list = [];
    list.add(manga);
    return MPages(list, true);
  }
}

Test main(MSource source) {
  return Test(source: source);
}
''';

void main() {
  late HttpServer site;

  setUpAll(() async {
    await openTestDb();
    sourceWorkers.size = 4;
    site = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    site.listen((request) {
      final response = request.response;
      switch (request.uri.path) {
        case '/list':
          response.write('<a href="/one">One</a><a href="/two">Two</a>');
        case '/down':
          response.statusCode = 503;
        case '/check':
          response
            ..statusCode = 403
            ..headers.set('cf-mitigated', 'challenge');
      }
      response.close();
    });
    addTearDown(() => site.close(force: true));
    // Before the database goes, which the workers have open too.
    addTearDown(sourceWorkers.stop);
  });

  Source source(String body, {SourceCodeLanguage? language}) => Source()
    ..id = 1
    ..name = 'Demo'
    ..baseUrl = 'http://127.0.0.1:${site.port}'
    ..sourceCodeLanguage = language ?? SourceCodeLanguage.javascript
    ..sourceCode = language == null
        ? 'class DefaultExtension extends MProvider { $body }'
        : body;

  Future<MPages?> popular(Source source) =>
      sourceWorkers.getPopular(source: source, page: 1);

  String reads(String path) =>
      '''
    async getPopular(page) {
      const res = await new Client().get(this.source.baseUrl + '$path');
      if (res.statusCode !== 200) throw new Error('no list');
      const list = new Document(res.body).select('a')
          .map((a) => ({name: a.text, link: a.attr('href')}));
      return {list, hasNextPage: false};
    }''';

  test("a source works away from the app's own thread", () async {
    final answer = popular(source(reads('/list')));
    expect(runtimeOpaques, isEmpty);
    final pages = await answer;
    expect(
      [for (final m in pages!.list) (m.name, m.link)],
      [('One', '/one'), ('Two', '/two')],
    );
    expect(runtimeOpaques, isEmpty);
    // The app's own database is still open.
    expect(isar.settings.countSync(), 1);
  });

  test('a Dart source does too', () async {
    final pages = await popular(
      source(_dartSource, language: SourceCodeLanguage.dart),
    );
    final MManga manga = pages!.list.single;
    expect((manga.name, manga.chapters!.single.url), ('Title 1', '/c1'));
  });

  test('a chapter is decoded and cleaned there', () async {
    final html = await sourceWorkers.getHtmlContent(
      name: 'Name',
      url: '/c1',
      source: source('''
        async getHtmlContent(name, url) {
          return '<p class="t">' + name + ' ' + url + '</p><div>ad</div>';
        }
        async cleanHtmlContent(html) { return html.replace('<div>ad</div>', ''); }
      '''),
    );
    expect(html, '<p class="t">Name /c1</p>');
  });

  test('what it logs is heard', () async {
    final comments = await sourceWorkers.getDanmaku(
      url: '/ep1',
      source: source(
        "async getDanmaku(url) { return [{time: 1.5, text: url}, 'broken']; }",
      ),
    );
    expect([for (final d in comments) (d.time, d.text)], [(1.5, '/ep1')]);
    expect(
      Logger.logs.map((l) => l.$2),
      contains(contains('1 malformed danmaku entries')),
    );
  });

  test('a failure says why, with what the site answered', () async {
    Future<SourceFailure> failure(String body) async {
      try {
        await explainingSourceFailures(
          () => popular(source(body)),
          nothing: (pages) => pages!.list.isEmpty,
        );
      } on SourceFailure catch (e) {
        return e;
      }
      throw 'it answered';
    }

    final own = await failure(
      "async getPopular(page) { throw new Error('site changed'); }",
    );
    expect('$own', contains('site changed'));
    expect(own.problem, SourceProblem.extension);

    final down = await failure(reads('/down'));
    expect((down.problem, down.status), (SourceProblem.siteDown, 503));

    final log = SourceRequestLog(quiet: true);
    await expectLater(
      log.run(() => popular(source(reads('/check')))),
      throwsA(anything),
    );
    expect(log.check, endsWith('/check'));

    // One that makes an empty list of a check failed by it all the same.
    final swallowed = await failure('''
      async getPopular(page) {
        await new Client().get(this.source.baseUrl + '/check');
        return {list: [], hasNextPage: false};
      }''');
    expect(swallowed.problem, SourceProblem.browserCheck);
    expect(swallowed.check, endsWith('/check'));
  });

  test('one stuck in a loop is given up, and the others go on', () async {
    sourceWorkers.patience = const Duration(milliseconds: 700);
    addTearDown(() => sourceWorkers.patience = const Duration(minutes: 1));
    final stuck = popular(source('async getPopular(page) { while (true) {} }'));
    unawaited(expectLater(stuck, throwsA(isA<TimeoutException>())));
    // Enough for every worker to have one.
    final others = await Future.wait([
      for (var i = 0; i < 8; i++)
        popular(source(reads('/list'))).then((p) => p, onError: (_) => null),
    ]);
    await stuck.then((_) {}, onError: (_) {});
    expect(others.whereType<MPages>(), isNotEmpty);
    expect((await popular(source(reads('/list'))))!.list, hasLength(2));
  });
}
