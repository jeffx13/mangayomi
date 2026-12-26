import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/widgets/cover_theme.dart';
import 'package:mangayomi/providers/accent_from_covers_state_provider.dart';
import 'package:mangayomi/providers/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../support/pump_until.dart';
import '../support/test_db.dart';

Future<Uint8List> _cover(Color color) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(color, BlendMode.src);
  final image = await recorder.endRecording().toImage(30, 45);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

Manga _title(int id, Uint8List? cover) => Manga(
  id: id,
  source: 'MangaDex',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: null,
  lang: 'en',
  link: '/$id',
  name: 'Title $id',
  status: Status.ongoing,
  description: '',
  sourceId: null,
  customCoverImage: cover,
);

void main() {
  setUp(openTestDb);

  testWidgets('a title page is in its cover color, a gray one in the app’s', (
    tester,
  ) async {
    final (red, gray) = (await tester.runAsync(
      () async => (
        await _cover(const Color(0xFFC02020)),
        await _cover(const Color(0xFF808080)),
      ),
    ))!;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    late Color accent, app;
    Future<void> show(Manga manga) => tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: container.read(lightThemeProvider),
          home: Builder(
            builder: (context) {
              app = context.shiori.color.accent;
              return CoverTheme(
                manga: manga,
                child: Builder(
                  builder: (context) {
                    accent = context.shiori.color.accent;
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
    // The picture is decoded and read on the real clock.
    Future<void> until(bool Function() reached) async {
      for (var i = 0; i < 500 && !reached(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pumpAndSettle();
      }
      expect(reached(), isTrue);
    }

    await show(_title(1, null));
    expect(accent, app);

    await show(_title(2, red));
    await until(() => accent != app);
    expect(HSVColor.fromColor(accent).hue, closeTo(0, 15));

    await show(_title(3, gray));
    await until(() => accent == app);

    // Worked out before, so it is there with the page's first frame.
    await show(_title(2, red));
    await tester.pumpAndSettle();
    expect(accent, isNot(app));

    container.read(accentFromCoversStateProvider.notifier).set(false);
    await handOverQueue(tester);
    await tester.pumpAndSettle();
    expect(accent, app);
  });
}
