import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/services/screen_brightness.dart';
import 'package:shiori/shiori.dart';

/// [ShioriGlass] stays opaque with iOS's Reduce Transparency, or once this
/// device was seen too slow for it.
class AppGlass extends StatefulWidget {
  const AppGlass({super.key, required this.child});

  final Widget child;

  @override
  State<AppGlass> createState() => _AppGlassState();
}

class _AppGlassState extends State<AppGlass> with WidgetsBindingObserver {
  final _pace = GlassPace();
  bool _reduced = false, _slow = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_ask());
    // A debug build is slow for reasons of its own.
    if (!kDebugMode) SchedulerBinding.instance.addTimingsCallback(_onFrames);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!kDebugMode) SchedulerBinding.instance.removeTimingsCallback(_onFrames);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_ask());
  }

  Future<void> _ask() async {
    final reduced = await ScreenBrightness.reducesTransparency();
    if (mounted && reduced != _reduced) setState(() => _reduced = reduced);
  }

  void _onFrames(List<FrameTiming> frames) {
    if (_slow || ShioriGlass.blurring == 0 || !mounted) return;
    final rate = View.of(context).display.refreshRate.clamp(60, 90);
    if (_pace.add(
      frames.map((f) => f.rasterDuration),
      budget: Duration(microseconds: 1000000 ~/ rate),
    )) {
      setState(() => _slow = true);
      SchedulerBinding.instance.removeTimingsCallback(_onFrames);
    }
  }

  @override
  Widget build(BuildContext context) =>
      ShioriGlassScope(clear: !_reduced && !_slow, child: widget.child);
}

/// Judges by how long frames take to draw whether a device keeps up.
class GlassPace {
  /// About four seconds of scrolling: a hitch while a page opens is no proof.
  static const _enough = 240;

  int _frames = 0, _late = 0;

  /// Whether, with [raster] added, more than a third of the frames looked at
  /// took longer than [budget].
  bool add(Iterable<Duration> raster, {required Duration budget}) {
    for (final time in raster) {
      _frames++;
      if (time > budget) _late++;
    }
    if (_frames < _enough) return false;
    final slow = _late * 3 > _frames;
    _frames = _late = 0;
    return slow;
  }
}
