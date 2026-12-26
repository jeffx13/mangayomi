import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/more/about/apk_download.dart';
import 'package:mangayomi/modules/more/about/providers/check_for_update.dart';
import 'package:mangayomi/modules/more/about/update_dialog.dart';
import 'package:mangayomi/modules/more/about/providers/release_notes.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';
import '../../support/test_paths.dart';

const _apk = UpdateAsset(
  'https://example.org/Tabiyomi-v0.7.0-android-arm64-v8a.apk',
  size: 55066029,
);

class _Paths extends PathProviderPlatform {
  _Paths(this.folder);
  final String folder;

  @override
  Future<String?> getExternalStoragePath() async => folder;
}

void main() {
  Future<void> pump(
    WidgetTester tester,
    String notes, {
    String version = '0.7.0',
    List<String>? androidAbis,
    List<UpdateAsset> assets = const [],
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: DownloadFileScreen(
              currentVersion: '0.6.0',
              androidAbis: androidAbis,
              updateAvailable: UpdateInfo(
                version: version,
                notes: notes,
                pageUrl: 'https://example.org',
                assets: assets,
                publishedAt: DateTime(2026, 10, 12),
              ),
            ),
          ),
          locale: locale,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  AppLocalizations l10n(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(DownloadFileScreen)))!;

  testWidgets('names the version installed and the new one', (tester) async {
    await pump(tester, '- Faster library\n\n**Full Changelog**: v0.6...v0.7');

    expect(find.byType(ShioriDialog), findsOneWidget);
    expect(find.text(l10n(tester).update_installed_version), findsOneWidget);
    expect(find.text('v0.6.0'), findsOneWidget);
    expect(find.text(l10n(tester).update_new_version), findsOneWidget);
    expect(find.text('v0.7.0'), findsOneWidget);
    expect(find.textContaining('Oct 12, 2026'), findsOneWidget);
    expect(find.text('Faster library', findRichText: true), findsOneWidget);
    // The link to the full changelog is dropped from the notes.
    expect(find.textContaining('Full Changelog'), findsNothing);
  });

  testWidgets('marks a pre-release', (tester) async {
    await pump(tester, '', version: '1.0.0-beta.1');
    expect(find.text(l10n(tester).update_pre_release), findsOneWidget);
  });

  testWidgets('a final version without notes, left to the browser', (
    tester,
  ) async {
    await pump(tester, '');
    expect(find.text(l10n(tester).update_pre_release), findsNothing);
    expect(find.text(l10n(tester).update_no_notes), findsOneWidget);
    expect(find.text(l10n(tester).update_hint_browser), findsOneWidget);
    expect(find.text(l10n(tester).open_in_browser), findsOneWidget);
    expect(find.text(l10n(tester).later), findsOneWidget);
  });

  testWidgets('says what an install costs and how it goes', (tester) async {
    await pump(tester, '', androidAbis: ['arm64-v8a'], assets: [_apk]);
    expect(find.text(l10n(tester).update_hint_install), findsOneWidget);
    expect(find.text(l10n(tester).download), findsOneWidget);
    expect(find.textContaining('· 55.1\u00A0MB'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('opens in $locale', (tester) async {
      await pump(tester, '* fix: a thing', locale: locale);
      expect(find.byType(ShioriDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (name, size) in [
    ('a phone', const Size(360, 640)),
    ('a phone on its side', const Size(640, 360)),
  ]) {
    testWidgets('fits $name', (tester) async {
      useScreen(tester, size);
      await pump(tester, List.filled(40, '- A change').join('\n'));
      expect(tester.takeException(), isNull);
    });
  }

  test('Later puts a version off for three days, not for good', () {
    final now = DateTime(2026, 10, 12);
    final settings = Settings()
      ..skippedAppVersion = '0.7.0'
      ..skippedAppVersionAt = now.millisecondsSinceEpoch;
    bool off(String version, int days) =>
        putOffLately(settings, version, now.add(Duration(days: days)));

    expect(off('0.7.0', 2), isTrue);
    expect(off('0.7.0', 3), isFalse);
    expect(off('0.8.0', 0), isFalse);
  });

  group('picks the APK', () {
    const armApk = UpdateAsset('https://x/M-android-armeabi-v7a.apk');
    const ipa = UpdateAsset('https://x/M-ios.ipa');

    test('for the first ABI the device supports', () {
      final apk = pickApk([ipa, armApk, _apk], ['arm64-v8a', 'armeabi-v7a']);
      expect(apk, _apk);
    });

    test('there is none in a release without any', () {
      expect(pickApk([ipa], ['arm64-v8a']), isNull);
    });
  });

  group('the download', () {
    late Directory folder;
    setUp(() async => folder = await Directory.systemTemp.createTemp('apk'));
    tearDown(() => folder.delete(recursive: true));

    test(
      'tells its size, then its percents, and saves no error page',
      () async {
        final file = File('${folder.path}/app.apk');
        Future<void> save(int status, List<(int, int)> told) =>
            http.runWithClient(
              () => ApkDownload().save(
                _apk.url,
                file,
                onProgress: (received, total) => told.add((received, total)),
              ),
              () => MockClient((_) async => http.Response('apk', status)),
            );

        final told = <(int, int)>[];
        await expectLater(save(404, told), throwsA(isA<HttpException>()));
        expect(told, isEmpty);
        expect(folder.listSync(), isEmpty);

        await save(200, told);
        expect(told, [(0, 3), (3, 3)]);
        expect(file.readAsStringSync(), 'apk');
      },
    );
  });

  testWidgets('Cancel before the download has begun downloads nothing', (
    tester,
  ) async {
    final paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(testFolder().path);
    const permissions = MethodChannel(
      'flutter.baseflow.com/permissions/methods',
    );
    final messenger = tester.binding.defaultBinaryMessenger;
    final granted = Completer<int>();
    messenger.setMockMethodCallHandler(permissions, (_) => granted.future);
    addTearDown(() {
      messenger.setMockMethodCallHandler(permissions, null);
      PathProviderPlatform.instance = paths;
    });

    final asked = <String>[];
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          ProviderScope(
            child: testApp(
              Builder(
                builder: (context) => TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const DownloadFileScreen(
                      currentVersion: '0.6.0',
                      androidAbis: ['arm64-v8a'],
                      updateAvailable: UpdateInfo(
                        version: '0.7.0',
                        notes: '',
                        pageUrl: 'https://example.org',
                        assets: [_apk],
                      ),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        final texts = l10n(tester);
        await tester.tap(find.text(texts.download));
        await tester.pump();
        await tester.tap(find.text(texts.cancel));
        await tester.pumpAndSettle();
        expect(find.byType(DownloadFileScreen), findsNothing);

        granted.complete(1);
        // Nothing shows when it is over, so the disk gets rounds by number.
        for (var i = 0; i < 20; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          await tester.pump();
        }
      },
      () => MockClient((request) async {
        asked.add(request.method);
        return http.Response('apk', 200);
      }),
    );
    expect(asked, isEmpty);
  });

  group('release notes', () {
    test('generated from pull requests are sorted for the reader', () {
      final sections = parseReleaseNotes('''
## What's Changed
* fix(reader): restore double-tap zoom by @a in https://github.com/x/y/pull/1
* feat(ui): add a speed selector by @b in https://github.com/x/y/pull/2
* chore: await dropped writes by @a in https://github.com/x/y/pull/3
* ci: run the tests by @a in https://github.com/x/y/pull/4
* Add a protected proxy by @c in https://github.com/x/y/pull/5
* Bump http by @bot in https://github.com/x/y/pull/6

## New Contributors
* @c made their first contribution in https://github.com/x/y/pull/5

**Full Changelog**: https://github.com/x/y/compare/a...b
''');

      expect(sections.map((section) => section.group), [
        ReleaseNotesGroup.features,
        ReleaseNotesGroup.fixes,
        ReleaseNotesGroup.other,
      ]);
      expect(sections.map((section) => section.notes.single.text), [
        '**UI**: Add a speed selector',
        '**Reader**: Restore double-tap zoom',
        'Add a protected proxy',
      ]);
    });

    test('written by hand keep their headings and order', () {
      final sections = parseReleaseNotes('''
## What's Changed

## Reader
* **Double page** (#1008):
  * Switches by [orientation](https://x.y).
Thanks to all.

## Player
- Faster `start`
''');

      expect(sections.map((section) => section.title), ['Reader', 'Player']);
      expect(sections.first.notes.map((note) => note.text), [
        '**Double page**:',
        'Switches by orientation.',
        'Thanks to all.',
      ]);
      expect(sections.first.notes[1].indent, 1);
      expect(sections.first.notes[2].isBullet, isFalse);
      expect(sections.last.notes.single.text, 'Faster start');
    });

    test('with only commits of no interest are empty', () {
      expect(parseReleaseNotes('* chore: tidy\n* ci: build'), isEmpty);
    });
  });
}
