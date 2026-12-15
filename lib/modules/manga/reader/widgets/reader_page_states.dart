import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_interactive_region.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:shiori/shiori.dart';

/// A page on its way: the accent ring filling as the bytes arrive, the share
/// on the reader's label once it is known.
///
/// It was Material's ring spinning slowly round, the share left unsaid.
/// Drawn over the page's ground, whatever colour the reader set it to: the
/// ring is the accent and the label carries its own scrim.
///
/// Nothing shows for the first [delay]: a page already on disk decodes in
/// less, and the ring only flashed up and went.
class ReaderPageLoading extends StatefulWidget {
  const ReaderPageLoading({
    super.key,
    required this.progress,
    this.delay = defaultDelay,
  });

  /// From 0 to 1; 0 while the size is not known.
  final double progress;

  final Duration delay;

  static const defaultDelay = Duration(milliseconds: 250);

  @override
  State<ReaderPageLoading> createState() => _ReaderPageLoadingState();
}

class _ReaderPageLoadingState extends State<ReaderPageLoading> {
  late bool _shown = widget.delay == Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (!_shown) {
      _timer = Timer(widget.delay, () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shown) return const SizedBox.shrink();
    final progress = widget.progress;
    final tokens = context.shiori;
    final known = progress > 0 && progress.isFinite;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: ShioriSpace.s12,
        children: [
          SizedBox.square(
            dimension: tokens.scaled(36),
            child: TweenAnimationBuilder<double>(
              duration: ShioriMotion.of(context, ShioriMotion.standard),
              curve: ShioriMotion.standardCurve,
              tween: Tween(end: known ? progress.clamp(0.0, 1.0) : 0),
              builder: (context, value, _) => CircularProgressIndicator(
                value: known ? value : null,
                strokeWidth: 3.5,
                strokeCap: StrokeCap.round,
                color: tokens.color.accent,
                backgroundColor: known ? ShioriScrim.underText : null,
              ),
            ),
          ),
          if (known) ShioriOverlayLabel('${(progress * 100).round()}%'),
        ],
      ),
    );
  }
}

/// How a page that keeps failing has its chapter's pages fetched again: their
/// links may no longer work. Null for a local title, which has no links.
class ReloadChapter extends InheritedWidget {
  const ReloadChapter({super.key, required this.reload, required super.child});

  final VoidCallback? reload;

  static VoidCallback? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReloadChapter>()?.reload;

  @override
  bool updateShouldNotify(ReloadChapter oldWidget) =>
      (reload == null) != (oldWidget.reload == null);
}

/// A page that would not load: what happened and the way to try again, on a
/// card of its own so it reads on a white page as on a black one.
///
/// The message used to be white text at 70 %, lost on a white or grey
/// reader background.
class ReaderPageError extends StatelessWidget {
  const ReaderPageError({super.key, required this.page, required this.onRetry});

  final UChapDataPreload page;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final l10n = context.l10n;
    final reload = page.retried ? ReloadChapter.of(context) : null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(ShioriSpace.s16),
        child: Material(
          color: tokens.color.ink1.withValues(alpha: Alphas.chrome),
          borderRadius: BorderRadius.circular(ShioriShape.card),
          child: Padding(
            padding: const EdgeInsets.all(ShioriSpace.s16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: ShioriSpace.s12,
              children: [
                Icon(
                  Symbols.broken_image_rounded,
                  size: tokens.scaled(32),
                  color: tokens.color.fgMuted,
                ),
                Text(
                  l10n.image_loading_error,
                  textAlign: TextAlign.center,
                  style: tokens.text.body.copyWith(color: tokens.color.fg),
                ),
                // The page's taps turn pages; the buttons keep their own.
                ReaderInteractiveRegion(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: ShioriSpace.s8,
                    children: [
                      ShioriButton(
                        icon: Symbols.refresh_rounded,
                        label: l10n.retry,
                        onPressed: () {
                          page.retried = true;
                          onRetry();
                        },
                      ),
                      if (reload != null)
                        ShioriButton.quiet(
                          label: l10n.reload_chapter,
                          onPressed: reload,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
