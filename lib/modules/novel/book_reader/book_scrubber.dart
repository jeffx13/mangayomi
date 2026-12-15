import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/novel/book_reader/book_place.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:shiori/shiori.dart';

/// A slider over the whole book with each chapter marked: dragging shows
/// the chapter and progress there, and releasing goes there.
class BookScrubber extends StatefulWidget {
  const BookScrubber({
    super.key,
    required this.at,
    required this.ticks,
    required this.rtl,
    required this.colors,
    required this.onJump,
  });

  /// The position the page last reported.
  final Map<String, dynamic>? at;

  final List<BookTick> ticks;
  final bool rtl;
  final BookTheme colors;
  final ValueChanged<double> onJump;

  @override
  State<BookScrubber> createState() => _BookScrubberState();
}

class _BookScrubberState extends State<BookScrubber> {
  /// The thumb's position while held, until the page reports a new position.
  double? _held;

  @override
  void didUpdateWidget(BookScrubber old) {
    super.didUpdateWidget(old);
    if (!identical(old.at, widget.at)) _held = null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final f = _held ?? ((widget.at?['fraction'] as num?)?.toDouble() ?? 0);
    final label = (widget.at?['toc'] as Map?)?['label'] as String? ?? '';
    // The chapter the thumb is over, deepest first.
    final over = _held == null
        ? null
        : widget.ticks.lastWhereOrNull((t) => t.f <= f + 1e-6)?.label;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _held == null
              ? label
              : [
                  if (over != null && over.isNotEmpty) over,
                  '${(f * 100).floor()}%',
                ].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.shiori.text.meta.copyWith(
            color: colors.fg.withValues(alpha: 0.75),
          ),
        ),
        SizedBox(
          height: 40,
          child: CustomPaint(
            painter: _Ticks(
              widget.ticks,
              colors.fg.withValues(alpha: 0.35),
              widget.rtl,
            ),
            child: Directionality(
              textDirection: widget.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: Slider(
                value: f.clamp(0, 1),
                activeColor: colors.link,
                inactiveColor: colors.fg.withValues(alpha: 0.15),
                semanticFormatterCallback: (_) => [
                  if (label.isNotEmpty) label,
                  '${(f * 100).floor()}%',
                ].join(' · '),
                onChanged: (v) => setState(() => _held = v),
                onChangeEnd: (v) {
                  widget.onJump(v);
                  // A short move may not make the page report a position.
                  Future.delayed(const Duration(seconds: 1), () {
                    if (mounted) setState(() => _held = null);
                  });
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Where each chapter starts, along the scrubber.
class _Ticks extends CustomPainter {
  _Ticks(this.ticks, this.color, this.rtl);
  final List<BookTick> ticks;
  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    // The slider's track sits between 24 px of padding at each end.
    const pad = 24.0;
    final width = size.width - pad * 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    final mid = size.height / 2;
    // Closer than this, as a web novel's hundreds of chapters are, the marks
    // would merge into a bar: the parts' alone are drawn, or none.
    const apart = 3;
    var drawn = 0;
    for (final (depth, h) in const [(0, 7.0), (1, 4.0)]) {
      final marks = [
        for (final t in ticks)
          if (t.depth == depth && t.f > 0 && t.f < 1) t.f,
      ];
      if ((drawn += marks.length) * apart > width) return;
      for (final f in marks) {
        final x = pad + (rtl ? 1 - f : f) * width;
        canvas.drawLine(Offset(x, mid - h), Offset(x, mid + h), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Ticks old) => old.ticks != ticks || old.color != color;
}
