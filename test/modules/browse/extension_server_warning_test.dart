import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/widgets/extension_server_warning_banner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUpAll(() async {
    db = await openTestDb();
  });

  testWidgets('a computer is warned about the extension server only when '
      'there is a Mihon source', (tester) async {
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    void add(int id, SourceCodeLanguage language) => db.writeTxnSync(
      () => db.sources.putSync(
        Source(id: id, name: 'S$id', lang: 'en', itemType: ItemType.manga)
          ..sourceCodeLanguage = language,
      ),
    );

    add(1, SourceCodeLanguage.javascript);
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const Scaffold(body: ExtensionServerWarningBanner()),
          theme: testTheme(density: ShioriDensity.desktop),
        ),
      ),
    );
    await settle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ExtensionServerWarningBanner)),
    )!;
    expect(find.text(l10n.android_proxy_server_mihon), findsNothing);

    // Offered by a repository is enough.
    add(2, SourceCodeLanguage.mihon);
    await settle();
    expect(find.text(l10n.android_proxy_server_mihon), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await settle();
  }, timeout: const Timeout(Duration(minutes: 1)));
}
