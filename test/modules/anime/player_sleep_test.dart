import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/modules/anime/utils/player_sleep.dart';
import 'package:mangayomi/modules/anime/widgets/player_settings_sections.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

void main() {
  const step = Duration(seconds: 15);

  setUp(() => playerSleep.set(null));
  tearDownAll(() => playerSleep.set(null));

  test('counts the minutes down and ends once', () {
    playerSleep.set(2);
    expect(playerSleep.count(step), isFalse);
    expect(playerSleep.value, 2);
    for (var i = 0; i < 6; i++) {
      expect(playerSleep.count(step), isFalse);
    }
    expect(playerSleep.value, 1);
    expect(playerSleep.count(step), isTrue);
    expect(playerSleep.value, isNull);
    expect(playerSleep.count(step), isFalse);
  });

  test('the end of the episode is not counted in minutes', () {
    playerSleep.set(PlayerSleep.endOfEpisode);
    expect(playerSleep.count(const Duration(hours: 1)), isFalse);
    expect(playerSleep.value, PlayerSleep.endOfEpisode);
  });

  testWidgets('is picked from the list', (tester) async {
    var done = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        theme: buildShioriTheme(
          brightness: Brightness.light,
          colors: FlexColor.schemesList[2].light,
          tintSurfaces: false,
          blendLevel: 10,
          density: ShioriDensity.phone,
        ),
        home: Scaffold(body: SleepSectionWidget(onDone: () => done++)),
      ),
    );
    await tester.tap(find.text('30 min'));
    expect(playerSleep.value, 30);
    await tester.tap(find.text('End of episode'));
    expect(playerSleep.value, PlayerSleep.endOfEpisode);
    await tester.tap(find.text('Off'));
    expect(playerSleep.value, isNull);
    expect(done, 3);
  });
}
