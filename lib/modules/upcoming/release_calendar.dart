import 'dart:math';
import 'dart:ui' show lerpDouble;

import 'package:intl/intl.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

const _rowHeight = 50.0;
const _circle = 36.0;
const _dot = 5.0;
const _dots = 3;

/// A week starts on a Monday, and 1970 began on a Thursday.
int _weekOf(int day) => (day + 3) ~/ 7;
int _mondayOf(int week) => week * 7 - 3;

int _monthOf(int day) {
  final date = dateOfDay(day);
  return date.year * 12 + date.month - 1;
}

int _firstOf(int month) => dayNumber(DateTime(month ~/ 12, month % 12 + 1));

/// Days are counted from 1970.
class ReleaseCalendar extends StatefulWidget {
  const ReleaseCalendar({
    super.key,
    required this.today,
    required this.counts,
    required this.chosen,
    required this.onChosen,
    required this.open,
    required this.onOpen,
  });

  final int today;

  final Map<int, int> counts;
  final int? chosen;
  final ValueChanged<int?> onChosen;

  final bool open;
  final ValueChanged<bool> onOpen;

  @override
  State<ReleaseCalendar> createState() => _ReleaseCalendarState();
}

class _ReleaseCalendarState extends State<ReleaseCalendar>
    with SingleTickerProviderStateMixin {
  late final _unfold =
      AnimationController(vsync: this, value: widget.open ? 1 : 0)
        ..addStatusListener((status) {
          if (status == AnimationStatus.dismissed) _change(_pagesAt(_sight));
        });
  late final _open = CurvedAnimation(
    parent: _unfold,
    curve: ShioriMotion.standardCurve,
    reverseCurve: ShioriMotion.standardCurve.flipped,
  );

  late int _sight = widget.chosen ?? widget.today;
  late var _pages = _pagesAt(_sight);

  PageController _pagesAt(int day) =>
      PageController(initialPage: widget.open ? _monthOf(day) : _weekOf(day));

  @override
  void didUpdateWidget(ReleaseCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.today != oldWidget.today && widget.chosen == null) {
      // After this build, which the pages are still of.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _go(widget.today);
      });
    }
    if (widget.open == oldWidget.open) return;
    if (_unfold.isDismissed) _change(_pagesAt(_sight));
    _unfold.duration = ShioriMotion.of(context, ShioriMotion.enter);
    widget.open ? _unfold.forward() : _unfold.reverse();
  }

  /// The old ones are still on screen until the next frame.
  void _change(PageController pages) {
    final old = _pages;
    _pages = pages;
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    _open.dispose();
    _unfold.dispose();
    _pages.dispose();
    super.dispose();
  }

  bool get _months => widget.open || !_unfold.isDismissed;

  void _go(int day) {
    setState(() => _sight = day);
    final page = _months ? _monthOf(day) : _weekOf(day);
    final from = _pages.page?.round() ?? page;
    if (from == page) return;
    // Past many of them nothing would be seen anyway.
    if ((from - page).abs() > 3) return _pages.jumpToPage(page);
    _turnTo(page);
  }

  void _turnTo(int page) => _pages.animateToPage(
    page,
    duration: ShioriMotion.of(context, ShioriMotion.enter),
    curve: ShioriMotion.standardCurve,
  );

  void _onPage(int page) {
    final months = _months;
    if (page == (months ? _monthOf(_sight) : _weekOf(_sight))) return;
    bool holds(int? day) =>
        day != null && (months ? _monthOf(day) : _weekOf(day)) == page;
    setState(() {
      _sight = holds(widget.chosen)
          ? widget.chosen!
          : holds(widget.today)
          ? widget.today
          : months
          ? _firstOf(page)
          : _mondayOf(page);
    });
  }

  void _pick(int day) {
    widget.onChosen(day);
    _go(day);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final row = tokens.scaled(_rowHeight);
    return AnimatedBuilder(
      animation: _unfold,
      builder: (context, _) {
        final month = _monthOf(_sight);
        final top = _weekOf(_firstOf(month));
        final rows = _weekOf(_firstOf(month + 1) - 1) - top + 1;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(context),
            _letters(context),
            if (_months)
              // The week in sight stays, and the others unfold around it.
              TweenAnimationBuilder(
                tween: Tween(end: rows.toDouble()),
                duration: ShioriMotion.of(context, ShioriMotion.standard),
                builder: (context, rows, _) => ClipRect(
                  child: SizedBox(
                    height: lerpDouble(row, rows * row, _open.value),
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      maxHeight: 6 * row,
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          (top - _weekOf(_sight)) * row * (1 - _open.value),
                        ),
                        child: PageView.builder(
                          key: const ValueKey('months'),
                          controller: _pages,
                          onPageChanged: _onPage,
                          itemBuilder: (context, month) => Column(
                            children: [
                              for (
                                var week = _weekOf(_firstOf(month));
                                week <= _weekOf(_firstOf(month + 1) - 1);
                                week++
                              )
                                _week(week, row, month: month),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: row,
                child: PageView.builder(
                  key: const ValueKey('weeks'),
                  controller: _pages,
                  onPageChanged: _onPage,
                  itemBuilder: (context, week) => _week(week, row),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _head(BuildContext context) {
    final tokens = context.shiori;
    final locale = currentLocale(context).toLanguageTag();
    final date = dateOfDay(_sight);
    final material = MaterialLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Tooltip(
                message: widget.open
                    ? material.expandedIconTapHint
                    : material.collapsedIconTapHint,
                child: Semantics(
                  button: true,
                  expanded: widget.open,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(ShioriShape.cover),
                    onTap: () => widget.onOpen(!widget.open),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: tokens.density.minTarget,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ShioriSpace.s8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: ShioriSpace.s4,
                          children: [
                            Flexible(
                              child: Text(
                                toBeginningOfSentenceCase(
                                  date.year == dateOfDay(widget.today).year
                                      ? DateFormat.MMMM(locale).format(date)
                                      : DateFormat.yMMMM(locale).format(date),
                                  locale,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: tokens.text.section.copyWith(
                                  color: tokens.color.fg,
                                ),
                              ),
                            ),
                            Transform.rotate(
                              angle: _open.value * pi,
                              child: Icon(
                                Symbols.expand_more_rounded,
                                size: tokens.scaled(20),
                                color: tokens.color.fgMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // A mouse and a remote don't swipe.
          if (!isMobile || isTv)
            for (final (by, icon, tooltip) in [
              (
                -1,
                Symbols.chevron_left_rounded,
                _months
                    ? material.previousMonthTooltip
                    : material.previousPageTooltip,
              ),
              (
                1,
                Symbols.chevron_right_rounded,
                _months ? material.nextMonthTooltip : material.nextPageTooltip,
              ),
            ])
              IconButton(
                tooltip: tooltip,
                color: tokens.color.fgMuted,
                icon: Icon(icon),
                onPressed: () => _turnTo(_pages.page!.round() + by),
              ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: tokens.color.fg),
            onPressed: () => _pick(widget.today),
            child: Text(context.l10n.today),
          ),
        ],
      ),
    );
  }

  Widget _letters(BuildContext context) {
    final tokens = context.shiori;
    // Sunday comes first in this list.
    final letters = MaterialLocalizations.of(context).narrowWeekdays;
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ShioriSpace.s8,
          vertical: ShioriSpace.s4,
        ),
        child: Row(
          children: [
            for (var day = 1; day <= 7; day++)
              Expanded(
                child: Text(
                  letters[day % 7],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _week(int week, double height, {int? month}) => SizedBox(
    height: height,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
      child: Row(
        children: [
          for (var day = _mondayOf(week); day < _mondayOf(week + 1); day++)
            Expanded(
              child: _Day(
                day: day,
                count: widget.counts[day] ?? 0,
                today: day == widget.today,
                chosen: day == widget.chosen,
                outside: month != null && _monthOf(day) != month,
                onTap: () =>
                    day == widget.chosen ? widget.onChosen(null) : _pick(day),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.count,
    required this.today,
    required this.chosen,
    required this.outside,
    required this.onTap,
  });

  final int day, count;
  final bool today, chosen;

  final bool outside;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final date = dateOfDay(day);
    return Semantics(
      button: true,
      selected: chosen,
      label: [
        MaterialLocalizations.of(context).formatFullDate(date),
        if (count > 0) context.l10n.local_folder_titles(count),
      ].join(', '),
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: tokens.scaled(_rowHeight / 2),
        child: Column(
          children: [
            Container(
              width: tokens.scaled(_circle),
              height: tokens.scaled(_circle),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: chosen ? c.accent : null,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${date.day}',
                  style: tokens.text.row.copyWith(
                    fontWeight: today || chosen
                        ? FontWeight.w700
                        : FontWeight.w600,
                    color: chosen
                        ? c.onAccent
                        : today
                        // shiori: marks today, a number and no word
                        ? c.accentInk
                        : outside
                        ? c.fgMuted.withValues(alpha: Alphas.disabled)
                        : c.fg,
                  ),
                ),
              ),
            ),
            const SizedBox(height: ShioriSpace.s4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 3,
              children: [
                for (var i = 0; i < min(count, _dots); i++)
                  Container(
                    width: tokens.scaled(_dot),
                    height: tokens.scaled(_dot),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.accentInk,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
