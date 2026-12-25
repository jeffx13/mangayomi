import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/widgets/whole_sentences.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

void main() {
  testWidgets('a text ends with a whole sentence, not in the middle of one', (
    tester,
  ) async {
    Future<String?> shown(String text) async {
      await tester.pumpWidget(
        testApp(
          Center(
            child: SizedBox(
              width: 300,
              child: WholeSentences(
                text,
                maxLines: 3,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
        ),
      );
      return tester.widget<Text>(find.byType(Text)).data;
    }

    expect(await shown('Short. Whole.'), 'Short. Whole.');
    final rest = 'word ' * 40;
    expect(await shown('Mr. Han leaves. $rest'), 'Mr. Han leaves.');
    expect(await shown('他走了。$rest'), '他走了。');
    // None fits: cut where the line ends, with an ellipsis.
    expect(await shown(rest), rest);
  });
}
