import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/player_settings_sections.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_setting_widget.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

import '../support/pump_until.dart';
import '../support/shots.dart';
import '../support/test_app.dart';
import '../support/test_db.dart';

void main() {
  setUp(openTestDb);

  Future<void> pump(
    WidgetTester tester, {
    required bool useLibass,
    double width = 800,
  }) async {
    useScreen(tester, Size(width, 2400));
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: SingleChildScrollView(
              child: AppearanceSectionWidget(
                useLibass: useLibass,
                hasSubtitleTrack: true,
              ),
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
  }

  bool styleLocked(WidgetTester tester) => tester
      .widget<IgnorePointer>(
        find
            .ancestor(
              of: find.byType(SubtitleAppearanceWidget),
              matching: find.byType(IgnorePointer),
            )
            .first,
      )
      .ignoring;

  testWidgets('the style can only be changed while it is in use', (
    tester,
  ) async {
    await pump(tester, useLibass: true);
    expect(find.text('Use my subtitle style'), findsOneWidget);
    expect(styleLocked(tester), isTrue);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(styleLocked(tester), isFalse);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(styleLocked(tester), isTrue);

    // Lets the settings write queued by the switch finish.
    await handOverQueue(tester);
  });

  testWidgets('a ready-made color changes only the color being edited', (
    tester,
  ) async {
    await pump(tester, useLibass: false);
    await tester.tap(find.text('Background'));
    await tester.pump();
    await tester.tap(
      find.byWidgetPredicate((w) => w is Tooltip && w.message == 'Yellow'),
    );
    await tester.pump();
    await handOverQueue(tester);

    final kept = settingsRepository.current.playerSubtitleSettings!;
    expect(
      [
        kept.backgroundColorA,
        kept.backgroundColorR,
        kept.backgroundColorG,
        kept.backgroundColorB,
      ],
      [180, 255, 235, 59],
    );
    expect(
      [kept.textColorR, kept.textColorG, kept.textColorB],
      [255, 255, 255],
    );
  });

  testWidgets('every ready-made color fits beside a video on its side', (
    tester,
  ) async {
    await tester.runAsync(loadShotFonts);
    await pump(tester, useLibass: false, width: 299);
    final black = find.byWidgetPredicate(
      (w) => w is Tooltip && w.message == 'Black',
    );
    expect(tester.getSize(black).shortestSide, greaterThanOrEqualTo(44));
    expect(tester.getRect(black).right, lessThanOrEqualTo(299 - 16));
  });

  testWidgets('without libass there is no switch and the style stays open', (
    tester,
  ) async {
    await pump(tester, useLibass: false);
    expect(find.text('Use my subtitle style'), findsNothing);
    expect(styleLocked(tester), isFalse);
  });
}
