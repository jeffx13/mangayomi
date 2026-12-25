import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/widgets/skip_seconds_icon.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:shiori/shiori.dart';

/// Moves the voice on or back by the seconds set for skipping.
class ReadAloudSkipButton extends ConsumerWidget {
  const ReadAloudSkipButton({super.key, required this.forward, this.onPressed});

  final bool forward;

  /// What else a press does, as the reader following the voice.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seconds = ref.watch(defaultDoubleTapToSkipLengthStateProvider);
    final l10n = context.l10n;
    return IconButton(
      tooltip: forward
          ? l10n.shortcut_seek_forward(seconds)
          : l10n.shortcut_seek_back(seconds),
      constraints: const BoxConstraints(
        minWidth: kMinInteractiveDimension,
        minHeight: kMinInteractiveDimension,
      ),
      padding: EdgeInsets.zero,
      iconSize: ShioriSpace.s24,
      onPressed: () {
        onPressed?.call();
        unawaited(
          NovelTtsService.instance.skipBy(
            Duration(seconds: forward ? seconds : -seconds),
          ),
        );
      },
      icon: SkipSecondsIcon(seconds: seconds, forward: forward),
    );
  }
}
