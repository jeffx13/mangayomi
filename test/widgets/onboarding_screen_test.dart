import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/onboarding/onboarding_screen.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/services/local_books/local_folder_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../support/test_app.dart';

const _goodUrl = 'https://example.invalid/index.json';

/// Isar is not open here.
List<Override> _overrides([Locale? device]) => [
  for (final type in ItemType.values)
    extensionsRepoStateProvider(type).overrideWith(() => _StubRepoState()),
  // A repository that resolves, so the steps after adding one can be reached
  // without a network.
  getRepoInfosProvider(jsonUrl: _goodUrl).overrideWith(
    (ref) async => (
      repo: Repo(name: 'Test repo', jsonUrl: _goodUrl),
      kinds: {ItemType.manga, ItemType.anime},
    ),
  ),
  localFoldersStateProvider.overrideWith(_StubLocalFolders.new),
  hideItemsStateProvider.overrideWith(_StubHideItems.new),
  l10nLocaleStateProvider.overrideWith(() => _StubLocale(device)),
];

void main() {
  tearDown(() => debugIsTvOverride = null);

  Future<void> pump(
    WidgetTester tester, {
    Brightness? brightness,
    bool disableAnimations = false,
    double textScale = 1,
    // The flow opens on the language; most tests start past it, on the
    // libraries.
    bool pastLanguage = true,
    // Phone width, and tall, so a tap reaches every button of a step.
    Size size = const Size(400, 2400),
    // What a new install takes from the device, after the first frame.
    Locale? device,
  }) async {
    useScreen(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(device),
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(brightness: brightness ?? Brightness.dark),
          // Mounted from builder, not home, because that is how main.dart
          // mounts it: outside the Navigator, with no Overlay above it.
          home: const SizedBox.shrink(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: disableAnimations,
              textScaler: TextScaler.linear(textScale),
            ),
            child: const OnboardingScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    if (pastLanguage) {
      await tester.tap(find.widgetWithText(ShioriButton, 'Next'));
      await tester.pumpAndSettle();
    }
  }

  ShioriButton addButton(WidgetTester tester) => tester.widget<ShioriButton>(
    find.widgetWithText(ShioriButton, 'Add repository'),
  );

  /// Walks past the library step to the repository step.
  Future<void> toRepoStep(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(ShioriButton, 'Next'));
    await tester.pumpAndSettle();
  }

  // The system's back button reaches the screen only over a real router, as
  // main.dart mounts it.
  group('system back', () {
    Future<void> pumpRouted(WidgetTester tester) async {
      useScreen(tester, const Size(400, 2400));
      await tester.pumpWidget(
        ProviderScope(
          overrides: _overrides(),
          child: MaterialApp.router(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: GoRouter(
              routes: [
                GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
              ],
            ),
            builder: (context, child) => const OnboardingScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> systemBack(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    testWidgets('goes back a step instead of popping the router underneath', (
      tester,
    ) async {
      await pumpRouted(tester);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Tabiyomi'), findsOneWidget);

      await systemBack(tester);
      expect(find.text('Choose your language'), findsOneWidget);
    });

    // Skip is the way out of an unfinished first run.
    testWidgets('does nothing on the first step', (tester) async {
      await pumpRouted(tester);
      await systemBack(tester);
      expect(find.text('Choose your language'), findsOneWidget);
    });
  });

  testWidgets('offers a way out without adding anything', (tester) async {
    await pump(tester);
    // A first-run screen that can only be left by supplying a repository would
    // trap anyone who does not have one to hand.
    expect(find.widgetWithText(ShioriButton, 'Skip for now'), findsOneWidget);
  });

  testWidgets('cannot add an empty repository', (tester) async {
    await pump(tester);
    await toRepoStep(tester);
    expect(addButton(tester).onPressed, isNull);
  });

  testWidgets('cannot add something that is not a url', (tester) async {
    await pump(tester);
    await toRepoStep(tester);
    await tester.enterText(find.byType(TextField), 'not a url');
    await tester.pump();
    expect(addButton(tester).onPressed, isNull);
  });

  testWidgets('accepts an absolute url', (tester) async {
    await pump(tester);
    await toRepoStep(tester);
    await tester.enterText(
      find.byType(TextField),
      'https://example.invalid/index.json',
    );
    await tester.pump();
    expect(addButton(tester).onPressed, isNotNull);
  });

  group('the language', () {
    testWidgets('comes first, each language under its own name', (
      tester,
    ) async {
      await pump(tester, pastLanguage: false);
      expect(find.text('Choose your language'), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
      expect(find.text('Deutsch'), findsOneWidget);
    });

    testWidgets('a tap makes it the app\'s language', (tester) async {
      await pump(tester, pastLanguage: false);
      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();
      // The test's app has a fixed locale; the row the provider now holds is
      // the one ticked.
      expect(
        find.descendant(
          of: find.widgetWithText(ListTile, 'Français'),
          matching: find.byIcon(Symbols.check_rounded),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('shows the language in use, however far down it stands', (
    tester,
  ) async {
    await pump(tester, pastLanguage: false, device: const Locale('tr'));
    final list = tester.getRect(
      find
          .ancestor(
            of: find.text('Türkçe'),
            matching: find.byType(SingleChildScrollView),
          )
          .first,
    );
    final chosen = tester.getRect(find.text('Türkçe'));
    expect(chosen.top, greaterThan(list.top));
    expect(chosen.bottom, lessThan(list.bottom));
  });

  testWidgets('sideways, the way on stands beside the words, on the screen', (
    tester,
  ) async {
    await pump(tester, size: const Size(852, 393));
    final next = tester.getRect(find.widgetWithText(ShioriButton, 'Next'));
    expect(next.bottom, lessThan(393));
    expect(
      next.left,
      greaterThan(tester.getRect(find.text('Welcome to Tabiyomi')).right),
    );
  });

  group('the steps', () {
    testWidgets('opens by asking which libraries the user reads', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Welcome to Tabiyomi'), findsOneWidget);
      for (final label in ['Manga', 'Anime', 'Novel']) {
        expect(find.widgetWithText(FilterChip, label), findsOneWidget);
      }
    });

    testWidgets('asks for a source right after the libraries', (tester) async {
      await pump(tester);
      await toRepoStep(tester);
      expect(find.text('Add a source'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('keeps at least one library selected', (tester) async {
      await pump(tester);
      // Turning them all off would leave a bar with no library in it.
      for (final label in ['Manga', 'Anime', 'Novel']) {
        await tester.tap(find.widgetWithText(FilterChip, label));
        await tester.pump();
      }
      final selected = tester
          .widgetList<FilterChip>(find.byType(FilterChip))
          .where((chip) => chip.selected);
      expect(selected, isNotEmpty);
    });
  });

  group('choices do not resize', () {
    testWidgets('a chip is the same width selected and not', (tester) async {
      await pump(tester);
      final chip = find.widgetWithText(FilterChip, 'Anime');
      final before = tester.getSize(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      // A tick appearing on selection changed every chip's width and made the
      // row jump about as the user tapped through it.
      expect(tester.getSize(chip), before);
    });
  });

  group('edge cases', () {
    testWidgets('one address is added to every library it has sources for', (
      tester,
    ) async {
      _StubRepoState.saved.clear();
      await pump(tester);
      await toRepoStep(tester);
      // No library to pick: the address says what it has.
      expect(find.byType(FilterChip), findsNothing);
      await tester.enterText(find.byType(TextField), _goodUrl);
      await tester.pump();
      await tester.tap(find.widgetWithText(ShioriButton, 'Add repository'));
      await tester.pumpAndSettle();

      expect(_StubRepoState.saved.keys, [ItemType.manga, ItemType.anime]);
      expect(find.widgetWithText(ShioriButton, 'Continue'), findsOneWidget);
    });

    testWidgets('a repository a link adds meanwhile is shown', (tester) async {
      await pump(tester);
      await toRepoStep(tester);
      await ProviderScope.containerOf(tester.element(find.byType(TextField)))
          .read(extensionsRepoStateProvider(ItemType.novel).notifier)
          .set([Repo(name: 'Linked repo', jsonUrl: _goodUrl)]);
      await tester.pumpAndSettle();

      expect(find.textContaining('Linked repo'), findsOneWidget);
      expect(find.widgetWithText(ShioriButton, 'Continue'), findsOneWidget);
    });

    testWidgets('a failed repo says what to do, not what threw', (
      tester,
    ) async {
      await pump(tester);
      await toRepoStep(tester);
      await tester.enterText(find.byType(TextField), 'https://example.invalid');
      await tester.pump();
      await tester.tap(find.widgetWithText(ShioriButton, 'Add repository'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Exception'), findsNothing);
      expect(
        find.text(
          "Couldn't read that repository. Check the address and your "
          'connection.',
        ),
        findsOneWidget,
      );
    });
  });

  group('files you already have', () {
    testWidgets('are offered beside the repository, not under it', (
      tester,
    ) async {
      // The one thing the app can do with nothing installed and no connection.
      await pump(tester);
      await toRepoStep(tester);
      expect(find.widgetWithText(ShioriButton, 'Open files'), findsOneWidget);
      expect(find.widgetWithText(ShioriButton, 'Add a folder'), findsOneWidget);
    });

    testWidgets('are not offered before the source step', (tester) async {
      await pump(tester);
      expect(find.widgetWithText(ShioriButton, 'Add a folder'), findsNothing);
    });
  });

  group('restoring instead', () {
    testWidgets('is offered before the walk and where sources are added', (
      tester,
    ) async {
      // A backup carries repositories, library and settings, so it answers
      // every question here.
      await pump(tester);
      expect(
        find.widgetWithText(ShioriButton, 'Restore a backup'),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(ShioriButton, 'Next'));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(ShioriButton, 'Restore a backup'),
        findsOneWidget,
      );
    });
  });

  group('motion', () {
    Future<int> framesToChangeStep(
      WidgetTester tester, {
      required bool disableAnimations,
    }) async {
      await pump(tester, disableAnimations: disableAnimations);
      await tester.tap(find.widgetWithText(ShioriButton, 'Next'));
      final frames = await tester.pumpAndSettle();
      expect(find.text('Add a source'), findsOneWidget);
      return frames;
    }

    // Settling takes 5 frames animated and 3 without animations.
    testWidgets('a step change is animated', (tester) async {
      expect(
        await framesToChangeStep(tester, disableAnimations: false),
        greaterThanOrEqualTo(5),
      );
    });

    testWidgets('and is not when the platform asks for stillness', (
      tester,
    ) async {
      expect(
        await framesToChangeStep(tester, disableAnimations: true),
        lessThan(5),
      );
    });
  });

  group('floating widgets', () {
    testWidgets('the back arrow can show its tooltip', (tester) async {
      // It is built in MaterialApp.builder, outside the router's Navigator,
      // where a tooltip finds no Overlay.
      await pump(tester);
      await tester.tap(find.widgetWithText(ShioriButton, 'Next'));
      await tester.pumpAndSettle();
      final back = find.widgetWithIcon(IconButton, Symbols.arrow_back_rounded);
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: tester.getCenter(back));
      addTearDown(gesture.removePointer);
      await tester.pump();
      await gesture.moveTo(tester.getCenter(back));
      await tester.pump(const Duration(seconds: 2));
      expect(tester.takeException(), isNull);
    });
  });

  group('going back', () {
    testWidgets('the first step has nothing to go back to', (tester) async {
      await pump(tester, pastLanguage: false);
      expect(
        find.widgetWithIcon(IconButton, Symbols.arrow_back_rounded),
        findsNothing,
      );
    });

    testWidgets('walks back through the steps it walked forward', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.widgetWithText(ShioriButton, 'Next'));
      await tester.pumpAndSettle();
      expect(find.text('Add a source'), findsOneWidget);

      await tester.tap(
        find.widgetWithIcon(IconButton, Symbols.arrow_back_rounded),
      );
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Tabiyomi'), findsOneWidget);

      await tester.tap(
        find.widgetWithIcon(IconButton, Symbols.arrow_back_rounded),
      );
      await tester.pumpAndSettle();
      expect(find.text('Choose your language'), findsOneWidget);
      expect(
        find.widgetWithIcon(IconButton, Symbols.arrow_back_rounded),
        findsNothing,
      );
    });

    testWidgets('closes an open dialog before it leaves a step', (
      tester,
    ) async {
      await pump(tester);
      await toRepoStep(tester);
      showDialog<void>(
        context: tester.element(find.text('Add a source')),
        builder: (_) => const Dialog(child: Text('Asked')),
      );
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Asked'), findsNothing);
      expect(find.text('Add a source'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Add a source'), findsNothing);
    });
  });

  group('the step indicator', () {
    Iterable<double> dotWidths(WidgetTester tester) => tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .map((c) => (c.constraints?.maxWidth) ?? 0);

    testWidgets('shows one mark per step that will actually be asked', (
      tester,
    ) async {
      await pump(tester);
      expect(dotWidths(tester).length, 3);
    });

    testWidgets('marks the step you are on, and moves with you', (
      tester,
    ) async {
      await pump(tester, pastLanguage: false);
      expect(dotWidths(tester).first, greaterThan(dotWidths(tester).last));

      await tester.tap(find.widgetWithText(ShioriButton, 'Next'));
      await tester.pumpAndSettle();
      final widths = dotWidths(tester).toList();
      expect(widths[1], greaterThan(widths[0]));
    });
  });

  group('large text', () {
    testWidgets('the first step still fits at double size', (tester) async {
      // Wrap and a scroll view should cope, but nobody had tried it.
      await pump(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.widgetWithText(ShioriButton, 'Next'), findsOneWidget);
    });

    testWidgets('and so does the source step, which carries the most', (
      tester,
    ) async {
      await pump(tester, textScale: 2);
      await toRepoStep(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  group('contrast', () {
    for (final brightness in Brightness.values) {
      testWidgets('a selected chip reads against its fill on $brightness', (
        tester,
      ) async {
        await pump(tester, brightness: brightness);
        final c = tester.element(find.byType(FilterChip).first).shiori.color;
        final chip = tester.widget<FilterChip>(
          find.widgetWithText(FilterChip, 'Manga'),
        );
        // The theme's chosen ground, which its own label color reads on.
        expect(chip.selectedColor, isNull);
        expect(chip.labelStyle?.color, c.fg);
        expect(chip.labelStyle?.fontWeight, FontWeight.w700);
      });
    }
  });

  group('the app mark', () {
    Image logo(WidgetTester tester) =>
        tester.widget<Image>(find.byType(Image).first);

    String asset(WidgetTester tester) =>
        (logo(tester).image as AssetImage).assetName;

    testWidgets('is the silhouette, tinted white, on a dark theme', (
      tester,
    ) async {
      await pump(tester, brightness: Brightness.dark);
      expect(asset(tester), 'assets/app_icons/mark.png');
      expect(logo(tester).color, Colors.white);
    });

    testWidgets('is the same silhouette, tinted black, on a light theme', (
      tester,
    ) async {
      // The mark is a silhouette, so it vanishes into one background or the
      // other unless the tint is flipped with the theme.
      await pump(tester, brightness: Brightness.light);
      expect(asset(tester), 'assets/app_icons/mark.png');
      expect(logo(tester).color, Colors.black);
    });
  });

  group('on a TV', () {
    setUp(() {
      debugIsTvOverride = true;
      _StubHideItems.lastSet = null;
    });

    testWidgets('never asks which libraries, it is a television', (
      tester,
    ) async {
      // Nobody reads manga on a television, so the question has one answer and
      // is not worth a screen of d-pad presses. The flow opens on the source.
      await pump(tester);

      expect(find.byType(TvPill), findsNothing);
      expect(find.byType(FilterChip), findsNothing);
      expect(find.byType(TextField), findsOneWidget, reason: 'the repo step');
    });

    testWidgets('and hides the libraries it did not choose', (tester) async {
      // The step that writes that choice is the one being skipped, so it has
      // to be written anyway or manga and novel stay in the rail.
      await pump(tester);
      await tester.pumpAndSettle();

      final hidden = _StubHideItems.lastSet;
      expect(hidden, isNotNull, reason: 'the choice was written at all');
      expect(hidden, contains('/MangaLibrary'));
      expect(hidden, contains('/NovelLibrary'));
      expect(hidden, isNot(contains('/AnimeLibrary')));
    });

    testWidgets('files the repository under anime, the library it reads', (
      tester,
    ) async {
      // The library step is skipped here: filed under manga, nobody would see
      // it.
      _StubRepoState.saved.clear();
      await pump(tester);
      await tester.enterText(find.byType(TextField), _goodUrl);
      await tester.pump();
      await tester.tap(find.widgetWithText(ShioriButton, 'Add repository'));
      await tester.pumpAndSettle();

      expect(_StubRepoState.saved[ItemType.anime]!.single.jsonUrl, _goodUrl);
    });

    testWidgets('the url field takes focus, so OK opens the keyboard', (
      tester,
    ) async {
      await pump(tester);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofocus, isTrue);
    });

    testWidgets('says the repository can be added later instead', (
      tester,
    ) async {
      await pump(tester);
      // Typing a url on a remote is miserable; leaving now has to look like a
      // real option rather than a failure.
      expect(
        find.text('You can add one later in Settings, under Sources.'),
        findsOneWidget,
      );
      expect(find.widgetWithText(ShioriButton, 'Skip for now'), findsOneWidget);
    });

    testWidgets('the phone layout keeps chips and loses the hint', (
      tester,
    ) async {
      debugIsTvOverride = false;
      await pump(tester);
      expect(find.byType(FilterChip), findsNWidgets(ItemType.values.length));
      expect(find.byType(TvPill), findsNothing);
      await toRepoStep(tester);
      expect(
        find.text('You can add one later in Settings, under Sources.'),
        findsNothing,
      );
    });
  });
}

class _StubRepoState extends ExtensionsRepoState {
  /// What each library's list was last set to.
  static final saved = <ItemType, List<Repo>>{};

  @override
  List<Repo> build(ItemType itemType) => const [];

  // Without this the real one writes to Isar, throws, and the screen reports
  // the add as failed.
  @override
  Future<void> set(
    List<Repo> value, {
    bool refresh = true,
    bool found = false,
  }) async {
    saved[itemType] = value;
    state = value;
  }
}

class _StubLocalFolders extends LocalFoldersState {
  @override
  List<LocalFolder> build() => const [];

  @override
  void set(List<LocalFolder> value, {String? removing}) => state = value;
}

class _StubHideItems extends HideItemsState {
  /// What the screen wrote last: the provider is autoDispose, and would be
  /// built anew to be read.
  static List<String>? lastSet;

  @override
  List<String> build() => const ['/trackerLibrary'];

  @override
  void set(List<String> values) {
    lastSet = values;
    state = values;
  }
}

class _StubLocale extends L10nLocaleState {
  _StubLocale(this.device);
  final Locale? device;

  @override
  Locale build() => const Locale('en');

  @override
  void setLocale(Locale locale) => state = locale;

  @override
  void adoptDeviceLocaleIfUnset() {
    if (device case final locale?) state = locale;
  }
}
