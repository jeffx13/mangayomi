import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/more/about/licenses_screen.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:shiori/shiori.dart';

import '../../../support/test_app.dart';

void main() {
  // What a build puts among the licenses by itself: the root's NOTICES, in
  // entries of names, an empty line and a text.
  LicenseRegistry.addLicense(() async* {
    for (final entry in File(
      'NOTICES',
    ).readAsStringSync().split('\n${'-' * 80}\n')) {
      final names = entry.indexOf('\n\n');
      yield LicenseEntryWithLineBreaks(
        entry.substring(0, names).split('\n'),
        entry.substring(names + 2),
      );
    }
  });

  testWidgets('the app stands first, and each project shows its license', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(child: testApp(const LicensesScreen())),
    );
    await tester.pumpAndSettle();

    final rows = tester
        .widgetList<ShioriSettingRow>(find.byType(ShioriSettingRow))
        .map((row) => (row.title, row.subtitle));
    expect(rows.first, (appName, 'AGPL-3.0'));
    expect(rows.skip(1).map((row) => row.$1), contains('Mangatan'));

    await tester.tap(find.text(appName));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('GNU AFFERO GENERAL PUBLIC LICENSE'),
      findsOneWidget,
    );
  });
}
