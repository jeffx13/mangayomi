import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/src/min_subsampling_image_view.dart';
import 'package:mangayomi/services/reader/decoded_image_budget.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';

import '../../support/pump_until.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';

Future<Uint8List> _png() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawColor(const Color(0xFF336699), BlendMode.src);
  final image = await recorder.endRecording().toImage(8, 12);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  setUp(openTestDb);

  testWidgets('a page that was left holds no decoded picture', (tester) async {
    final file = File('${useTestFolders().path}/001.png');
    file.writeAsBytesSync((await tester.runAsync(_png))!);
    final page = UChapDataPreload(
      null,
      null,
      null,
      true,
      0,
      null,
      0,
      localImagePath: file.path,
    );
    await tester.pumpWidget(
      ProviderScope(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MinSubsamplingImage(
            data: page,
            fit: BoxFit.contain,
            cropBorders: false,
            isHorizontal: true,
          ),
        ),
      ),
    );
    await pumpUntil(tester, () => page.decodedImage != null);
    final mine = page.decodedImage!.clone();
    addTearDown(mine.dispose);

    await tester.pumpWidget(const SizedBox());
    DecodedImageBudget.instance.clear();
    // Given back at the end of the next frame.
    PaintingBinding.instance.imageCache.clear();
    tester.binding.scheduleFrame();
    await tester.pump();

    final held = mine.debugGetOpenHandleStackTraces()!;
    expect(held, hasLength(1), reason: held.join('\n\n'));
  });
}
