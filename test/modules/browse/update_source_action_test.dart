import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/extension/widgets/update_extension.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUpAll(() async {
    db = await openTestDb();
  });

  testWidgets('a failed page offers a waiting update, and tries again with '
      'it in place', (tester) async {
    final source = Source(
      id: 1,
      name: 'Demo',
      lang: 'en',
      itemType: ItemType.manga,
      isAdded: true,
      version: '1.0.0',
      versionLast: '1.0.1',
    );
    db.writeTxnSync(() => db.sources.putSync(source));
    var retried = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fetchItemSourcesListProvider(
            id: 1,
            reFresh: true,
            itemType: ItemType.manga,
          ).overrideWith((ref) async {
            db.writeTxnSync(
              () => db.sources.putSync(source..version = '1.0.1'),
            );
          }),
        ],
        child: testApp(
          Scaffold(
            body: ErrorState(
              action: updateSourceAction(source, onUpdated: () => retried++),
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );

    await tester.tap(find.text('Update Demo'));
    await pumpUntil(tester, () => retried == 1);
    expect(updateSourceAction(source, onUpdated: () {}), isNull);
    await unmountAndClose(tester, db);
  });
}
