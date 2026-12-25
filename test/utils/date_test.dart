import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mangayomi/providers/date_format_state_provider.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

void main() {
  setUpAll(initializeDateFormatting);

  Future<String> written(
    WidgetTester tester, {
    required Locale device,
    required Locale app,
    String format = defaultDateFormat,
  }) async {
    tester.platformDispatcher.localeTestValue = device;
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    late String date;
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          relativeTimesTampsStateProvider.overrideWithBuild((_, _) => 0),
          dateFormatStateProvider.overrideWithBuild((_, _) => format),
        ],
        child: testApp(
          Consumer(
            builder: (context, ref, _) {
              date = dateFormat(
                '${DateTime(2026, 10, 6).millisecondsSinceEpoch}',
                ref: ref,
                context: context,
              );
              return const SizedBox();
            },
          ),
          locale: app,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return date;
  }

  testWidgets('a date is written as the language and the region do', (
    tester,
  ) async {
    const english = Locale('en');
    for (final (device, app, expected) in const [
      (Locale('en', 'US'), english, '10/6/2026'),
      (Locale('en', 'GB'), english, '06/10/2026'),
      (Locale('en', 'GB'), Locale('de'), '6.10.2026'),
      (Locale('fr', 'FR'), Locale('fr'), '06/10/2026'),
      (
        Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hans',
          countryCode: 'CN',
        ),
        Locale('zh'),
        '2026/10/6',
      ),
    ]) {
      expect(await written(tester, device: device, app: app), expected);
    }
  });

  testWidgets('a format that was picked stays', (tester) async {
    expect(
      await written(
        tester,
        device: const Locale('fr', 'FR'),
        app: const Locale('fr'),
        format: 'yyyy-MM-dd',
      ),
      '2026-10-06',
    );
  });
}
