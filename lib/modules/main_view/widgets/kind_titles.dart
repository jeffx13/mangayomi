import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_pager.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:shiori/shiori.dart';

/// The kinds as a tab's title, following the finger over a [KindPager].
class KindTitles extends StatelessWidget {
  const KindTitles({
    super.key,
    required this.kinds,
    required this.selected,
    required this.onSelected,
    this.position,
    this.count,
    this.waiting = const {},
  });

  final List<ItemType> kinds;
  final ItemType selected;
  final ValueChanged<ItemType> onSelected;

  /// Where the pages under it stand; null where they don't turn.
  final KindPagerPosition? position;

  /// How many titles the kind shown has, small after its word.
  final String? count;

  /// How much waits in a kind that isn't shown, told by a dot at its word.
  final Map<ItemType, int> waiting;

  static const _gap = ShioriSpace.s12;

  /// Words get this much smaller before the line has to be scrolled.
  static const _least = 0.82;

  @override
  Widget build(BuildContext context) {
    final names = [for (final kind in kinds) kind.localized(context.l10n)];
    final at = kinds.indexOf(selected);
    final position = this.position;
    double shareOf(int i) => position?.shareOf(kinds[i]) ?? (i == at ? 1 : 0);
    final style = context.shiori.text.seriesTitle;
    final scaler = MediaQuery.textScalerOf(context);
    final full = _widths(context, names, style, scaler);
    final small = context.shiori.text.meta.copyWith(
      color: context.shiori.color.fgMuted,
    );
    final countWidth = count == null
        ? 0.0
        : TextPainter.computeWidth(
                text: TextSpan(text: count, style: small),
                textDirection: Directionality.of(context),
                textScaler: scaler,
              ) +
              ShioriSpace.s4;

    return LayoutBuilder(
      builder: (context, box) {
        // As beside the three buttons most tabs have, or the words would
        // change their size from tab to tab.
        final room = math.min(
          box.maxWidth,
          MediaQuery.sizeOf(context).width -
              3 * kMinInteractiveDimension -
              2 * NavigationToolbar.kMiddleSpacing,
        );
        final gaps = _gap * (names.length - 1);
        final words = full.fold(countWidth, (a, b) => a + b) - gaps;
        // A word is laid out whole points wide, so each may round up.
        final fit = words + gaps <= room
            ? 1.0
            : ((room - gaps - names.length - 1) / words).clamp(_least, 1.0);
        final smaller = fit == 1
            ? scaler
            : TextScaler.linear(
                scaler.scale(style.fontSize!) / style.fontSize! * fit,
              );
        final widths = _widths(context, names, style, smaller);
        if (at >= 0) widths[at] += countWidth * fit;
        final line = ListenableBuilder(
          listenable: position ?? kAlwaysDismissedAnimation,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, name) in names.indexed)
                _word(
                  context,
                  name,
                  // A single kind is the page's title, not a choice.
                  onTap: i == at ? null : () => onSelected(kinds[i]),
                  selected: i == at,
                  strength: shareOf(i),
                  style: style,
                  scaler: smaller,
                  count: i == at && count != null
                      ? Text(count!, textScaler: smaller, style: small)
                      : null,
                  waiting: i == at ? 0 : waiting[kinds[i]] ?? 0,
                  gap: i == names.length - 1 ? 0 : _gap,
                ),
            ],
          ),
        );
        return widths.fold(0.0, (a, b) => a + b) <= box.maxWidth
            ? line
            : _KeptInSight(
                position: position,
                shareOf: shareOf,
                widths: widths,
                child: line,
              );
      },
    );
  }

  List<double> _widths(
    BuildContext context,
    List<String> names,
    TextStyle style,
    TextScaler scaler,
  ) => [
    for (final (i, name) in names.indexed)
      TextPainter.computeWidth(
            text: TextSpan(text: name, style: style),
            textDirection: Directionality.of(context),
            textScaler: scaler,
          ) +
          (i == names.length - 1 ? 0 : _gap),
  ];

  Widget _word(
    BuildContext context,
    String name, {
    required VoidCallback? onTap,
    required bool selected,
    required double strength,
    required TextStyle style,
    required TextScaler scaler,
    required Widget? count,
    required int waiting,
    required double gap,
  }) => Semantics(
    header: selected,
    selected: selected,
    button: onTap != null,
    value: waiting > 0 ? '$waiting' : null,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ShioriShape.cover),
      // A box behind a title would touch its letters; the words themselves
      // answer a tap.
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: gap),
          child: Center(
            widthFactor: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: ShioriSpace.s4,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      softWrap: false,
                      textScaler: scaler,
                      style: style.copyWith(
                        color: Color.lerp(
                          Theme.of(context).colorScheme.outline,
                          context.shiori.color.fg,
                          strength,
                        ),
                      ),
                    ),
                    if (waiting > 0)
                      PositionedDirectional(
                        top: ShioriSpace.s4,
                        end: -ShioriSpace.s8,
                        child: Badge(
                          backgroundColor:
                              context.shiori.color.unread.background,
                        ),
                      ),
                  ],
                ),
                ?count,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A line too wide for its place, scrolled so that the word shown is seen
/// with the one before it.
class _KeptInSight extends StatefulWidget {
  const _KeptInSight({
    required this.position,
    required this.shareOf,
    required this.widths,
    required this.child,
  });

  final Listenable? position;
  final double Function(int i) shareOf;
  final List<double> widths;
  final Widget child;

  @override
  State<_KeptInSight> createState() => _KeptInSightState();
}

class _KeptInSightState extends State<_KeptInSight> {
  late final _scroll = ScrollController(
    onAttach: (_) => WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow();
    }),
  );

  @override
  void initState() {
    super.initState();
    widget.position?.addListener(_follow);
  }

  @override
  void didUpdateWidget(_KeptInSight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.position != widget.position) {
      oldWidget.position?.removeListener(_follow);
      widget.position?.addListener(_follow);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow();
    });
  }

  @override
  void dispose() {
    widget.position?.removeListener(_follow);
    _scroll.dispose();
    super.dispose();
  }

  void _follow() {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions) return;
    // Where each word would have it, by how much of its pages is in sight.
    var to = 0.0, before = 0.0, last = 0.0;
    for (final (i, width) in widget.widths.indexed) {
      to += before * widget.shareOf(i);
      before += last;
      last = width;
    }
    _scroll.jumpTo(to.clamp(0.0, _scroll.position.maxScrollExtent));
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _scroll,
    scrollDirection: Axis.horizontal,
    child: widget.child,
  );
}
