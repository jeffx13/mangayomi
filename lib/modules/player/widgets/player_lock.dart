import 'package:mangayomi/modules/reader_common/widgets/padlock_button.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// From the open player, 0, to the locked one, 1.
class PlayerLockMotion {
  PlayerLockMotion(TickerProvider vsync, {required bool locked})
    : _way = AnimationController(vsync: vsync, value: locked ? 1 : 0);

  final AnimationController _way;

  /// Closes the padlock, a little too far and back.
  late final Animation<double> snap = CurvedAnimation(
    parent: _way,
    curve: const Interval(0, 0.6, curve: Curves.easeOutBack),
    reverseCurve: Interval(0.4, 1, curve: Curves.easeOutBack.flipped),
  );

  /// How much there is of the player's other controls.
  late final Animation<double> controls = ReverseAnimation(
    CurvedAnimation(
      parent: _way,
      curve: const Interval(0, 0.6, curve: Curves.easeOut),
      reverseCurve: Interval(0, 0.8, curve: Curves.easeOut.flipped),
    ),
  );

  /// How much there is of the padlock that locks, which goes last.
  late final Animation<double> last = _way.drive(
    Tween(
      begin: 1.0,
      end: 0.0,
    ).chain(CurveTween(curve: const Interval(0.6, 1))),
  );

  /// From the padlock's place among the controls, 0, to that on the locked
  /// picture, 1, which it has only once all is gone.
  late final Animation<double> place = CurvedAnimation(
    parent: _way,
    curve: const Threshold(1),
    reverseCurve: Interval(0, 0.9, curve: ShioriMotion.standardCurve.flipped),
  );

  /// Whether nothing is left of the open player, or of the locked one.
  bool get locked => _way.isCompleted;
  bool get open => _way.isDismissed;

  void addStatusListener(AnimationStatusListener listener) =>
      _way.addStatusListener(listener);

  void turn(BuildContext context, {required bool locked}) {
    _way.duration = ShioriMotion.of(context, ShioriMotion.enter);
    locked ? _way.forward() : _way.reverse();
  }

  void dispose() => _way.dispose();
}

/// The player's padlock, which moves as it locks and opens.
class PlayerLockButton extends StatelessWidget {
  const PlayerLockButton({
    super.key,
    required this.motion,
    required this.locked,
    required this.onPressed,
  });

  static const double side = PadlockButton.side;

  final PlayerLockMotion motion;

  /// Whether a tap opens rather than locks.
  final bool locked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => PadlockButton(
    label: locked ? context.l10n.unlock : context.l10n.lock,
    closed: motion.snap,
    onPressed: onPressed,
  );
}
