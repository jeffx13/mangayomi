import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/read_aloud/speech_html.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud_skip_button.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// The old reader's read-aloud bar, which starts the voice as it opens.
class TtsPlayerBar extends ConsumerStatefulWidget {
  final String htmlContent;
  final VoidCallback onClose;

  final int Function()? startParagraph;

  const TtsPlayerBar({
    super.key,
    required this.htmlContent,
    required this.onClose,
    this.startParagraph,
  });

  @override
  ConsumerState<TtsPlayerBar> createState() => _TtsPlayerBarState();
}

class _TtsPlayerBarState extends ConsumerState<TtsPlayerBar> {
  final _tts = NovelTtsService.instance;
  TtsState _state = TtsState.stopped;
  int _currentIndex = 0;
  int _totalParagraphs = 0;
  StreamSubscription<TtsState>? _stateSub;
  StreamSubscription<int>? _indexSub;
  StreamSubscription<String>? _errorSub;

  @override
  void initState() {
    super.initState();
    _stateSub = _tts.stateStream.listen((s) {
      if (mounted) {
        setState(() => _state = s);
        if (s == TtsState.stopped) {
          widget.onClose();
        }
      }
    });
    _indexSub = _tts.paragraphIndexStream.listen((i) {
      if (mounted) setState(() => _currentIndex = i);
    });
    _errorSub = _tts.errorStream.listen((message) {
      if (mounted) botToast(context.l10n.tts_error(message), second: 3);
    });
    _initAndPlay();
  }

  Future<void> _initAndPlay() async {
    _tts
      ..setSpeed(ref.read(ttsSpeechRateStateProvider))
      ..setPitch(ref.read(ttsPitchStateProvider))
      ..setLanguage(ref.read(ttsLanguageStateProvider))
      ..setSkipAmount(
        Duration(seconds: ref.read(defaultDoubleTapToSkipLengthStateProvider)),
      );
    final paragraphs = extractParagraphs(widget.htmlContent);
    if (paragraphs.isEmpty) {
      botToast(context.l10n.book_nothing_to_read, second: 3);
      widget.onClose();
      return;
    }
    setState(() => _totalParagraphs = paragraphs.length);
    await _tts.speak(
      widget.htmlContent,
      startIndex: widget.startParagraph?.call() ?? 0,
      paragraphs: paragraphs,
    );
  }

  // The reader stops the voice when the bar closes or the chapter is left,
  // but not when it's handed to the next chapter.
  @override
  void dispose() {
    _stateSub?.cancel();
    _indexSub?.cancel();
    _errorSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s12,
        vertical: ShioriSpace.s8,
      ),
      decoration: BoxDecoration(
        color: context.shiori.color.ink2,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_totalParagraphs > 0)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(ShioriShape.card),
              ),
              child: LinearProgressIndicator(
                value: _totalParagraphs > 0
                    ? (_currentIndex + 1) / _totalParagraphs
                    : 0,
                minHeight: 3,
                backgroundColor: context.shiori.color.accent.withValues(
                  alpha: 0.1,
                ),
                valueColor: AlwaysStoppedAnimation<Color>(
                  context.shiori.color.accentInk,
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s8,
              vertical: ShioriSpace.s4,
            ),
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                Icon(
                  Symbols.record_voice_over_rounded,
                  fill: 1,
                  color: context.shiori.color.accentInk,
                  size: 20,
                ),
                const SizedBox(width: ShioriSpace.s8),

                Expanded(
                  child: WholeText(
                    _totalParagraphs > 0
                        ? context.l10n.tts_paragraph_progress(
                            '${_currentIndex + 1}',
                            '$_totalParagraphs',
                          )
                        : context.l10n.tts,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: context.shiori.color.fg,
                    ),
                    maxLines: 2,
                  ),
                ),

                const ReadAloudSkipButton(forward: false),

                IconButton(
                  onPressed: () => _tts.skipPrevious(),
                  icon: const Icon(Symbols.skip_previous_rounded, fill: 1),
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(
                    minWidth: context.shiori.density.minTarget,
                    minHeight: context.shiori.density.minTarget,
                  ),
                  tooltip: context.l10n.tts_previous,
                ),

                IconButton(
                  onPressed: _tts.toggle,
                  icon: Icon(
                    fill: 1,
                    _state == TtsState.playing
                        ? Symbols.pause_rounded
                        : Symbols.play_arrow_rounded,
                  ),
                  iconSize: 28,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(
                    minWidth: context.shiori.density.minTarget,
                    minHeight: context.shiori.density.minTarget,
                  ),
                  color: context.shiori.color.accentInk,
                  tooltip: _state == TtsState.playing
                      ? context.l10n.tts_pause
                      : context.l10n.tts_play,
                ),

                IconButton(
                  onPressed: () => _tts.skipNext(),
                  icon: const Icon(Symbols.skip_next_rounded, fill: 1),
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(
                    minWidth: context.shiori.density.minTarget,
                    minHeight: context.shiori.density.minTarget,
                  ),
                  tooltip: context.l10n.tts_next,
                ),

                const ReadAloudSkipButton(forward: true),

                IconButton(
                  onPressed: () async {
                    await _tts.stop();
                    widget.onClose();
                  },
                  icon: const Icon(Symbols.stop_rounded, fill: 1),
                  iconSize: 24,
                  padding: EdgeInsets.zero,
                  constraints: BoxConstraints(
                    minWidth: context.shiori.density.minTarget,
                    minHeight: context.shiori.density.minTarget,
                  ),
                  tooltip: context.l10n.tts_stop,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
