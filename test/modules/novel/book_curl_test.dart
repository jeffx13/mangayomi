// The page curl at the stages of a turn, forward and back, on phone-sized
// frames: each frame is a fake web view showing a page, with the curl over
// it driven by the page script's messages. Run alone it checks that the
// shader loads and the curl draws; with SHOTS=<dir> it saves each frame and
// a contact sheet.
//
//   SHOTS=shots flutter test test/modules/novel/book_curl_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/novel/book_reader/book_curl.dart';

const phone = Size(393, 852);
final shots = Platform.environment['SHOTS'];

/// A frame: a turn [forward] or back, taken hold of at [start] and dragged
/// to [to], on [dark] or light paper.
typedef Frame = ({
  String name,
  bool forward,
  Offset start,
  Offset to,
  bool dark,
});

const frames = <Frame>[
  (
    name: 'lift',
    forward: true,
    start: Offset(380, 600),
    to: Offset(330, 590),
    dark: false,
  ),
  (
    name: 'middle',
    forward: true,
    start: Offset(380, 430),
    to: Offset(170, 450),
    dark: false,
  ),
  (
    name: 'corner',
    forward: true,
    start: Offset(385, 820),
    to: Offset(150, 640),
    dark: false,
  ),
  (
    name: 'over',
    forward: true,
    start: Offset(380, 500),
    to: Offset(-80, 470),
    dark: false,
  ),
  (
    name: 'back-early',
    forward: false,
    start: Offset(10, 500),
    to: Offset(70, 500),
    dark: false,
  ),
  (
    name: 'back-late',
    forward: false,
    start: Offset(10, 500),
    to: Offset(290, 520),
    dark: false,
  ),
  (
    name: 'night',
    forward: true,
    start: Offset(380, 700),
    to: Offset(160, 600),
    dark: true,
  ),
];

const _dickens =
    'Mr. Pickwick had been up since dawn, and the morning was one of those '
    'that make a man glad to be out of doors. The coaches rattled along the '
    'road to the inn, and by noon the travellers had reached Bath, where the '
    'waters were said to do a great deal of good to those who drank them. ';

/// Page [number] of the book, as the web view would show it.
Future<ui.Image> _page(int number, {required bool dark}) async {
  final recorder = ui.PictureRecorder();
  // At twice the page's size, as the app captures it.
  final canvas = Canvas(recorder)..scale(2);
  final bg = dark ? const Color(0xFF121212) : const Color(0xFFFBF8F1);
  final fg = dark ? const Color(0xFFD8D4CC) : const Color(0xFF2B2622);
  canvas.drawRect(Offset.zero & phone, Paint()..color = bg);
  TextPainter(
      text: TextSpan(
        style: TextStyle(
          color: fg,
          fontFamily: 'Serif',
          fontSize: 19,
          height: 1.55,
        ),
        children: [
          TextSpan(
            text: 'Chapter $number\n\n',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          TextSpan(text: _dickens * 4),
        ],
      ),
      textDirection: TextDirection.ltr,
    )
    ..layout(maxWidth: phone.width - 48)
    ..paint(canvas, const Offset(24, 90));
  return recorder.endRecording().toImage(
    phone.width.toInt() * 2,
    phone.height.toInt() * 2,
  );
}

/// A web view that shows pages [pages], from [shown], and turns at once.
class _WebView {
  _WebView(this.pages, this.shown);
  final List<ui.Image> pages;
  final ValueNotifier<int> shown;

  Future<ui.Image?> capture() async => pages[shown.value];

  Future<bool> turn(bool forward) async {
    shown.value += forward ? 1 : -1;
    return true;
  }
}

Future<void> _settle(WidgetTester tester, {int times = 8}) async {
  for (var i = 0; i < times; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<void> _save(WidgetTester tester, Key key, String path) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1.5);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('the curl draws each stage of a turn', (tester) async {
    if (File(r'C:\Windows\Fonts\georgia.ttf').existsSync()) {
      final serif = FontLoader('Serif')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              File(r'C:\Windows\Fonts\georgia.ttf').readAsBytesSync(),
            ),
          ),
        );
      await tester.runAsync(serif.load);
    }
    const gap = 16.0;
    tester.view.physicalSize = Size(
      frames.length * (phone.width + gap) + gap,
      phone.height + 2 * gap,
    );
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final views = <_WebView>[];
    for (final f in frames) {
      final pages = await tester.runAsync(
        () =>
            Future.wait([for (var n = 1; n <= 3; n++) _page(n, dark: f.dark)]),
      );
      views.add(_WebView(pages!, ValueNotifier(1)));
    }
    final keys = List.generate(
      frames.length,
      (_) => GlobalKey<BookCurlState>(),
    );
    final shotKeys = [for (final f in frames) ValueKey('shot-${f.name}')];
    const sheet = ValueKey('sheet');
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: sheet,
          child: ColoredBox(
            color: const Color(0xFF8E8E93),
            child: Padding(
              padding: const EdgeInsets.all(gap / 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, f) in frames.indexed)
                    Padding(
                      padding: const EdgeInsets.all(gap / 2),
                      child: RepaintBoundary(
                        key: shotKeys[i],
                        child: SizedBox.fromSize(
                          size: phone,
                          child: ClipRect(
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: ValueListenableBuilder(
                                    valueListenable: views[i].shown,
                                    builder: (_, n, _) => RawImage(
                                      image: views[i].pages[n],
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                ),
                                Positioned.fill(
                                  child: BookCurl(
                                    key: keys[i],
                                    paper: f.dark
                                        ? const Color(0xFF121212)
                                        : const Color(0xFFFBF8F1),
                                    capture: views[i].capture,
                                    turn: views[i].turn,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    for (final (i, f) in frames.indexed) {
      keys[i].currentState!.onMessage({
        'phase': 'start',
        'x': f.start.dx,
        'y': f.start.dy,
        'forward': f.forward,
        'rtl': false,
      });
    }
    await _settle(tester);
    for (final (i, f) in frames.indexed) {
      keys[i].currentState!.onMessage({
        'phase': 'move',
        'x': f.to.dx,
        'y': f.to.dy,
      });
    }
    await _settle(tester, times: 3);
    // Each web view turned under its curl, which draws.
    for (final (i, f) in frames.indexed) {
      expect(views[i].shown.value, f.forward ? 2 : 0, reason: f.name);
      expect(keys[i].currentState!.turning, isTrue, reason: f.name);
      expect(
        find.descendant(
          of: find.byKey(keys[i]),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
        reason: '${f.name}: the shader loaded and the curl draws',
      );
    }
    if (shots case final dir?) {
      for (final (i, f) in frames.indexed) {
        await _save(tester, shotKeys[i], '$dir/curl-${f.name}.png');
      }
      await _save(tester, sheet, '$dir/curl.png');
    }
    // Let go: the turns that went far enough finish, the others go back.
    for (final (i, f) in frames.indexed) {
      keys[i].currentState!.onMessage({
        'phase': 'end',
        'x': f.to.dx,
        'y': f.to.dy,
        'v': 0,
      });
    }
    // A second swipe while the first turn settles is not that turn's: it
    // neither drags it nor, released short, undoes it.
    final middle = keys[frames.indexWhere((f) => f.name == 'middle')];
    for (final m in [
      {'phase': 'start', 'x': 380, 'y': 430, 'forward': true, 'rtl': false},
      {'phase': 'move', 'x': 372, 'y': 430},
      {'phase': 'end', 'x': 372, 'y': 430, 'v': 0},
    ]) {
      middle.currentState!.onMessage(m);
    }
    await _settle(tester, times: 30);
    for (final (i, f) in frames.indexed) {
      final went = switch (f.name) {
        'lift' || 'back-early' => false,
        _ => true,
      };
      expect(keys[i].currentState!.turning, isFalse, reason: f.name);
      expect(
        views[i].shown.value,
        went ? (f.forward ? 2 : 0) : 1,
        reason: '${f.name}: ${went ? 'turned' : 'back'}',
      );
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
