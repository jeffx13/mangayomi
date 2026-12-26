import 'package:intl/intl.dart' as intl;
import 'package:mangayomi/modules/manga_reader/words/page_words.dart';
import 'package:mangayomi/modules/manga_reader/words/picture_view.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class PageWordsScope extends InheritedWidget {
  const PageWordsScope({super.key, required this.words, required super.child});

  final PageWords words;

  @override
  bool updateShouldNotify(PageWordsScope old) => words != old.words;
}

/// A page's picture with what lies over it: the word looked up and the
/// translation. [view] says where a box of a size has the picture.
class PageMarks extends StatefulWidget {
  const PageMarks({
    super.key,
    required this.page,
    required this.view,
    required this.child,
  });

  final UChapDataPreload? page;
  final PictureView? Function(Size box) view;
  final Widget child;

  @override
  State<PageMarks> createState() => _PageMarksState();
}

class _PageMarksState extends State<PageMarks> implements PageSpot {
  PageWords? _words;

  @override
  UChapDataPreload get page => widget.page!;

  RenderBox? get _box {
    final box = context.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize ? box : null;
  }

  @override
  PictureView? get view => _box == null ? null : widget.view(_box!.size);

  @override
  Offset? toLocal(Offset global) {
    final box = _box;
    if (box == null) return null;
    final local = box.globalToLocal(global);
    return box.size.contains(local) ? local : null;
  }

  @override
  Offset toGlobal(Offset local) => _box!.localToGlobal(local);

  @override
  Rect? get frame {
    final box = Scrollable.maybeOf(context)?.context.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  @override
  bool get onScreen {
    final drawn = view?.drawn;
    if (!mounted || drawn == null) return false;
    return Rect.fromPoints(
      toGlobal(drawn.topLeft),
      toGlobal(drawn.bottomRight),
    ).overlaps(Offset.zero & MediaQuery.sizeOf(context));
  }

  // A view is painted as it comes onto the screen.
  void _painted() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _words?.seen(this);
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final words = context
        .dependOnInheritedWidgetOfExactType<PageWordsScope>()
        ?.words;
    if (words == _words) return;
    _words?.unregister(this);
    _words = widget.page == null ? null : words;
    _words?.register(this);
  }

  @override
  void dispose() {
    _words?.unregister(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = _words;
    if (words == null) return widget.child;
    final tokens = context.shiori;
    return CustomPaint(
      foregroundPainter: _Marks(
        words,
        page,
        widget.view,
        tokens.color.accent,
        tokens.text.row,
        _painted,
      ),
      child: widget.child,
    );
  }
}

class _Marks extends CustomPainter {
  _Marks(
    this.words,
    this.page,
    this.view,
    this.accent,
    this.style,
    this.painted,
  ) : super(repaint: words);

  final VoidCallback painted;

  final PageWords words;
  final UChapDataPreload page;
  final PictureView? Function(Size box) view;
  final Color accent;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    if (PageWords.translating) painted();
    final (:marks, :translated) = words.over(page);
    if (marks.isEmpty && translated.isEmpty) return;
    final place = view(size);
    if (place == null || place.drawn.isEmpty || place.region.isEmpty) return;
    canvas.save();
    place.onto(canvas);
    for (final bubble in translated) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          bubble.room,
          Radius.circular(bubble.room.shortestSide / 4),
        ),
        Paint()..color = bubble.ground,
      );
      final text = bubble.laidOut ??= _fitted(bubble);
      text.paint(
        canvas,
        bubble.room.center - Offset(text.width / 2, text.height / 2),
      );
    }
    final pixel = 1 / place.scale;
    for (final mark in marks) {
      final around = RRect.fromRectAndRadius(
        mark.inflate(2 * pixel),
        Radius.circular(ShioriShape.badge * pixel),
      );
      canvas
        ..drawRRect(
          around,
          Paint()..color = accent.withValues(alpha: Alphas.accentTint),
        )
        ..drawRRect(
          around,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5 * pixel
            ..color = accent,
        );
    }
    canvas.restore();
  }

  /// The translation in the largest letters that stand in the bubble's room.
  TextPainter _fitted(TranslatedBubble bubble) {
    final width = bubble.room.width * 0.94;
    final height = bubble.room.height * 0.96;
    final ink =
        ThemeData.estimateBrightnessForColor(bubble.ground) == Brightness.dark
        ? Colors
              .white // shiori: the page's own lettering, on its own ground
        : Colors.black; // shiori: as above
    final painter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: intl.Bidi.detectRtlDirectionality(bubble.text)
          ? TextDirection.rtl
          : TextDirection.ltr,
    );
    void lay(double size) {
      painter
        ..text = TextSpan(
          text: bubble.text,
          style: style.copyWith(color: ink, fontSize: size, height: 1.15),
        )
        ..layout(maxWidth: width);
    }

    var low = 1.0, high = height;
    for (var i = 0; i < 12; i++) {
      final size = (low + high) / 2;
      lay(size);
      // A word broken in two reads worse than a smaller one.
      if (painter.height <= height && painter.minIntrinsicWidth <= width) {
        low = size;
      } else {
        high = size;
      }
    }
    lay(low);
    return painter;
  }

  @override
  bool shouldRepaint(_Marks old) => true;
}
