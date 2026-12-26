import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:shiori/shiori.dart';

class ContinueReaderButton extends ConsumerWidget {
  final Manga entry;
  final int unread;

  const ContinueReaderButton({
    super.key,
    required this.entry,
    required this.unread,
  });

  static double _size(ShioriTokens tokens) => tokens.scaled(32);

  /// Where its tap area, which is larger than the button, begins on a cover
  /// for the button to stand as far from the corner as a badge does.
  static double insetOf(BuildContext context) {
    final tokens = context.shiori;
    final size = _size(tokens);
    return ShioriSpace.s4 -
        (math.max(size, tokens.density.minTarget) - size) / 2;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nothing to read, or a tap on the cover selects: no button.
    if (ref.watch(isLongPressedStateProvider) || unread == 0) {
      return const SizedBox.shrink();
    }
    // Looked up on tap: a watch per cell made large libraries scroll badly.
    final tokens = context.shiori;
    final c = tokens.color;
    final size = _size(tokens);
    return Semantics(
      button: true,
      label: context.l10n.resume,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => _resume(context, ref),
        child: SizedBox.square(
          dimension: math.max(size, tokens.density.minTarget),
          child: Center(
            child: Material(
              color: c.accent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _resume(context, ref),
                child: SizedBox.square(
                  dimension: size,
                  child: Icon(
                    Symbols.play_arrow_rounded,
                    fill: 1,
                    size: size * 0.6,
                    color: c.onAccent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _resume(BuildContext context, WidgetRef ref) {
    final chapter =
        resumeTargetFor(
          entry,
          incognito: ref.read(incognitoModeStateProvider),
        ) ??
        firstUnreadChapterFor(entry);
    // A read chapter named here is one being read again.
    (chapter ?? entry.chapters.first).pushToReaderView(
      context,
      ignoreIsRead: true,
    );
  }
}
