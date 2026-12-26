import 'dart:async';

import 'package:flutter/widgets.dart';

/// Builds with the seconds left until [until], down to 0, then calls [onDone].
class CountDown extends StatefulWidget {
  const CountDown({
    super.key,
    required this.until,
    required this.builder,
    this.onDone,
  });

  final DateTime until;
  final VoidCallback? onDone;
  final Widget Function(BuildContext context, int seconds) builder;

  @override
  State<CountDown> createState() => _CountDownState();
}

class _CountDownState extends State<CountDown> {
  Timer? _tick;

  int get _left {
    final left = widget.until.difference(DateTime.now()).inMilliseconds;
    return left <= 0 ? 0 : (left / 1000).ceil();
  }

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void didUpdateWidget(CountDown old) {
    super.didUpdateWidget(old);
    if (old.until != widget.until) _run();
  }

  void _run() {
    _tick?.cancel();
    if (_left == 0) {
      // Not while the tree builds.
      _tick = Timer(Duration.zero, () => widget.onDone?.call());
      return;
    }
    _tick = Timer.periodic(const Duration(seconds: 1), (tick) {
      setState(() {});
      if (_left > 0) return;
      tick.cancel();
      widget.onDone?.call();
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _left);
}
