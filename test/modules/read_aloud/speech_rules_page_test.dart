import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/read_aloud/speech_rules.dart';
import 'package:mangayomi/modules/read_aloud/speech_rules_page.dart';

import '../../support/test_app.dart';

class _Options extends BookReaderOptionsNotifier {
  @override
  BookReaderOptions build() =>
      BookReaderOptions()
        ..speechRules = [const SpeechRule(find: 'Bob', replace: 'Robert')];

  @override
  void set(void Function(BookReaderOptions o) change) {
    final next = state.copy();
    change(next);
    state = next;
  }
}

void main() {
  testWidgets('a deleted rule can be undone, for a while', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bookReaderOptionsProvider.overrideWith(_Options.new)],
        child: testApp(const SpeechRulesPage()),
      ),
    );
    Future<void> delete() async {
      await tester.drag(find.text('Bob'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text('Bob'), findsOne);
      await tester.tap(find.byTooltip('Remove'));
      await tester.pumpAndSettle();
    }

    await delete();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Bob'), findsOne);

    await delete();
    expect(find.text('Rule deleted'), findsOne);
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    expect(find.text('Rule deleted'), findsNothing);
  });
}
