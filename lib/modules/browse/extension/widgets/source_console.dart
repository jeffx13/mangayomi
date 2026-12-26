// shiori-file: a terminal: its black and its colours are a terminal's, not the app's
import 'dart:async';

import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/log/log.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// What a source prints while its code is open, the last 200 lines.
class SourceLog extends ValueNotifier<List<(LoggerLevel, String, DateTime)>> {
  SourceLog() : super([]) {
    useLogger = true;
    _subscription = Logger.logStreamController.stream.listen((event) async {
      _add(event);
      try {
        // Wait for the frame to complete so maxScrollExtent is updated
        await WidgetsBinding.instance.endOfFrame;
        if (scroll.hasClients) {
          scroll.jumpTo(scroll.position.maxScrollExtent);
        }
      } catch (_) {}
    });
  }

  static const _maxLines = 200;

  final scroll = ScrollController();
  // The app's own stream: cancelled here, never closed.
  late final StreamSubscription _subscription;

  void _add((LoggerLevel, String, DateTime) line) {
    final lines = List.of(value);
    if (lines.length >= _maxLines) lines.removeAt(0);
    lines.add(line);
    value = lines;
  }

  void clear() => value = [];

  @override
  void dispose() {
    _subscription.cancel();
    value.clear();
    scroll.dispose();
    useLogger = false;
    super.dispose();
  }
}

/// The source's logs as they come, on a terminal's black.
class SourceConsole extends StatelessWidget {
  const SourceConsole({super.key, required this.log});

  final SourceLog log;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        border: Border.all(color: tokens.color.hairline),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ShioriSpace.s12,
              ShioriSpace.s4,
              ShioriSpace.s4,
              ShioriSpace.s4,
            ),
            child: Row(
              spacing: ShioriSpace.s8,
              children: [
                const Icon(
                  Symbols.terminal_rounded,
                  size: 18,
                  color: Colors.white,
                ),
                Expanded(
                  child: Text(
                    context.l10n.code_console,
                    style: tokens.text.meta.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Symbols.clear_all_rounded, size: 18),
                  color: Colors.white,
                  tooltip: context.l10n.clear_logs,
                  onPressed: log.clear,
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: Colors.white.withValues(alpha: Alphas.hairline),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: log,
              builder: (context, logs, child) => logs.isEmpty
                  ? Center(
                      child: Text(
                        context.l10n.code_no_logs,
                        style: tokens.text.meta.copyWith(
                          color: Colors.white.withValues(
                            alpha: Alphas.secondary,
                          ),
                        ),
                      ),
                    )
                  : SuperListView.separated(
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        color: Colors.white.withValues(alpha: Alphas.tint),
                      ),
                      controller: log.scroll,
                      padding: const EdgeInsets.all(ShioriSpace.s12),
                      itemCount: logs.length,
                      itemBuilder: (context, index) {
                        final (level, message, _) = logs[index];
                        final info = level == LoggerLevel.info;
                        // A terminal's own colours, kept from before.
                        final color = info ? Colors.yellow : Colors.blueAccent;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: ShioriSpace.s4,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: ShioriSpace.s8,
                            children: [
                              Icon(
                                info
                                    ? Symbols.info_rounded
                                    : Symbols.bug_report_rounded,
                                size: 14,
                                color: color,
                              ),
                              Expanded(
                                child: SelectableText(
                                  message,
                                  style: tokens.text.badge.copyWith(
                                    fontFamily: 'monospace',
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
