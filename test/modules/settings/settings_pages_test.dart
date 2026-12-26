// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/more/categories/widgets/default_category_row.dart';
import 'package:mangayomi/modules/settings/player/custom_button_screen.dart';
import 'package:mangayomi/modules/settings/setting_segments.dart';
import 'package:mangayomi/modules/settings/settings_index.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/db.dart' as app;
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shiori/shiori.dart';

import '../../support/shots.dart';
import '../../support/test_app.dart';

class _Options extends BookReaderOptionsNotifier {
  @override
  BookReaderOptions build() => BookReaderOptions();
}

void main() {
  final en = AppLocalizationsEn();
  final dir = Directory.systemTemp.createTempSync('settings_pages');

  setUpAll(() async {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
    PackageInfo.setMockInitialValues(
      appName: 'app',
      packageName: 'app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      await Isar.initializeIsarCore(download: true);
    } finally {
      HttpOverrides.global = overrides;
    }
    app.isar = await StorageProvider().initDB(dir.path);
    // Every switch that shows a row under it is on.
    app.isar.writeTxnSync(
      () => app.isar.categorys.putSync(
        Category(name: 'Later', forItemType: ItemType.manga),
      ),
    );
    app.isar.writeTxnSync(
      () => app.isar.settings.putSync(
        Settings()
          ..followSystemTheme = false
          ..autoLibraryUpdateInterval = 24
          ..deleteDownloadAfterReading = true
          ..downloadNewChapters = true
          ..allowConcurrentDownloads = true
          ..checkForExtensionUpdates = true
          ..doHEnabled = true
          ..appLockEnabled = true
          ..volumeKeysPaging = true
          ..splitWidePages = true
          ..dualPageRotateToFit = true
          ..landscapeZoom = true
          ..flashOnPageChange = true
          ..enableDiscordRpc = true,
      ),
    );
  });
  // Closing would wait on watchers opened under a test's clock.
  tearDownAll(() {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // The open database holds its file on Windows.
    }
  });
  tearDown(() => debugPlatformOverride = null);

  /// The row a result for each entry shows, asked as the results ask.
  final rows = <SettingsEntry, String?>{};

  /// The tab it is shown on.
  final tabs = <SettingsEntry, SettingsTab?>{};

  /// One round for the database to answer in; a read takes three.
  Future<void> round(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 10));
  }

  /// Opens [page] and waits until it [shows] what the test looks for; the test
  /// goes on to say what is missing if that never comes.
  Future<void> open(
    WidgetTester tester,
    Widget page, {
    required bool Function() shows,
    Size size = const Size(600, 6000),
  }) async {
    useScreen(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookReaderOptionsProvider.overrideWith(_Options.new),
          deviceReadsPicturesProvider.overrideWith((ref) => true),
        ],
        child: shotApp(
          Consumer(
            builder: (context, ref, _) {
              for (final entry in settingsEntries()) {
                final unmet = entry.needs
                    .where((n) => !n.met(ref, context))
                    .firstOrNull;
                rows[entry] = unmet?.row(en);
                tabs[entry] = unmet?.tab ?? entry.tab;
              }
              return page;
            },
          ),
        ),
      ),
    );
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    do {
      await round(tester);
    } while (!shows() && DateTime.now().isBefore(deadline));
  }

  /// Ends a test: a read cut off by it would never give its thread back. What
  /// is still being read shows nowhere, so it gets its rounds by number.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 40; i++) {
      await round(tester);
    }
  }

  Set<String> texts(WidgetTester tester) => {
    for (final text in tester.widgetList<Text>(find.byType(Text))) ?text.data,
  };

  /// The rows and groups search names on [tab] of [page] that it does not show.
  List<String> missing(
    WidgetTester tester,
    SettingsPage page,
    SettingsTab? tab,
  ) {
    final shown = texts(tester);
    // A group is a label, or a plain heading.
    final groups = {
      ...shown,
      for (final label in tester.widgetList<ShioriGroupLabel>(
        find.byType(ShioriGroupLabel),
      ))
        label.title,
    };
    final wanted = <String>[];
    for (final entry in rows.keys.toList()) {
      if (entry.page != page || tabs[entry] != tab) continue;
      if (entry.route != null || entry.whole) continue;
      final title = rows[entry] ?? entry.opener?.call(en) ?? entry.title(en);
      if (entry.isGroup && rows[entry] == null) {
        if (!groups.contains(title)) wanted.add('group $title');
        continue;
      }
      if (!shown.contains(title) && !groups.contains(title)) wanted.add(title);
      if (entry.group?.call(en) case final group?
          when rows[entry] == null && !groups.contains(group)) {
        wanted.add('group $group over $title');
      }
    }
    return wanted;
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.windows]) {
    for (final page in SettingsPage.values) {
      // The keys are listed, and searched, by their own page.
      if (page == SettingsPage.keyboard) continue;
      testWidgets('$platform: ${page.name} has the rows search names', (
        tester,
      ) async {
        debugPlatformOverride = platform;
        for (final tab in page.tabs.isEmpty ? [null] : page.tabs) {
          await open(
            tester,
            SettingsPageView(
              page,
              key: ValueKey(tab),
              target: SettingsTarget(tab: tab),
            ),
            shows: () => missing(tester, page, tab).isEmpty,
          );
          final wanted = missing(tester, page, tab);
          expect(wanted, isEmpty, reason: '${tab?.name}');
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
          rows.clear();
        }
        await close(tester);
      });
    }
  }

  testWidgets('default categories are offered in the person\'s order', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: DefaultCategoryRow(
            itemType: ItemType.manga,
            settings: Settings(),
            categories: [
              Category(id: 1, name: 'Made first', forItemType: ItemType.manga)
                ..pos = 1,
              Category(id: 2, name: 'Moved up', forItemType: ItemType.manga)
                ..pos = 0,
            ],
            title: 'Manga',
          ),
        ),
      ),
    );
    await tester.tap(find.text('Manga'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Moved up')).dy,
      lessThan(tester.getTopLeft(find.text('Made first')).dy),
    );
  });

  testWidgets('segments lay out in a menu, which measures its content', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: IntrinsicWidth(
            child: SettingSegments<int>(
              title: 'Outline',
              value: 0,
              values: const {0: 'None', 1: 'Thin'},
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Thin'), findsOneWidget);
  });

  testWidgets('leaving a changed custom button asks first', (tester) async {
    await open(
      tester,
      const CustomButtonScreen(),
      size: const Size(393, 852),
      shows: () => find.byType(FloatingActionButton).evaluate().isNotEmpty,
    );

    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'mp.command("x")');
    await tester.pump();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('mp.command("x")'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.discard));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    await close(tester);
  });

  testWidgets('the voice row asks for a language, then offers its voices', (
    tester,
  ) async {
    debugPlatformOverride = TargetPlatform.iOS;
    const tts = MethodChannel('flutter_tts');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      tts,
      (call) async => switch (call.method) {
        'getLanguages' => ['ja-JP', 'en-US', 'en-GB'],
        'getVoices' => <Object>[],
        _ => 1,
      },
    );
    addTearDown(() => messenger.setMockMethodCallHandler(tts, null));
    await open(
      tester,
      const SettingsPageView(
        SettingsPage.novelReader,
        target: SettingsTarget(tab: SettingsTab.readAloud),
      ),
      size: const Size(393, 852),
      shows: () => find.text(en.book_voice).evaluate().isNotEmpty,
    );
    await tester.tap(find.text(en.book_voice));
    await tester.pumpAndSettle();
    // One choice for each language, whatever its regions.
    expect(find.byType(ListTile).hitTestable(), findsWidgets);
    expect(find.textContaining('English'), findsOneWidget);
    expect(find.textContaining('日本語'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a result opens its tab, shows its row and flashes it', (
    tester,
  ) async {
    debugPlatformOverride = TargetPlatform.iOS;
    await open(
      tester,
      SettingsPageView(
        SettingsPage.mangaReader,
        target: SettingsTarget(
          tab: SettingsTab.pages,
          row: en.webtoon_side_padding,
        ),
      ),
      size: const Size(393, 700),
      shows: () => find.text(en.webtoon_side_padding).evaluate().isNotEmpty,
    );
    var flashed = false;
    final flash = find.byWidgetPredicate(
      (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_FlashPainter',
    );
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      flashed = flashed || flash.evaluate().isNotEmpty;
    }
    expect(find.text(en.webtoon_side_padding).hitTestable(), findsOneWidget);
    // Flashed once, then gone.
    expect(flashed, isTrue);
    expect(flash, findsNothing);
    await close(tester);
  });
}
