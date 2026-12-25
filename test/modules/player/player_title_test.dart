import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/player_title.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('the arrow follows the last word of a title in two lines, from '
      'either side', (tester) async {
    for (final (direction, words) in const [
      (TextDirection.ltr, 'aaaaa bbb'),
      (TextDirection.rtl, 'ששששש בבב'),
    ]) {
      // With the test's font, every letter is as wide as it is high.
      for (final width in const [200.0, 130.0]) {
        await tester.pumpWidget(
          testApp(
            Material(
              child: Directionality(
                textDirection: direction,
                child: Center(
                  child: SizedBox(
                    width: width,
                    child: PlayerTitle(
                      onTap: () {},
                      child: Text(
                        words,
                        maxLines: 2,
                        style: TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final line = tester.renderObject<RenderParagraph>(
          find.textContaining(words, findRichText: true),
        );
        final last = line.getBoxesForSelection(
          const TextSelection(baseOffset: 6, extentOffset: 9),
        );
        final word = last.last.toRect().shift(line.localToGlobal(Offset.zero));
        final arrow = tester.getRect(find.byType(Icon));
        expect(arrow.center.dy, closeTo(word.center.dy, 6), reason: '$width');
        expect(
          direction == TextDirection.ltr
              ? arrow.left - word.right
              : word.left - arrow.right,
          inInclusiveRange(-1, 8),
          reason: '$direction $width',
        );
      }
    }
  });
}
