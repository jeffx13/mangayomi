import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/modules/player/widgets/tv_player_settings_panel.dart';
import 'package:mangayomi/providers/player_decoder_state_provider.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

void main() {
  final seeks = <Duration>[];
  final slept = <Sleep?>[];

  Future<void> open(
    WidgetTester tester, {
    bool sound = false,
    List<(String, int)> marks = const [],
    int chapter = 0,
  }) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [hwdecModeStateProvider().overrideWith(_Auto.new)],
        child: MaterialApp(
          theme: buildShioriTheme(
            brightness: Brightness.dark,
            colors: FlexColor.schemesList[2].dark,
            tintSurfaces: false,
            blendLevel: 10,
            density: ShioriDensity.tv,
          ),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TvPlayerSettingsPanel(
              player: _Player(),
              speedListenable: ValueNotifier(1),
              onSetSpeed: (_) {},
              selectedShaderListenable: ValueNotifier(''),
              qualityOptions: () => [],
              subtitleOptions: () => [],
              audioOptions: () => [],
              headerFocusNode: focus,
              onExitLeft: () {},
              onClose: () {},
              mpvConfig: false,
              sound: sound,
              chapterMarks: ValueNotifier(marks),
              currentChapterMark: ValueNotifier(chapter),
              onSeek: seeks.add,
              sleepStops: () => [
                for (final (end, name) in const [
                  (SleepEnd.chapter, 'this chapter'),
                  (SleepEnd.file, 'the book'),
                ])
                  (
                    end: end,
                    name: name,
                    said: name,
                    place: null,
                    length: null,
                    left: null,
                  ),
              ],
              onSleep: slept.add,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('offers only what works here', (tester) async {
    await open(tester);

    expect(find.text('Chapters'), findsNothing);
    expect(find.text('Sleep timer'), findsOneWidget);
    expect(find.text('Shaders'), findsNothing);
    expect(find.text('Statistics'), findsNothing);

    await tester.tap(find.text('Hardware decoder'));
    await tester.pumpAndSettle();

    expect(find.text('Software (no hardware)'), findsOneWidget);
    expect(find.textContaining('VideoToolbox'), findsNothing);
  });

  testWidgets("the remote stands on the chapter playing, and back on the "
      "list's row", (tester) async {
    await open(
      tester,
      marks: const [('Harbor', 0), ('Open Sea', 75000), ('Ashore', 90000)],
      chapter: 1,
    );
    bool focused(String name) =>
        Focus.of(tester.element(find.text(name))).hasPrimaryFocus;
    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }

    await press(LogicalKeyboardKey.arrowDown);
    await press(LogicalKeyboardKey.arrowDown);
    expect(focused('Chapters'), isTrue);
    await press(LogicalKeyboardKey.select);
    expect(focused('Open Sea'), isTrue);
    await press(LogicalKeyboardKey.arrowDown);
    expect(focused('Ashore'), isTrue);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(focused('Chapters'), isTrue);
  });

  testWidgets('for a file of sound has no picture to set, and lists chapters '
      'and the sleep timer', (tester) async {
    await open(tester, sound: true, marks: const [('Harbor', 75000)]);

    for (final name in ['Subtitles', 'Hardware decoder', 'Quality']) {
      expect(find.text(name), findsNothing, reason: name);
    }
    await tester.tap(find.text('Chapters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Harbor'));
    expect(seeks, const [Duration(seconds: 75)]);

    await tester.tap(find.byType(IconButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sleep timer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End of chapter'));
    await tester.tap(find.text('End of file'));
    await tester.tap(find.text('30 min'));
    await tester.tap(find.text('Off'));
    expect(
      [for (final sleep in slept) (sleep?.end, sleep?.length?.inMinutes)],
      const [
        (SleepEnd.chapter, null),
        (SleepEnd.file, null),
        (null, 30),
        (null, null),
      ],
    );
  });
}

class _Auto extends HwdecModeState {
  @override
  String build({bool rawValue = false}) => 'auto';
}

class _Player extends Fake implements Player {}
