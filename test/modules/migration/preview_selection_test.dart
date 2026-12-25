import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/migration/mass_migration_preview_screen.dart';
import 'package:mangayomi/modules/migration/models/mass_migration_models.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

void main() {
  setUpAll(openTestDb);

  testWidgets('a tap picks a title and a long press the titles up to it', (
    tester,
  ) async {
    final titles = [
      for (final (i, name) in ['One', 'Two', 'Three'].indexed)
        testManga(id: i + 1, name: name),
    ];
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          MassMigrationPreviewScreen(
            sourceGroup: MassMigrationSourceGroup(
              sourceName: 'Old',
              itemType: ItemType.manga,
              items: titles,
            ),
          ),
        ),
      ),
    );
    int picked() => tester
        .widgetList<ShioriListRow>(find.byType(ShioriListRow))
        .where((row) => row.selected)
        .length;
    expect(picked(), 3);

    await tester.tap(find.byTooltip('Deselect all'));
    await tester.pump();
    expect(picked(), 0);
    expect(
      tester.widget<ShioriButton>(find.byType(ShioriButton)).onPressed,
      isNull,
    );

    await tester.tap(find.text('One'));
    await tester.pump();
    expect(picked(), 1);
    await tester.longPress(find.text('Three'));
    await tester.pump();
    expect(picked(), 3);
  });

  testWidgets('long names do not cut off the chapter count', (tester) async {
    final title = testManga(
      id: 1,
      author:
          'An author with a name far too long to fit on one line of a phone',
    );
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          MassMigrationPreviewScreen(
            sourceGroup: MassMigrationSourceGroup(
              sourceName: 'Old',
              itemType: ItemType.manga,
              items: [title],
            ),
          ),
        ),
      ),
    );

    expect(find.text('0 chapters'), findsOneWidget);
    expect(
      tester.widget<ShioriListRow>(find.byType(ShioriListRow)).titleMaxLines,
      greaterThan(5),
    );
  });
}
