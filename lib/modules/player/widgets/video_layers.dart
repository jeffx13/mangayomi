import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/widgets/danmaku_layer.dart';
import 'package:mangayomi/modules/player/widgets/video_filters_section.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:shiori/shiori.dart';

/// [controls] over what lies between them and the picture.
class VideoLayers extends StatelessWidget {
  const VideoLayers({
    super.key,
    required this.controls,
    required this.docked,
    required this.soundOnly,
    required this.softwareOutput,
    required this.player,
    required this.episode,
    required this.fit,
    required this.picks,
    required this.inPip,
    required this.controlsShown,
  });

  final Widget controls;

  /// The TV's split view, where the video is contained.
  final bool docked;
  final bool soundOnly;
  final bool softwareOutput;
  final Player player;
  final Chapter episode;
  final ValueListenable<BoxFit> fit;
  final SeriesPicks picks;
  final ValueListenable<bool> inPip;
  final ValueListenable<bool> controlsShown;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      // Elsewhere the page of a file of sound shows it.
      if (soundOnly && isTv)
        Padding(
          padding: const EdgeInsets.all(ShioriSpace.s32),
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(ShioriShape.cover),
              child: riv.Consumer(
                builder: (_, ref, _) => Image(
                  image: resolveCoverImage(episode.manga.value!, ref),
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      if (softwareOutput) const SoftwareVideoFilterLayer(),
      // The page of a file of sound is opaque, so its comments go over it.
      if (!soundOnly || isTv) _comments(),
      controls,
      if (soundOnly && !isTv) IgnorePointer(child: _comments()),
    ],
  );

  /// Faint while the buttons show, which are read through them.
  Widget _comments() => ValueListenableBuilder(
    valueListenable: inPip,
    // Android's small window shows the whole page: too small to read them in.
    builder: (_, inPip, comments) => Visibility(
      visible: !(inPip && isAndroid),
      maintainState: true,
      child: comments!,
    ),
    child: ValueListenableBuilder(
      valueListenable: controlsShown,
      builder: (_, shown, comments) => AnimatedOpacity(
        opacity: shown ? Alphas.disabled : 1,
        duration: ShioriMotion.fast,
        child: comments,
      ),
      // The fit pill changes it without rebuilding the page.
      child: ValueListenableBuilder(
        valueListenable: fit,
        builder: (_, fit, _) => DanmakuLayer(
          player: player,
          episode: episode,
          fit: docked ? BoxFit.contain : fit,
          picks: picks,
        ),
      ),
    ),
  );
}
