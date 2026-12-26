import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show kMinFlingVelocity;
import 'package:mangayomi/modules/widgets/side_panel.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The places that open one. Their order is stored: see `Settings.sheetTabs`.
enum SheetOf { library, title, mangaReader, novelReader }

/// Opens [tabs] in a sheet, at the one it was last closed on. It is as tall as
/// its tallest tab, but for [openShare] of the screen at first, and can be drawn
/// up to see more. [children] must not scroll on their own. [besideWhenWide]
/// puts it beside the page, to judge settings by looking. [above] stands over
/// the tabs.
Future<void> showTabbedSheet(
  BuildContext context, {
  required SheetOf of,
  required List<Widget> tabs,
  required List<Widget> children,
  bool fullWidth = false,
  bool besideWhenWide = false,
  bool dimBehind = true,
  int? seeThroughTab,
  ValueListenable<bool>? seeThrough,
  double openShare = 2 / 3,
  Widget? above,
}) async {
  assert(tabs.length == children.length, 'One child per tab.');
  int stored(SheetOf of) =>
      settingsRepository.current.sheetTabs?.elementAtOrNull(of.index) ?? 0;
  final first = math.min(stored(of), tabs.length - 1);
  var shown = first;
  final screen = MediaQuery.sizeOf(context);
  final beside = besideWhenWide && screen.width > screen.height;
  final child = _Tabbed(
    first: first,
    onShown: (tab) => shown = tab,
    beside: beside,
    seeThroughTab: seeThroughTab,
    seeThrough: seeThrough,
    openShare: openShare,
    above: above,
    tabs: tabs,
    children: children,
  );
  await (beside
      ? showSidePanel(context, dimBehind: dimBehind, child: child)
      : showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          // Over the whole app, the navigation bar included: inside the shell
          // the bar was drawn over the sheet's foot.
          useRootNavigator: true,
          // The sheet paints its own ground, so it can let the page show
          // through.
          backgroundColor: Colors.transparent,
          barrierColor: dimBehind ? null : Colors.transparent,
          showDragHandle: false,
          constraints: BoxConstraints(
            maxHeight: screen.height * 0.9,
            maxWidth: fullWidth ? double.infinity : 720,
          ),
          builder: (_) => child,
        ));
  if (shown == first) return;
  final now = [
    for (final other in SheetOf.values) other == of ? shown : stored(other),
  ];
  await settingsRepository.update((settings) => settings.sheetTabs = now);
}

class _Tabbed extends StatefulWidget {
  const _Tabbed({
    required this.first,
    required this.onShown,
    required this.beside,
    required this.seeThroughTab,
    required this.seeThrough,
    required this.openShare,
    required this.above,
    required this.tabs,
    required this.children,
  });

  final int first;
  final ValueChanged<int> onShown;

  /// Whether it is a panel as tall as the screen instead of a sheet.
  final bool beside;

  /// The tab on which the sheet turns see-through while [seeThrough] holds, to
  /// judge what it changes behind it.
  final int? seeThroughTab;
  final ValueListenable<bool>? seeThrough;
  final double openShare;
  final Widget? above;
  final List<Widget> tabs;
  final List<Widget> children;

  @override
  State<_Tabbed> createState() => _TabbedState();
}

class _TabbedState extends State<_Tabbed> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(
    length: widget.tabs.length,
    initialIndex: widget.first,
    vsync: this,
  )..addListener(() => widget.onShown(_tabs.index));

  /// How tall the sheet is, as a share of the room it has.
  final _height = DraggableScrollableController();

  /// The copies laid out unseen for a frame, to learn how tall the sheet is.
  final _headCopy = GlobalKey();
  late final _copies = [for (final _ in widget.tabs) GlobalKey()];
  bool _measured = false;
  double? _head;

  /// The tallest tab's height as the sheet opened, which it keeps, and the one
  /// it can be drawn up to: a tab may have grown since.
  double _open = 0, _full = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Other words to a line, other heights.
    MediaQuery.sizeOf(context);
    MediaQuery.textScalerOf(context);
    if (widget.beside) return;
    _measured = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted || _measured) return;
    double height(GlobalKey key) => key.currentContext!.size!.height;
    setState(() {
      _head = height(_headCopy);
      _open = _full = _copies.map(height).reduce(math.max);
      _measured = true;
    });
  }

  /// Content that has grown since the sheet opened.
  bool _onMetrics(ScrollMetricsNotification notification) {
    final metrics = notification.metrics;
    final height = metrics.viewportDimension + metrics.maxScrollExtent;
    if (metrics.axis == Axis.vertical &&
        metrics.maxScrollExtent > 0 &&
        height > _full + 1) {
      setState(() => _full = height);
    }
    return false;
  }

  /// The head draws the sheet whatever its pages have scrolled to. It has one
  /// page to go by only while none is turned.
  bool get _drawn =>
      _height.isAttached && !_tabs.indexIsChanging && _tabs.offset == 0;

  void _onHead(DragUpdateDetails details, double most) {
    if (!_drawn) return;
    final by = _height.pixelsToSize(details.primaryDelta!);
    _height.jumpTo((_height.size - by).clamp(0, most));
  }

  void _onHeadLeft(DragEndDetails details, double open, double full) {
    if (!_drawn) return;
    final speed = details.primaryVelocity!;
    final from = speed.abs() < kMinFlingVelocity
        ? _height.size
        : _height.size - speed.sign * open / 2;
    final to = [
      0.0,
      open,
      full,
    ].reduce((a, b) => (a - from).abs() <= (b - from).abs() ? a : b);
    if (to == 0) return Navigator.pop(context);
    final time = ShioriMotion.of(context, ShioriMotion.standard);
    if (time == Duration.zero) return _height.jumpTo(to);
    _height.animateTo(to, duration: time, curve: ShioriMotion.enterCurve);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.beside
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?widget.above,
            Row(
              children: [
                Expanded(
                  child: ShioriTabBar(controller: _tabs, tabs: widget.tabs),
                ),
                const SidePanelCloseButton(),
              ],
            ),
            const Divider(height: 1),
            Expanded(child: _pages(null)),
          ],
        )
      : Stack(
          children: [
            if (!_measured)
              Offstage(
                child: ExcludeFocus(
                  child: TickerMode(
                    enabled: false,
                    child: SingleChildScrollView(
                      primary: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          KeyedSubtree(key: _headCopy, child: _headOf()),
                          for (final (i, child) in widget.children.indexed)
                            KeyedSubtree(key: _copies[i], child: child),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (_head case final head?) _sheet(head),
          ],
        );

  Widget _headOf() => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: Container(
          width: 36,
          height: ShioriSpace.s4,
          margin: const EdgeInsets.only(top: ShioriSpace.s8),
          decoration: BoxDecoration(
            color: context.shiori.color.fg.withValues(
              alpha: Alphas.hairline * 2,
            ),
            borderRadius: BorderRadius.circular(ShioriShape.pill),
          ),
        ),
      ),
      ?widget.above,
      ShioriTabBar(controller: _tabs, tabs: widget.tabs),
      const Divider(height: 1),
    ],
  );

  Widget _pages(ScrollController? scroll) => TabBarView(
    controller: _tabs,
    children: [
      for (final child in widget.children)
        SingleChildScrollView(
          controller: scroll,
          physics: scroll == null
              ? null
              : const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            // The sheet runs under the gesture bar.
            bottom: scroll == null ? 0 : MediaQuery.paddingOf(context).bottom,
          ),
          child: child,
        ),
    ],
  );

  Widget _sheet(double head) => LayoutBuilder(
    builder: (context, constraints) {
      final room = constraints.maxHeight;
      final around = head + MediaQuery.paddingOf(context).bottom;
      final full = math.min(around + _full, room);
      // A remote can't draw it up.
      final most = isTv
          ? room
          : MediaQuery.sizeOf(context).height * widget.openShare;
      final open = math.min(around + _open, math.min(most, full));
      return DraggableScrollableSheet(
        controller: _height,
        expand: false,
        snap: true,
        minChildSize: 0,
        initialChildSize: open / room,
        maxChildSize: full / room,
        snapSizes: [open / room],
        builder: (context, scroll) => _ground(
          Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: (details) =>
                      _onHead(details, full / room),
                  onVerticalDragEnd: (details) =>
                      _onHeadLeft(details, open / room, full / room),
                  child: _headOf(),
                ),
              ),
              Positioned.fill(
                top: head,
                child: NotificationListener(
                  onNotification: _onMetrics,
                  child: _pages(scroll),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _ground(Widget child) {
    final tokens = context.shiori;
    final seeThrough = widget.seeThrough;
    return AnimatedBuilder(
      animation: Listenable.merge([_tabs, ?seeThrough]),
      builder: (context, child) {
        final clear =
            (seeThrough?.value ?? false) && _tabs.index == widget.seeThroughTab;
        return AnimatedContainer(
          duration: ShioriMotion.of(context, ShioriMotion.standard),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: tokens.color.ink1.withValues(alpha: clear ? 0.55 : 1),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(ShioriShape.sheet),
            ),
          ),
          child: child,
        );
      },
      child: child,
    );
  }
}
