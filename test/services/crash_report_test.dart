import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/services/http/rhttp/rhttp_client.dart';
import 'package:mangayomi/services/crash_report_issue.dart';
import 'package:mangayomi/services/crash_screen.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:path/path.dart' as p;

void main() {
  group('redaction', () {
    // The reason a report can be sent at all: it must not carry what the
    // reader was reading, or where on their disk they keep it.
    test('a url keeps its host and loses everything after it', () {
      expect(
        redact('Failed to load https://example.test/manga/one-piece/ch-1.jpg'),
        'Failed to load https://example.test/...',
      );
    });

    test(
      'a home directory becomes a tilde, taking the account name with it',
      () {
        expect(
          redact('FileSystemException: /Users/somebody/Tabiyomi/logs.txt'),
          contains('~/Tabiyomi/logs.txt'),
        );
        expect(
          redact(r'at C:\Users\somebody\AppData\file.dart'),
          isNot(contains('somebody')),
        );
      },
    );

    test('anything credential-shaped is removed, not just masked in part', () {
      final out = redact(
        '{cookie: cf_clearance=abc123, authorization: Bearer x}',
      );
      expect(out, isNot(contains('abc123')));
      expect(out, isNot(contains('Bearer')));
      expect(out, contains('<removed>'));
    });

    test('a bearer token, every cookie pair and url userinfo are removed', () {
      final out = redact(
        'Authorization: Bearer eyJabc.def.ghi\nCookie: sid=abc; cf_clearance=xyz\n'
        'https://user:pass@example.test/x',
      );
      expect(out, isNot(contains('eyJabc')));
      expect(out, isNot(contains('cf_clearance')));
      expect(out, isNot(contains('pass')));
      expect(out, contains('https://example.test/...'));
    });

    test('paths in app storage and on any drive go, titles with them', () {
      for (final path in [
        '/storage/emulated/0/Tabiyomi/downloads/Secret Title/1.cbz',
        '/var/mobile/Containers/Data/Application/ID/Documents/local/Secret Title.epub',
      ]) {
        final out = redact('FileSystemException: Cannot open $path');
        expect(out, isNot(contains('Secret')), reason: path);
      }
      expect(redact(r'D:\Users\somebody\x.epub'), isNot(contains('somebody')));
    });

    test('an ordinary message is left alone', () {
      expect(
        redact('RangeError: index out of range'),
        'RangeError: index out of range',
      );
    });
  });

  group('likely cause', () {
    test('names the ones worth naming', () {
      expect(
        LikelyCause.of('SocketException: Failed host lookup'),
        LikelyCause.network,
      );
      expect(
        LikelyCause.of(
          'IsarError: Cannot perform this operation from within an active transaction',
        ),
        LikelyCause.nestedWrite,
      );
      expect(
        LikelyCause.of('UnimplementedError: Sharing files not supported'),
        LikelyCause.unsupported,
      );
    });

    test('stays quiet rather than guessing at something it does not know', () {
      expect(LikelyCause.of('Something entirely novel went wrong'), isNull);
    });
  });

  group('the kept reports', () {
    late Directory directory;

    setUp(() async {
      directory = Directory.systemTemp.createTempSync('crash_reports');
      CrashReports.resetForTest();
      await CrashReports.init(directory);
    });

    tearDown(() {
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    });

    File file() => File(p.join(directory.path, 'crash_reports.json'));

    test('a recorded error survives a restart', () async {
      CrashReports.screen = '/mangaDetail';
      CrashReports.record(
        source: 'FlutterError',
        error: StateError('boom'),
        stack: StackTrace.fromString('#0 somewhere'),
      );

      await CrashReports.init(directory); // as if the app started again

      expect(CrashReports.reports, hasLength(1));
      expect(CrashReports.latest!.error, contains('boom'));
      expect(CrashReports.latest!.screen, '/mangaDetail');
    });

    test(
      'the file is capped rather than grown for the life of the install',
      () async {
        for (var i = 0; i < 30; i++) {
          CrashReports.record(source: 'test', error: 'error $i');
        }

        expect(CrashReports.reports, hasLength(10));
        expect(CrashReports.reports.first.error, 'error 20');
        final stored = jsonDecode(file().readAsStringSync()) as Map;
        expect(stored['reports'], hasLength(10));
      },
    );

    test('network failures make room for each other, not the app faults', () {
      CrashReports.record(source: 'test', error: StateError('boom'));
      for (var i = 0; i < 10; i++) {
        CrashReports.record(
          source: 'sync',
          error: 'SyncHostUnreachable: no route to host',
          screen: '/$i',
        );
      }

      expect(CrashReports.reports, hasLength(10));
      expect(CrashReports.reports.first.error, contains('boom'));
      expect(CrashReports.count.value, 1);
    });

    test('identical errors are folded into one useful entry', () {
      for (var i = 0; i < 3; i++) {
        CrashReports.record(
          source: 'FlutterError',
          error: 'Bad state: Failed to load https://example.test/image.jpg',
          screen: '/browse',
        );
      }

      expect(CrashReports.reports, hasLength(1));
      expect(CrashReports.latest!.occurrences, 3);
    });

    testWidgets('a burst of repeats is written once, shortly after', (
      tester,
    ) async {
      for (var i = 0; i < 3; i++) {
        CrashReports.record(source: 'test', error: 'same');
      }
      Map stored() => jsonDecode(file().readAsStringSync()) as Map;
      expect((stored()['reports'] as List).single['occurrences'], isNull);

      await tester.pump(const Duration(seconds: 3));

      expect((stored()['reports'] as List).single['occurrences'], 3);
    });

    test('the same generic message on different screens stays separate', () {
      CrashReports.record(
        source: 'FlutterError',
        error: 'Null check operator used on a null value',
        screen: '/library',
      );
      CrashReports.record(
        source: 'FlutterError',
        error: 'Null check operator used on a null value',
        screen: '/extensionServer',
      );

      expect(CrashReports.reports, hasLength(2));
    });

    test('a corrupt file loses the history rather than the launch', () async {
      file().writeAsStringSync('not json at all');

      await CrashReports.init(directory);

      expect(CrashReports.reports, isEmpty);
    });

    test('recording before storage is ready is not lost', () async {
      // The handlers are installed before the storage directory is resolved,
      // so a startup error arrives before init has anywhere to put it.
      CrashReports.resetForTest();
      final fresh = Directory.systemTemp.createTempSync('crash_early');
      addTearDown(() => fresh.deleteSync(recursive: true));

      CrashReports.record(source: 'startup', error: 'DB init failed');
      await CrashReports.init(fresh);

      expect(
        CrashReports.reports.map((e) => e.error),
        contains('DB init failed'),
      );
      expect(File(p.join(fresh.path, 'crash_reports.json')).existsSync(), true);
    });
  });

  group('an expected failure', () {
    setUp(CrashReports.resetForTest);
    tearDown(CrashReports.resetForTest);

    test('is recognised from what the app actually reports', () {
      expect(
        isExpectedFailure('Bad state: Failed to load https://manhwaz.com/...'),
        true,
      );
      expect(
        isExpectedFailure(
          'Bad state: Failed to load https://cdn.jsdelivr.net/...',
        ),
        true,
      );
      expect(
        isExpectedFailure("SocketException: Failed host lookup: 'x.test'"),
        true,
      );
      expect(
        isExpectedFailure('No such host is known (mangapill.comhttps)'),
        true,
      );
      expect(
        isExpectedFailure('Bad state: Failed to load data:image/gif;base64,x'),
        true,
      );
    });

    test(
      'source challenges and HTTP responses stay out of the app tracker',
      () {
        expect(isExpectedFailure('Cloudflare challenge did not pass'), true);
        expect(isExpectedFailure('Request failed\nstatusCode: 403'), true);
        expect(
          isExpectedFailure('Request failed\nHTTP status code = 500'),
          true,
        );
      },
    );

    test('the Rust http stack failing is the same network failure', () {
      // One layer below SocketException.
      expect(
        isExpectedFailure(
          RhttpException('Request failed', 'hyper::Error(Io)', Uri()),
        ),
        true,
      );
    });

    test('and what a failed download decodes to afterwards', () {
      // What arrived was an error page, not a picture.
      expect(isExpectedFailure('Exception: Could not decompress image.'), true);
      expect(isExpectedFailure('Exception: Invalid image data'), true);
    });

    test('an app bug is not one of them', () {
      expect(
        isExpectedFailure(
          "Runtime Error: Undefined property or method 'toList'",
        ),
        false,
      );
      expect(
        isExpectedFailure('Null check operator used on a null value'),
        false,
      );
      expect(
        isExpectedFailure('PanicException(Expect rustls-platform-verifier)'),
        false,
      );
    });

    test('is kept, but does not interrupt the reader', () async {
      final directory = Directory.systemTemp.createTempSync('expected');
      addTearDown(() => directory.deleteSync(recursive: true));
      await CrashReports.init(directory);

      CrashReports.record(
        source: 'FlutterError',
        error: 'Bad state: Failed to load https://example.test/...',
      );

      expect(CrashReports.reports, hasLength(1), reason: 'still recorded');
    });

    test(
      'an extension failure is kept without becoming an unseen app bug',
      () async {
        final directory = Directory.systemTemp.createTempSync('extension');
        addTearDown(() => directory.deleteSync(recursive: true));
        await CrashReports.init(directory);

        CrashReports.record(
          source: 'updateMangaDetail',
          error: 'FormatException: malformed source payload',
        );

        expect(CrashReports.reports, hasLength(1));
      },
    );
  });

  group('an extension failure', () {
    test('is told apart from an app bug', () {
      expect(
        isExtensionFailure(
          "Runtime Error: Undefined property or method 'toList' on bi<qOb, dynamic>.",
        ),
        true,
      );
      expect(
        isExtensionFailure(
          "Native error during bridged method call 'forEach' on List",
        ),
        true,
      );
    });

    test('a Mihon extension failing is one too', () {
      // The source's server failed; the extension names a missing field by its
      // JVM package.
      expect(
        isExtensionFailure(
          "Field 'largeImage' is required for type with serial name "
          "'eu.kanade.tachiyomi.extension.en.atsumaru.MangaDto', but it was "
          "missing at path: \$.mangaPage",
        ),
        true,
      );
    });

    test('and an LNReader plugin returning nothing usable', () {
      expect(
        isExtensionFailure(
          'Exception: The source returned a novel with no path, so it cannot '
          'be opened. This is the extension rather than Tabiyomi.',
        ),
        true,
      );
    });

    test('uses the recorder source when the exception text is generic', () {
      // Only the source tag tells that an extension gave the malformed value.
      expect(
        isExtensionFailure(
          'FormatException: Scheme not starting with alphabetic character',
          source: 'updateMangaDetail',
        ),
        true,
      );
    });

    test('recognises interpreter frames caught by a global handler', () {
      expect(
        isExtensionFailure(
          'Bad state: no element',
          source: 'FlutterError',
          stack: '#0 package:mangayomi/eval/javascript/service.dart:10',
        ),
        true,
      );
    });

    test('an app bug is not one', () {
      expect(
        isExtensionFailure('Null check operator used on a null value'),
        false,
      );
      expect(
        isExtensionFailure('PanicException(Expect rustls-platform-verifier)'),
        false,
      );
      expect(
        isExtensionFailure('Bad state: Failed to load https://a.test/...'),
        false,
      );
    });
  });

  test('the count follows what is recorded and cleared', () {
    CrashReports.resetForTest();
    CrashReports.record(source: 'FlutterError', error: 'first');
    expect(CrashReports.count.value, 1);
    CrashReports.clear();
    expect(CrashReports.count.value, 0);
  });

  group('a reportable failure', () {
    test('must be an app failure rather than network or extension noise', () {
      expect(
        isReportableFailure(
          CrashReport(
            time: DateTime.utc(2026),
            source: 'FlutterError',
            error: 'Null check operator used on a null value',
          ),
        ),
        true,
      );
      expect(
        isReportableFailure(
          CrashReport(
            time: DateTime.utc(2026),
            source: 'FlutterError',
            error: 'Bad state: Failed to load https://cdn.jsdelivr.net/...',
          ),
        ),
        false,
      );
      expect(
        isReportableFailure(
          CrashReport(
            time: DateTime.utc(2026),
            source: 'updateMangaDetail',
            error: 'FormatException: malformed source payload',
          ),
        ),
        false,
      );
    });

    test('extension context wins over a generic HTTP classification', () {
      final report = CrashReport(
        time: DateTime.utc(2026),
        source: 'updateMangaDetail',
        error: 'Source response failed\nstatusCode: 500',
      );

      expect(crashReportScope(report), CrashReportScope.extension);
    });
  });

  group('recent tracker regressions', () {
    final cases =
        <({int issue, String source, String error, CrashReportScope scope})>[
          (
            issue: 966,
            source: 'FlutterError',
            error:
                'IsarError: An async write transaction is already in progress',
            scope: CrashReportScope.app,
          ),
          (
            issue: 964,
            source: 'runZonedGuarded',
            error: 'Null check operator used on a null value',
            scope: CrashReportScope.app,
          ),
          (
            issue: 963,
            source: 'updateMangaDetail',
            error:
                'No such host is known (mangapill.comhttps)\nstatusCode: 500',
            scope: CrashReportScope.extension,
          ),
          (
            issue: 962,
            source: 'updateMangaDetail',
            error: "Runtime Error: Undefined property or method 'toList'",
            scope: CrashReportScope.extension,
          ),
          (
            issue: 961,
            source: 'updateMangaDetail',
            error: 'FormatException: Scheme not starting with alphabetic character',
            scope: CrashReportScope.extension,
          ),
          (
            issue: 960,
            source: 'FlutterError',
            error: 'Bad state: Failed to load https://raw.githubusercontent.com/...',
            scope: CrashReportScope.external,
          ),
          (
            issue: 953,
            source: 'FlutterError',
            error: 'Bad state: Failed to load data:image/gif;base64,x',
            scope: CrashReportScope.external,
          ),
          (
            issue: 935,
            source: 'updateMangaDetail',
            error: "Field 'largeImage' is required for type with serial name",
            scope: CrashReportScope.extension,
          ),
          (
            issue: 933,
            source: 'FlutterError',
            error: 'RhttpException: Connection error, uri=https://a.example',
            scope: CrashReportScope.external,
          ),
          (
            issue: 927,
            source: 'FlutterError',
            error: 'Exception: Could not decompress image.',
            scope: CrashReportScope.external,
          ),
        ];

    for (final sample in cases) {
      test('#${sample.issue} is ${sample.scope.name}', () {
        final report = CrashReport(
          time: DateTime.utc(2026),
          source: sample.source,
          error: sample.error,
        );

        expect(crashReportScope(report), sample.scope);
        expect(
          isReportableFailure(report),
          sample.scope == CrashReportScope.app,
        );
      });
    }
  });

  group('reporting the same fault twice', () {
    late Directory directory;

    setUp(() async {
      CrashReports.resetForTest();
      directory = Directory.systemTemp.createTempSync('reported');
      await CrashReports.init(directory);
    });

    tearDown(() {
      CrashReports.resetForTest();
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    });

    test('is refused once it has been sent', () {
      CrashReports.record(source: 'test', error: 'PanicException(boom)');
      final report = CrashReports.latest!;

      expect(CrashReports.wasReported(report), false);
      CrashReports.markReported(report);
      expect(CrashReports.wasReported(report), true);
    });

    test('matches the same fault across runs, ids and all', () {
      expect(
        fingerprintOf('Failed at offset 4821 in isolate 3'),
        fingerprintOf('Failed at offset 9902 in isolate 7'),
      );
      expect(
        fingerprintOf('Null check operator used on a null value'),
        isNot(fingerprintOf('Bad state: no element')),
      );
    });

    test('survives a restart, or the reader is asked again', () async {
      CrashReports.record(source: 'test', error: 'PanicException(boom)');
      CrashReports.markReported(CrashReports.latest!);

      CrashReports.resetForTest();
      await CrashReports.init(directory);

      expect(CrashReports.wasReported(CrashReports.latest!), true);
    });

    test(
      'an error raised while the file loads counts once, after it',
      () async {
        File(p.join(directory.path, 'crash_reports.json')).writeAsStringSync(
          '{"reports":[{"time":"2026-08-25T10:00:00.000","source":"test","error":"old"}]}',
        );
        CrashReports.resetForTest();

        final loading = CrashReports.init(directory);
        CrashReports.record(source: 'test', error: 'startup');
        await loading;

        expect(CrashReports.reports.map((r) => r.error), ['old', 'startup']);
        expect(CrashReports.latest!.occurrences, 1);
      },
    );
  });

  group('the issue link', () {
    final report = CrashReport(
      time: DateTime.utc(2026, 8, 22, 21, 35),
      source: 'PlatformDispatcher',
      error: 'RangeError: index 4 is outside a list of length 2',
      stack: '#0 somewhere\n#1 elsewhere',
      screen: '/browse',
    );

    test('opens the repository form with the fields already filled', () {
      final url = buildIssueUrl(report, appVersion: '0.8.8', device: 'Pixel 5');

      expect(url.host, 'github.com');
      expect(url.path, '/$appRepository/issues/new');
      expect(url.queryParameters['template'], 'report_issue.yml');
      expect(url.queryParameters['app-version'], '0.8.8');
      expect(url.queryParameters['device'], 'Pixel 5');
      expect(url.queryParameters['title'], contains('RangeError'));
      expect(url.queryParameters['title'], contains('/browse'));
    });

    test('says what happened and what the app thinks caused it', () {
      final url = buildIssueUrl(report, appVersion: '0.8.8', device: 'Pixel 5');

      expect(url.queryParameters['reproduce-steps'], contains('/browse'));
      expect(url.queryParameters['actual-behavior'], contains('RangeError'));
      expect(url.queryParameters['actual-behavior'], contains('Likely cause'));
      expect(url.queryParameters['other-details'], contains('#0 somewhere'));
    });

    test('is a link, so nothing is sent by building it', () {
      final url = buildIssueUrl(report, appVersion: '0.8.8', device: 'Pixel 5');
      expect(url.scheme, 'https');
      // Everything travels as query parameters on a page the reader lands on
      // and can read before submitting.
      expect(url.queryParameters.keys, contains('actual-behavior'));
    });

    test('refuses to build links for external and extension failures', () {
      final external = CrashReport(
        time: DateTime.utc(2026),
        source: 'FlutterError',
        error: 'Bad state: Failed to load https://cdn.example/...',
      );
      final extension = CrashReport(
        time: DateTime.utc(2026),
        source: 'updateMangaDetail',
        error: 'FormatException: malformed source payload',
      );

      expect(
        () => buildIssueUrl(external, appVersion: '1', device: 'x'),
        throwsArgumentError,
      );
      expect(
        () => buildIssueUrl(extension, appVersion: '1', device: 'x'),
        throwsArgumentError,
      );
    });

    test(
      'a long stack is truncated rather than silently dropped by GitHub',
      () {
        final huge = CrashReport(
          time: DateTime.utc(2026),
          source: 'test',
          error: 'boom',
          stack: List.filled(500, '#0 a very long frame indeed').join('\n'),
        );

        final url = buildIssueUrl(huge, appVersion: '1', device: 'x');

        expect(url.queryParameters['other-details']!.length, lessThan(2600));
        expect(url.queryParameters['other-details'], contains('truncated'));
      },
    );

    test('the complete encoded link stays within GitHub-safe bounds', () {
      final huge = CrashReport(
        time: DateTime.utc(2026),
        source: 'test',
        error: List.filled(500, 'failure with punctuation: []').join(' '),
        stack: List.filled(500, '#0 a very long frame indeed').join('\n'),
      );
      final logs = List.filled(
        500,
        '[time][source] another long diagnostic line',
      ).join('\n');

      final url = buildIssueUrl(
        huge,
        appVersion: '1',
        device: 'desktop',
        logs: logs,
      );

      expect(url.toString().length, lessThanOrEqualTo(6000));
      expect(url.queryParameters['actual-behavior'], contains('failure'));
    });
  });

  group('the screen a crash names', () {
    setUp(CrashReports.resetForTest);
    tearDown(CrashReports.resetForTest);

    String? screenOf(String? location) {
      CrashReports.resetForTest();
      recordCrashScreen(location);
      CrashReports.record(source: 'test', error: StateError('x'));
      return CrashReports.latest!.screen;
    }

    test('is the first path segment, without ids or queries', () {
      expect(screenOf('/mangaDetail/1234?x=1'), '/mangaDetail');
      expect(screenOf('/'), '/');
      expect(screenOf(null), isNull);
    });
  });
}
