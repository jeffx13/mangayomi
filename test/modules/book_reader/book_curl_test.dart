// With SHOTS=<dir> each stage of a turn and a sheet of them are saved as PNGs.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_curl.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../../support/test_app.dart';

const phone = Size(393, 852);
final shots = Platform.environment['SHOTS'];

const _dickens =
    'Mr. Pickwick had been up since dawn, and the morning was one of those '
    'that make a man glad to be out of doors. The coaches rattled along the '
    'road to the inn, and by noon the travellers had reached Bath, where the '
    'waters were said to do a great deal of good to those who drank them. ';

ui.Image _page(int number, {bool dark = false}) {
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
  return recorder.endRecording().toImageSync(
    phone.width.toInt() * 2,
    phone.height.toInt() * 2,
  );
}

/// Reports at once, or once a provisional turn is kept, as the reader does.
class _WebView {
  _WebView(this.pages, int from) : shown = ValueNotifier(from);

  final List<ui.Image> pages;
  final ValueNotifier<int> shown;
  final key = GlobalKey<BookCurlState>();

  final unlaid = <int>{};
  bool fetching = false;

  final log = <String>[];

  BookCurlState get curl => key.currentState!;

  void report() => curl.moved(
    '${shown.value}',
    reflow: false,
    atStart: shown.value == 0,
    atEnd: shown.value == pages.length - 1,
  );

  Future<ui.Image?> capture() async => pages[shown.value].clone();

  Future<CurlLook> look(int step) async {
    final i = shown.value + step;
    if (i < 0 || i >= pages.length || unlaid.contains(i)) {
      return (image: null, none: true);
    }
    return (image: pages[i].clone(), none: false);
  }

  Future<CurlTurn> turn(bool forward, {required bool provisional}) async {
    if (fetching && provisional) {
      log.add('later');
      return CurlTurn.later;
    }
    final to = shown.value + (forward ? 1 : -1);
    if (to < 0 || to >= pages.length) return CurlTurn.none;
    shown.value = to;
    log.add('${forward ? 'on' : 'back'}${provisional ? '?' : ''}');
    if (!provisional) report();
    return CurlTurn.turned;
  }

  void settle(bool keep) {
    log.add(keep ? 'keep' : 'drop');
    if (keep) report();
  }

  Widget widget({bool dark = false}) => SizedBox.fromSize(
    size: phone,
    child: ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: ValueListenableBuilder(
              valueListenable: shown,
              builder: (_, n, _) => RawImage(image: pages[n], fit: BoxFit.fill),
            ),
          ),
          Positioned.fill(
            child: BookCurl(
              key: key,
              paper: dark ? const Color(0xFF121212) : const Color(0xFFFBF8F1),
              capture: capture,
              look: look,
              turn: turn,
              settle: settle,
              end: () => log.add('end'),
            ),
          ),
        ],
      ),
    ),
  );

  void send(
    String phase,
    Offset at, {
    bool forward = true,
    bool rtl = false,
    double v = 0,
  }) => curl.onMessage({
    'phase': phase,
    'x': at.dx,
    'y': at.dy,
    'forward': forward,
    'rtl': rtl,
    'v': v,
  });

  void drag(Offset from, Offset to, {bool forward = true, bool rtl = false}) {
    send('start', from, forward: forward, rtl: rtl);
    send('move', to);
  }

  void tap({bool forward = true}) =>
      curl.turnPage(forward: forward, rtl: false);
}

Future<void> _settle(WidgetTester tester, {int times = 30}) async {
  for (var i = 0; i < times; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 2)),
    );
    await tester.pump(const Duration(milliseconds: 32));
  }
}

Future<_WebView> _open(
  WidgetTester tester, {
  int from = 2,
  Set<int> unlaid = const {},
}) async {
  useScreen(tester, phone);
  final view = _WebView([for (var n = 1; n <= 5; n++) _page(n)], from)
    ..unlaid.addAll(unlaid);
  await tester.pumpWidget(MaterialApp(home: Align(child: view.widget())));
  view.report();
  await _settle(tester);
  return view;
}

bool _drawing(_WebView view) => find
    .descendant(of: find.byKey(view.key), matching: find.byType(CustomPaint))
    .evaluate()
    .isNotEmpty;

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

typedef Frame = ({
  String name,
  bool forward,
  Offset start,
  Offset to,
  bool dark,
  bool rtl,
  int page,
});

Frame _frame(
  String name,
  Offset start,
  Offset to, {
  bool forward = true,
  bool dark = false,
  bool rtl = false,
  int page = 2,
}) => (
  name: name,
  forward: forward,
  start: start,
  to: to,
  dark: dark,
  rtl: rtl,
  page: page,
);

final frames = [
  _frame('lift', const Offset(380, 600), const Offset(330, 590)),
  _frame('middle', const Offset(380, 430), const Offset(170, 430)),
  _frame('corner', const Offset(385, 820), const Offset(150, 640)),
  _frame(
    'back-first',
    const Offset(10, 500),
    const Offset(24, 500),
    forward: false,
  ),
  _frame(
    'back-early',
    const Offset(10, 500),
    const Offset(90, 500),
    forward: false,
  ),
  // The fold where the middle forward one's is.
  _frame(
    'back-middle',
    const Offset(10, 430),
    const Offset(215, 430),
    forward: false,
  ),
  _frame(
    'back-corner',
    const Offset(10, 820),
    const Offset(190, 640),
    forward: false,
  ),
  _frame('night', const Offset(380, 700), const Offset(160, 600), dark: true),
  _frame(
    'night-back',
    const Offset(10, 700),
    const Offset(190, 600),
    forward: false,
    dark: true,
  ),
  _frame(
    'rtl-back',
    const Offset(380, 430),
    const Offset(175, 430),
    forward: false,
    rtl: true,
  ),
  _frame('last-page', const Offset(380, 430), const Offset(80, 430), page: 4),
  _frame(
    'first-page',
    const Offset(10, 430),
    const Offset(310, 430),
    forward: false,
    page: 0,
  ),
];

void main() {
  setUp(() => debugPlatformOverride = TargetPlatform.iOS);
  tearDown(() => debugPlatformOverride = null);

  testWidgets('the curl draws from a drag\'s first move, turning nothing', (
    tester,
  ) async {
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
    const across = 6;
    final rows = (frames.length / across).ceil();
    useScreen(
      tester,
      Size(
        across * (phone.width + gap) + gap,
        rows * (phone.height + gap) + gap,
      ),
    );

    final views = [
      for (final f in frames)
        _WebView([for (var n = 1; n <= 5; n++) _page(n, dark: f.dark)], f.page),
    ];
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
              child: Wrap(
                children: [
                  for (final (i, f) in frames.indexed)
                    Padding(
                      padding: const EdgeInsets.all(gap / 2),
                      child: RepaintBoundary(
                        key: shotKeys[i],
                        child: views[i].widget(dark: f.dark),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    for (final view in views) {
      view.report();
    }
    await _settle(tester);

    for (final (i, f) in frames.indexed) {
      views[i].drag(f.start, f.to, forward: f.forward, rtl: f.rtl);
    }
    await tester.pump();
    for (final (i, f) in frames.indexed) {
      expect(views[i].curl.turning, isTrue, reason: f.name);
      expect(_drawing(views[i]), isTrue, reason: f.name);
      expect(views[i].log, isEmpty, reason: '${f.name}: nothing turned yet');
    }
    if (shots case final dir?) {
      for (final (i, f) in frames.indexed) {
        await _save(tester, shotKeys[i], '$dir/curl-${f.name}.png');
      }
      await _save(tester, sheet, '$dir/curl.png');
    }

    for (final (i, f) in frames.indexed) {
      views[i].send('end', f.to);
    }
    await _settle(tester);
    for (final (i, f) in frames.indexed) {
      final expected = switch (f.name) {
        'lift' || 'back-first' || 'back-early' || 'first-page' => <String>[],
        'last-page' => ['end'],
        _ => [f.forward ? 'on' : 'back'],
      };
      expect(views[i].curl.turning, isFalse, reason: f.name);
      expect(views[i].log, expected, reason: f.name);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('turning back goes by how far the finger moved, with a tick', (
    tester,
  ) async {
    var ticks = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') ticks++;
        return null;
      },
    );
    final view = await _open(tester);
    // Begun far across the page, moved little: not a turn.
    view
      ..drag(const Offset(275, 400), const Offset(295, 400), forward: false)
      ..send('end', const Offset(295, 400));
    await _settle(tester);
    expect(view.log, isEmpty);
    expect(ticks, 0);
    view.drag(const Offset(20, 400), const Offset(100, 400), forward: false);
    expect(ticks, 0);
    view.send('move', const Offset(170, 400));
    view.send('move', const Offset(180, 400));
    expect(ticks, 1, reason: 'once, where letting go starts to turn');
    view.send('end', const Offset(180, 400));
    await _settle(tester);
    expect(view.log, ['back']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('without a picture, a turn let go of is taken back', (
    tester,
  ) async {
    final view = await _open(tester, unlaid: {1});
    view.drag(const Offset(20, 400), const Offset(60, 400), forward: false);
    await _settle(tester);
    expect(view.log, ['back?'], reason: 'turned under the curl');
    view.send('end', const Offset(60, 400));
    await _settle(tester);
    expect(view.log, ['back?', 'on?', 'drop']);
    expect(view.shown.value, 2);
    view.log.clear();
    view.drag(const Offset(20, 400), const Offset(220, 400), forward: false);
    await _settle(tester);
    view.send('end', const Offset(220, 400));
    await _settle(tester);
    // The picture taken then is kept: nothing turns before the release.
    expect(view.log, ['back']);
    expect(view.shown.value, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a chapter still to be fetched turns only once let go', (
    tester,
  ) async {
    final view = await _open(tester, unlaid: {3});
    view.fetching = true;
    view.drag(const Offset(380, 400), const Offset(330, 400));
    await _settle(tester);
    view.send('end', const Offset(330, 400));
    await _settle(tester);
    // Asked, and told to wait: nothing turned.
    expect(view.log, ['later', 'keep']);
    expect(view.shown.value, 2);
    view.log.clear();
    view.drag(const Offset(380, 400), const Offset(100, 400));
    await _settle(tester);
    view.send('end', const Offset(100, 400));
    await _settle(tester);
    expect(view.log, ['later', 'keep', 'on']);
    expect(view.shown.value, 3);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('quick taps all turn, and a turn back needs no new picture', (
    tester,
  ) async {
    final view = await _open(tester, from: 0);
    view
      ..tap()
      ..tap()
      ..tap();
    await _settle(tester);
    expect(view.log, ['on', 'on', 'on']);
    expect(view.shown.value, 3);
    // The page just turned is the one before, pictured already.
    view.unlaid.add(2);
    view.log.clear();
    view
      ..drag(const Offset(20, 400), const Offset(220, 400), forward: false)
      ..send('end', const Offset(220, 400));
    await _settle(tester);
    expect(view.log, ['back']);
    expect(view.shown.value, 2);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
