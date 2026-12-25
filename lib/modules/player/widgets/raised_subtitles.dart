import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/player/widgets/subtitle_view.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// The phone's subtitles, raised past the timeline and the pills while the
/// controls show. Fills the video: mpv's place is measured in its height.
class RaisedSubtitles extends ConsumerStatefulWidget {
  const RaisedSubtitles({
    super.key,
    required this.controller,
    required this.raised,
    required this.drawn,
    required this.fit,
  });

  final VideoController controller;
  final bool raised;

  /// False where the page of a file of sound shows them on its cover.
  final bool drawn;

  /// How the video fills the screen, which says where its picture ends.
  final ValueListenable<BoxFit> fit;

  @override
  ConsumerState<RaisedSubtitles> createState() => _RaisedSubtitlesState();
}

class _RaisedSubtitlesState extends ConsumerState<RaisedSubtitles> {
  /// Past the timeline, the pills and the panel's margins, like everything
  /// else floating over the video.
  double get _lift => MediaQuery.viewPaddingOf(context).bottom + 128;

  /// The picture's size, which may be known only once it plays.
  List<StreamSubscription<int?>> _sizes = const [];

  @override
  void initState() {
    super.initState();
    widget.fit.addListener(_moveRaised);
    final player = widget.controller.player;
    if (player.platform is! NativePlayer) return;
    _sizes = [
      for (final side in [player.stream.width, player.stream.height])
        side.listen((_) => _moveRaised()),
    ];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The phone turned.
    MediaQuery.sizeOf(context);
    MediaQuery.viewPaddingOf(context);
    _moveRaised();
  }

  @override
  void didUpdateWidget(RaisedSubtitles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.fit != oldWidget.fit) {
      oldWidget.fit.removeListener(_moveRaised);
      widget.fit.addListener(_moveRaised);
    }
    if (widget.raised != oldWidget.raised) _moveMpvSubtitles();
  }

  @override
  void dispose() {
    widget.fit.removeListener(_moveRaised);
    for (final side in _sizes) {
      side.cancel();
    }
    super.dispose();
  }

  void _moveRaised() {
    if (!widget.raised) return;
    _moveMpvSubtitles();
    // The size's arrival draws nothing by itself.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// mpv draws them into the picture itself (libass), so they are moved up by
  /// as much of the picture's height as the bar covers.
  void _moveMpvSubtitles() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final player = widget.controller.player.platform;
      final screen = context.size ?? Size.zero;
      if (player is! NativePlayer || screen.isEmpty) return;
      final PlayerState(:width, :height) = widget.controller.player.state;
      final video = Size(
        (width ?? 1920).toDouble(),
        (height ?? 1080).toDouble(),
      );
      // All of the picture, with what the fit cuts off.
      final FittedSizes(:source, :destination) = applyBoxFit(
        widget.fit.value,
        video,
        screen,
      );
      final picture = video.height * destination.height / source.height;
      final covered = (picture - screen.height) / 2 + _lift;
      final lift = widget.raised ? max(0.0, covered) / picture * 100 : 0.0;
      unawaited(
        player.setProperty('sub-pos', '${(100 - lift).clamp(0, 100).round()}'),
      );
    });
  }

  @override
  Widget build(BuildContext context) =>
      !widget.drawn || ref.read(useLibassStateProvider)
      ? const SizedBox.shrink()
      : CustomSubtitleView(
          controller: widget.controller,
          configuration: SubtitleViewConfiguration(
            style: subtitleTextStyle(ref),
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              24 + (widget.raised ? _lift : 0),
            ),
          ),
        );
}
