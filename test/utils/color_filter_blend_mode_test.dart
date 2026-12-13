import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/more/settings/reader/reader_screen.dart';

void main() {
  testWidgets('the default blend mode lays the colour over the page', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    expect(
      getColorFilterBlendMode(ColorFilterBlendMode.none, context),
      BlendMode.srcOver,
    );
  });
}
