import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// How long before the end the next episode is announced.
const upNextWindow = Duration(seconds: 20);

/// What comes next, with a ring that runs down: a tap plays it now, the cross
/// stays on this one.
class UpNextCard extends StatefulWidget {
  const UpNextCard({
    super.key,
    required this.secondsLeft,
    required this.onPlayNow,
    required this.onCancel,
    this.name = '',
    this.picture,
    this.blurred = false,
    this.sound = false,
  });

  /// Whether a file of sound follows.
  final bool sound;

  final int secondsLeft;
  final VoidCallback onPlayNow;
  final VoidCallback onCancel;
  final String name;

  /// The episode's own picture, under the ring; without one the card is only
  /// as large as its words.
  final ImageProvider? picture;

  /// Hides what an episode not watched yet would give away.
  final bool blurred;

  @override
  State<UpNextCard> createState() => _UpNextCardState();
}

class _UpNextCardState extends State<UpNextCard> {
  bool _announced = false;

  // Once, as it appears: a live region would read every tick of the count.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_announced) return;
    _announced = true;
    final l10n = context.l10n;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        [
          widget.sound
              ? l10n.next_file_in(widget.secondsLeft)
              : l10n.next_episode_in(widget.secondsLeft),
          widget.name,
        ].join(' '),
        Directionality.of(context),
      ),
    );
  }

  static const _width = 300.0;

  Widget _ring() => SizedBox.square(
    dimension: 34,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // It runs on between the counts.
        TweenAnimationBuilder<double>(
          tween: Tween(
            end: ((widget.secondsLeft - 1) / upNextWindow.inSeconds).clamp(
              0,
              1,
            ),
          ),
          duration: const Duration(seconds: 1),
          builder: (context, left, _) => SizedBox.square(
            dimension: 34,
            child: CircularProgressIndicator(
              value: left,
              strokeWidth: 3,
              color: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.24),
            ),
          ),
        ),
        const Icon(
          Symbols.play_arrow_rounded,
          fill: 1,
          size: 20,
          color: Colors.white,
        ),
      ],
    ),
  );

  Widget _pictured(ImageProvider picture) {
    final image = Image(
      image: picture,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(ShioriShape.cover),
      child: SizedBox(
        width: 96,
        height: 54,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (widget.blurred)
              ImageFiltered(
                imageFilter: ImageFilter.blur(
                  sigmaX: 8,
                  sigmaY: 8,
                  tileMode: TileMode.clamp,
                ),
                child: image,
              )
            else
              image,
            ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
            Center(child: _ring()),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final picture = widget.picture;
    final shape = BorderRadius.circular(ShioriShape.card);
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          l10n.next_in(widget.secondsLeft),
          style: tokens.caption.copyWith(
            color: Colors.white.withValues(alpha: 0.7),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (widget.name.isNotEmpty)
          Text(
            widget.name,
            // Taller, large text would reach the padlock over the card.
            maxLines: MediaQuery.textScalerOf(context).scale(1) > 1.15 ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: tokens.text.row.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
    return Semantics(
      container: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _width),
        child: Material(
          // Over the video, so on the scrim, whatever the theme.
          color: ShioriScrim.underText,
          shape: RoundedRectangleBorder(
            borderRadius: shape,
            side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
          ),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            // Beside its picture the card keeps one width as the name changes.
            width: picture == null ? null : _width,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  fit: picture == null ? FlexFit.loose : FlexFit.tight,
                  child: InkWell(
                    onTap: widget.onPlayNow,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        ShioriSpace.s8,
                        ShioriSpace.s8,
                        ShioriSpace.s4,
                        ShioriSpace.s8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: ShioriSpace.s12,
                        children: [
                          picture == null ? _ring() : _pictured(picture),
                          Flexible(child: words),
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
        ),
      ),
    );
  }
}
