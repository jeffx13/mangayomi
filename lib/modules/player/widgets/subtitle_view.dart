/// This file is a part of media_kit (https://github.com/media-kit/media-kit).
///
/// Copyright © 2021 & onwards, Hitesh Kumar Saini <saini123hitesh@gmail.com>.
/// All rights reserved.
/// Use of this source code is governed by MIT license that can be found in the LICENSE file.
// ignore_for_file: dangling_library_doc_comments, doc_directive_missing_closing_tag, deprecated_member_use

import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/providers/state_provider.dart';
import 'package:mangayomi/services/subtitles/plain_subtitle.dart';
import 'package:media_kit_video/media_kit_video.dart';

class CustomSubtitleView extends ConsumerStatefulWidget {
  final VideoController controller;
  final SubtitleViewConfiguration configuration;

  const CustomSubtitleView({
    super.key,
    required this.controller,
    required this.configuration,
  });

  @override
  ConsumerState<CustomSubtitleView> createState() => _CustomSubtitleViewState();
}

class _CustomSubtitleViewState extends ConsumerState<CustomSubtitleView> {
  StreamSubscription<List<String>>? subscription;

  @override
  void initState() {
    super.initState();
    subscription = widget.controller.player.stream.subtitle.listen(
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lines = PlayerLines.of(widget.controller.player);
    // Where the app draws them over the controls, not here as well.
    return lines == null
        ? _lines(context)
        : ListenableBuilder(
            listenable: lines,
            builder: (context, _) =>
                lines.appDraws ? const SizedBox.shrink() : _lines(context),
          );
  }

  Widget _lines(BuildContext context) {
    final plain =
        PlayerLines.of(widget.controller.player)?.learning().plainSubtitles ??
        false;
    final subtitle = [
      for (final text in widget.controller.player.state.subtitle)
        plain ? plainSubtitle(text) : text,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScaler =
            widget.configuration.textScaler ??
            TextScaler.linear(subtitleScaleFor(constraints.biggest));
        return Material(
          color: Colors.transparent,
          child: AnimatedContainer(
            padding: widget.configuration.padding,
            duration: ShioriMotion.fast,
            alignment: Alignment.bottomCenter,
            child: Text(
              [
                for (final line in subtitle)
                  if (line.trim().isNotEmpty) line.trim(),
              ].join('\n'),
              style: subtitleTextStyle(ref),
              textAlign: widget.configuration.textAlign,
              textScaler: textScaler,
            ),
          ),
        );
      },
    );
  }
}

/// The subtitles of a file of sound, in the size they have over a video that
/// fills the screen. The app draws them whatever draws a video's: mpv puts
/// them into a picture, and there is none.
Widget soundCaptions(BuildContext context, VideoController controller) {
  final size = MediaQuery.sizeOf(context);
  return Consumer(
    builder: (context, ref, _) => CustomSubtitleView(
      controller: controller,
      configuration: SubtitleViewConfiguration(
        style: subtitleTextStyle(ref),
        textScaler: TextScaler.linear(subtitleScaleFor(size)),
        padding: const EdgeInsets.all(ShioriSpace.s16),
      ),
    ),
  );
}

/// How large the subtitles are on a picture of [size].
double subtitleScaleFor(Size size) =>
    sqrt((size.width * size.height / (1920 * 1080)).clamp(0.0, 1.0));

TextStyle subtitleTextStyle(WidgetRef ref) {
  final subSets = ref.watch(subtitleSettingsStateProvider);
  final borderColor = Color.fromARGB(
    subSets.borderColorA ?? 255,
    subSets.borderColorR ?? 0,
    subSets.borderColorG ?? 0,
    subSets.borderColorB ?? 0,
  );
  return TextStyle(
    fontSize: (subSets.fontSize ?? 45).toDouble(),
    fontWeight: (subSets.useBold ?? true) ? FontWeight.bold : null,
    fontStyle: (subSets.useItalic ?? false) ? FontStyle.italic : null,
    color: Color.fromARGB(
      subSets.textColorA ?? 255,
      subSets.textColorR ?? 255,
      subSets.textColorG ?? 255,
      subSets.textColorB ?? 255,
    ),
    shadows: [
      Shadow(
        offset: const Offset(-1.5, -1.5),
        color: borderColor,
        blurRadius: 1.4,
      ),
      Shadow(
        offset: const Offset(1.5, -1.5),
        color: borderColor,
        blurRadius: 1.4,
      ),
      Shadow(
        offset: const Offset(1.5, 1.5),
        color: borderColor,
        blurRadius: 1.4,
      ),
      Shadow(
        offset: const Offset(-1.5, 1.5),
        color: borderColor,
        blurRadius: 1.4,
      ),
    ],
    backgroundColor: Color.fromARGB(
      subSets.backgroundColorA ?? 0,
      subSets.backgroundColorR ?? 0,
      subSets.backgroundColorG ?? 0,
      subSets.backgroundColorB ?? 0,
    ),
  );
}
