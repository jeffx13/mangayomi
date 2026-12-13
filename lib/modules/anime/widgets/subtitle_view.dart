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
import 'package:mangayomi/modules/anime/providers/state_provider.dart';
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

  static const kTextScaleFactorReferenceWidth = 1920.0;
  static const kTextScaleFactorReferenceHeight = 1080.0;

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
    final subtitle = widget.controller.player.state.subtitle;
    return LayoutBuilder(
      builder: (context, constraints) {
        final nr = (constraints.maxWidth * constraints.maxHeight);
        const dr =
            kTextScaleFactorReferenceWidth * kTextScaleFactorReferenceHeight;
        final textScaleFactor = sqrt((nr / dr).clamp(0.0, 1.0));

        final textScaler =
            widget.configuration.textScaler ??
            TextScaler.linear(textScaleFactor);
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
