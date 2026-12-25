import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:shiori/shiori.dart';

/// The page moving by itself (assets/reader/autoscroll.js) and the control over it.
class BookAutoScroll {
  BookAutoScroll(
    this.page,
    this.context,
    this.ref, {
    required this.held,
    required this.changed,
  });

  final BookPage page;
  final BuildContext context;
  final WidgetRef ref;

  /// Null where the page is not there to be told.
  final bool? Function() held;
  final VoidCallback changed;

  bool on = false;
  bool paused = false;
  bool control = false;
  Timer? _hide;
  String? _sent;

  static const slowest = 40;
  static const fastest = 800;
  static const step = 20;

  static const _awake = 'autoScroll';

  void start() {
    KeepAwake.hold(_awake);
    on = true;
    paused = false;
    changed();
    showControl();
  }

  void stop() {
    if (!on) return;
    _hide?.cancel();
    KeepAwake.release(_awake);
    on = false;
    changed();
    send();
  }

  /// The control goes again, unless paused from it or a screen reader is on.
  void showControl() {
    _hide?.cancel();
    control = true;
    changed();
    if (paused || MediaQuery.accessibleNavigationOf(context)) return;
    _hide = Timer(const Duration(seconds: 4), () {
      if (!context.mounted) return;
      control = false;
      changed();
    });
  }

  void togglePause() {
    paused = !paused;
    changed();
    showControl();
  }

  void speed(int words) {
    ref
        .read(bookReaderOptionsProvider.notifier)
        .set(
          (o) => o.autoScrollWpm = (o.autoScrollWpm + words).clamp(
            slowest,
            fastest,
          ),
        );
    showControl();
  }

  void send() {
    final held = this.held();
    if (held == null) return;
    final state = {
      'on': on,
      'wpm': ref.read(bookReaderOptionsProvider).autoScrollWpm,
      'hold': paused || held,
    };
    final json = jsonEncode(state);
    // A page never told to move needs no telling to stop.
    if (json == _sent || !on && _sent == null) return;
    _sent = json;
    unawaited(page.call('autoScroll', [state]));
  }

  /// The page was loaded again, and knows nothing of it.
  void reset() {
    _sent = null;
    stop();
  }

  void close() {
    _hide?.cancel();
    KeepAwake.release(_awake);
  }
}

class BookAutoBar extends ConsumerWidget {
  const BookAutoBar({super.key, required this.auto, required this.colors});

  final BookAutoScroll auto;
  final BookTheme colors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final wpm = ref.watch(bookReaderOptionsProvider).autoScrollWpm;
    Widget button(String label, IconData icon, VoidCallback? onPressed) =>
        IconButton(
          tooltip: label,
          icon: Icon(icon, fill: 1),
          onPressed: onPressed,
        );
    return Padding(
      padding: bookFloatingRoom,
      child: BookGlass(
        page: colors,
        child: IconTheme.merge(
          data: IconThemeData(color: colors.fg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                button(
                  l10n.book_auto_slower,
                  Symbols.remove_rounded,
                  wpm > BookAutoScroll.slowest
                      ? () => auto.speed(-BookAutoScroll.step)
                      : null,
                ),
                button(
                  auto.paused ? l10n.resume : l10n.pause,
                  auto.paused
                      ? Symbols.play_arrow_rounded
                      : Symbols.pause_rounded,
                  auto.togglePause,
                ),
                button(
                  l10n.book_auto_faster,
                  Symbols.add_rounded,
                  wpm < BookAutoScroll.fastest
                      ? () => auto.speed(BookAutoScroll.step)
                      : null,
                ),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      l10n.book_auto_wpm(wpm),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.fg),
                    ),
                  ),
                ),
                button(l10n.stop, Symbols.stop_rounded, auto.stop),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
