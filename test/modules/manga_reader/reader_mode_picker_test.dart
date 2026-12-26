import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_mode_glyph.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_mode_picker.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';

Widget _host(Widget child) => ProviderScope(
  child: testApp(
    Scaffold(body: SingleChildScrollView(child: child)),
    theme: testTheme(brightness: Brightness.dark),
  ),
);

void main() {
  testWidgets('one tile per mode; a tap picks it', (tester) async {
    ReaderMode? picked;
    await tester.pumpWidget(
      _host(
        ReaderModePicker(
          mode: ReaderMode.rtl,
          defaultMode: ReaderMode.rtl,
          seriesName: 'Pluto',
          onChanged: (m) => picked = m,
          onUseDefault: () {},
          onSetDefault: () {},
        ),
      ),
    );
    expect(find.text('Reading mode for Pluto'), findsOneWidget);
    expect(find.byType(InkWell), findsNWidgets(ReaderMode.values.length));
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is ReaderModeGlyph && w.mode == ReaderMode.webtoon,
      ),
    );
    expect(picked, ReaderMode.webtoon);
  });

  testWidgets('large text gets wider tiles', (tester) async {
    useScreen(tester, const Size(400, 900));
    Future<int> columns(double textScale) async {
      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
            child: ReaderModePicker(
              mode: ReaderMode.rtl,
              defaultMode: ReaderMode.rtl,
              seriesName: 'Pluto',
              onChanged: (_) {},
              onUseDefault: () {},
              onSetDefault: () {},
            ),
          ),
        ),
      );
      final tiles = find.byType(InkWell);
      final top = tester.getTopLeft(tiles.first).dy;
      return tiles
          .evaluate()
          .where(
            (e) =>
                (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy ==
                top,
          )
          .length;
    }

    expect(await columns(1), 3);
    expect(await columns(2), 2);
  });

  testWidgets('says when the series follows the default', (tester) async {
    await tester.pumpWidget(
      _host(
        ReaderModePicker(
          mode: ReaderMode.ltr,
          defaultMode: ReaderMode.ltr,
          seriesName: 'Pluto',
          onChanged: (_) {},
          onUseDefault: () {},
          onSetDefault: () {},
        ),
      ),
    );
    expect(find.text('This is the default for manga'), findsOneWidget);
    expect(find.text('Set as default for manga'), findsNothing);
  });

  testWidgets('offers the default back, or this mode as its kind\'s default', (
    tester,
  ) async {
    var useDefault = false;
    var setDefault = false;
    await tester.pumpWidget(
      _host(
        ReaderModePicker(
          mode: ReaderMode.ltr,
          defaultMode: ReaderMode.webtoon,
          longStrip: true,
          seriesName: 'Pluto',
          onChanged: (_) {},
          onUseDefault: () => useDefault = true,
          onSetDefault: () => setDefault = true,
        ),
      ),
    );
    expect(find.text('Default for long strips: Webtoon'), findsOneWidget);
    await tester.tap(find.text('Use the default'));
    expect(useDefault, isTrue);
    await tester.tap(find.text('Set as default for long strips'));
    expect(setDefault, isTrue);
  });

  testWidgets('in a sheet, as tall as its tiles', (tester) async {
    useScreen(tester, const Size(400, 900));
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showShioriSheet<void>(
              context,
              builder: (_) => ReaderModePicker(
                mode: ReaderMode.rtl,
                defaultMode: ReaderMode.rtl,
                seriesName: 'Pluto',
                onChanged: (_) {},
                onUseDefault: () {},
                onSetDefault: () {},
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // It stretched to nine tenths of the screen.
    expect(
      tester.getSize(find.byType(ReaderModePicker)).height,
      lessThan(900 * 0.6),
    );
  });
}
