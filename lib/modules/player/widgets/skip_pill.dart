import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// An offer over the video, "Skip opening" or the way back from a part that
/// was skipped, which is gone once its [seconds] have run down.
class SkipPill extends StatefulWidget {
  const SkipPill({
    super.key,
    required this.label,
    required this.seconds,
    required this.onTap,
    this.onTimeout,
  });

  final String label;
  final int seconds;
  final VoidCallback onTap;
  final VoidCallback? onTimeout;

  @override
  State<SkipPill> createState() => _SkipPillState();
}

class _SkipPillState extends State<SkipPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _countdown;

  @override
  void initState() {
    super.initState();
    _countdown =
        AnimationController(
            vsync: this,
            duration: Duration(seconds: widget.seconds),
          )
          ..addStatusListener((status) {
            if (!status.isCompleted) return;
            setState(() {});
            widget.onTimeout?.call();
          })
          ..forward();
  }

  @override
  void dispose() {
    _countdown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_countdown.isCompleted) return const SizedBox.shrink();
    final tokens = context.shiori;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s32),
      child: Material(
        // Over the video, so on the scrim, whatever the theme.
        color: ShioriScrim.underText,
        shape: const StadiumBorder(),
        textStyle: tokens.text.row.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: tokens.density.minTarget),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                ShioriSpace.s8,
                ShioriSpace.s8,
                ShioriSpace.s16,
                ShioriSpace.s8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: ShioriSpace.s12,
                children: [
                  AnimatedBuilder(
                    animation: _countdown,
                    builder: (context, _) => SizedBox.square(
                      dimension: 22,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: 1 - _countdown.value,
                            strokeWidth: 2.5,
                            color: tokens.color.accentInk,
                            backgroundColor: Colors.white.withValues(
                              alpha: Alphas.hairline,
                            ),
                          ),
                          Text(
                            '${(widget.seconds * (1 - _countdown.value)).ceil()}',
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              fontSize: tokens.text.badge.fontSize,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(widget.label),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
