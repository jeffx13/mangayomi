import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/cast_screen.dart';
import 'package:mangayomi/modules/cast/chromecast.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

class _Casting extends CastController {
  _Casting()
    : super(
        _Host(),
        connect: (device, {rejoin}) => Completer<ChromecastTarget>().future,
      );

  final picked = <int?>[];

  @override
  CastPhase get phase => CastPhase.casting;
  @override
  bool get loading => false;
  @override
  List<(String, String)> get subtitles => const [('English', 'en.srt')];
  @override
  void showTrack(int? index) => picked.add(index);
}

class _Host extends Fake implements CastHost {}

void main() {
  setUpAll(openTestDb);

  testWidgets('the remote offers the tracks a TV can show, and off', (
    tester,
  ) async {
    final cast = _Casting();
    addTearDown(cast.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: CastScreen(
              cast: cast,
              title: const Text('Title'),
              picture: const SizedBox(),
              skipSeconds: 10,
              onBack: () {},
              onDevices: () {},
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );

    await tester.tap(find.text('Subtitle'));
    await tester.pumpAndSettle();
    expect(find.text('Off'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    expect(cast.picked, [0]);
    expect(find.text('English'), findsNothing);
  });
}
