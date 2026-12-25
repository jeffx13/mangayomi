import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// How long before the end the next episode is announced.
const upNextWindow = Duration(seconds: 20);

/// A tap plays the next episode now; the cross stays on this one.
class UpNextChip extends StatefulWidget {
  const UpNextChip({
    super.key,
    required this.secondsLeft,
    required this.onPlayNow,
    required this.onCancel,
    this.sound = false,
  });

  /// Whether a file of sound follows.
  final bool sound;

  final int secondsLeft;
  final VoidCallback onPlayNow;
  final VoidCallback onCancel;

  @override
  State<UpNextChip> createState() => _UpNextChipState();
}

class _UpNextChipState extends State<UpNextChip> {
  bool _announced = false;

  // Once, as it appears: a live region would read every tick of the count.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_announced) return;
    _announced = true;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        _label(context),
        Directionality.of(context),
      ),
    );
  }

  String _label(BuildContext context) => widget.sound
      ? context.l10n.next_file_in(widget.secondsLeft)
      : context.l10n.next_episode_in(widget.secondsLeft);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final label = _label(context);
    return Semantics(
      container: true,
      child: Material(
        // Over the video, so on the scrim, whatever the theme.
        color: ShioriScrim.underText,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: widget.onPlayNow,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: tokens.density.minTarget,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: ShioriSpace.s16,
                    end: ShioriSpace.s8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: ShioriSpace.s8,
                    children: [
                      const Icon(
                        Symbols.skip_next_rounded,
                        fill: 1,
                        color: Colors.white,
                      ),
                      Text(
                        label,
                        style: tokens.text.row.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: widget.sound
                  ? l10n.stay_on_this_file
                  : l10n.stay_on_this_episode,
              onPressed: widget.onCancel,
              color: Colors.white,
              icon: const Icon(Symbols.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
