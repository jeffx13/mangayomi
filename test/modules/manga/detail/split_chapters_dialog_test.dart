import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/modules/manga/detail/widgets/split_chapters_dialog.dart';

void main() {
  Future<bool?> choose(WidgetTester tester, Future<void> Function() act) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    bool? result = true;
    var done = false;
    showSplitChaptersDialog(context).then((value) {
      result = value;
      done = true;
    });
    await tester.pumpAndSettle();
    await act();
    await tester.pumpAndSettle();
    expect(done, isTrue);
    return result;
  }

  testWidgets('Split and Don\'t split answer yes and no', (tester) async {
    expect(
      await choose(
        tester,
        () => tester.tap(find.text('Split into chapters').last),
      ),
      isTrue,
    );
    expect(
      await choose(tester, () => tester.tap(find.text("Don't split"))),
      isFalse,
    );
  });

  testWidgets('Cancel and a tap outside back out', (tester) async {
    expect(await choose(tester, () => tester.tap(find.text('Cancel'))), isNull);
    expect(
      await choose(tester, () => tester.tapAt(const Offset(2, 2))),
      isNull,
    );
  });
}
