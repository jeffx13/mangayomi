import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A Scaffold with even a collapsed bottomNavigationBar strips the body's
/// bottom padding. Read [bottom] above it.
class RestoreBottomPadding extends StatelessWidget {
  const RestoreBottomPadding({
    super.key,
    required this.bottom,
    required this.child,
  });

  final double bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final data = MediaQuery.of(context);
    return MediaQuery(
      // What a Scaffold with extendBody gave for its bar stays.
      data: data.copyWith(
        padding: data.padding.copyWith(
          bottom: math.max(bottom, data.padding.bottom),
        ),
      ),
      child: child,
    );
  }
}
