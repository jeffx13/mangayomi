import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/more/widgets/incognito_mode_widget.dart';
import 'package:mangayomi/providers/downloaded_only_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

class DownloadedOnlyBar extends StatelessWidget {
  const DownloadedOnlyBar({super.key, required this.downloadedOnly});

  final bool downloadedOnly;

  @override
  Widget build(BuildContext context) => _ModeBar(
    visible: downloadedOnly,
    fill: context.shiori.color.fgMuted,
    label: context.l10n.downloaded_only,
    set: (container, on) => container
        .read(downloadedOnlyStateProvider.notifier)
        .setDownloadedOnly(on),
  );
}

class IncognitoModeBar extends StatelessWidget {
  const IncognitoModeBar({super.key, required this.incognitoMode});

  final bool incognitoMode;

  @override
  Widget build(BuildContext context) => _ModeBar(
    visible: incognitoMode,
    fill: context.shiori.color.accentInk,
    label: context.l10n.incognito_mode,
    set: setIncognito,
  );
}

/// A band while a mode is on; a tap on its label ends it, not on the status
/// bar, where the iPhone's tap goes to the top.
class _ModeBar extends StatelessWidget {
  const _ModeBar({
    required this.visible,
    required this.fill,
    required this.label,
    required this.set,
  });

  final bool visible;
  final Color fill;
  final String label;

  /// Turns the mode on or off.
  final void Function(ProviderContainer container, bool on) set;

  void _end(BuildContext context) {
    // Undo may be tapped once this band has left the tree.
    final container = ProviderScope.containerOf(context);
    final l10n = context.l10n;
    set(container, false);
    botToast(
      l10n.mode_turned_off(label),
      actions: [ShioriToastAction(l10n.undo, () => set(container, true))],
    );
  }

  @override
  Widget build(BuildContext context) {
    final onFill = ShioriColors.onFill(fill);
    final bar = Material(
      child: AnimatedContainer(
        // The status bar, then a line for the label; the page below drops the
        // status bar's padding, since the band takes it.
        height: visible
            ? MediaQuery.paddingOf(context).top +
                  2 * ShioriSpace.s8 +
                  MediaQuery.textScalerOf(context).scale(20)
            : 0,
        curve: Curves.easeIn,
        duration: ShioriMotion.fast,
        color: fill,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: visible ? () => _end(context) : null,
                child: Padding(
                  padding: const EdgeInsets.all(ShioriSpace.s8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: ShioriSpace.s8,
                    children: [
                      Text(label, style: TextStyle(color: onFill)),
                      Icon(
                        Symbols.close_rounded,
                        size: ShioriSpace.s16,
                        color: onFill,
                        semanticLabel: context.l10n.close,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (!visible) return bar;
    final darkIcons = onFill.computeLuminance() < 0.5;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: darkIcons
          ? SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
            )
          : SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
            ),
      child: bar,
    );
  }
}
