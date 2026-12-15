import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/screen_brightness.dart';
import 'package:material_ui/material_ui.dart';

class _Brightness extends ReaderScreenBrightnessState {
  @override
  int build() => -1;
}

void main() {
  testWidgets('the slider rests at the brightness of the system', (t) async {
    ScreenBrightness.debugSupported = true;
    addTearDown(() => ScreenBrightness.debugSupported = null);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.kodjodevf.mangayomi.screen_brightness'),
      (call) async => call.method == 'get' ? 0.15 : null,
    );
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          readerScreenBrightnessStateProvider.overrideWith(_Brightness.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Material(child: ReaderScreenBrightnessRow()),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(t.widget<Slider>(find.byType(Slider)).value, 15);
  });
}
