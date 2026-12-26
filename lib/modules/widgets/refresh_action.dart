import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// An app bar's Refresh, where there is no touch to pull a list down with.
/// Takes no room elsewhere.
class RefreshAction extends StatefulWidget {
  const RefreshAction({super.key, required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  State<RefreshAction> createState() => _RefreshActionState();
}

class _RefreshActionState extends State<RefreshAction> {
  bool _running = false;

  Future<void> _run() async {
    setState(() => _running = true);
    try {
      await widget.onRefresh();
    } catch (e, stack) {
      toastError(e, stack: stack, source: 'refresh');
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isDesktop && !isTv) return const SizedBox.shrink();
    if (_running) {
      return const Padding(
        padding: EdgeInsets.all(ShioriSpace.s16),
        child: ShioriLoading.inline(),
      );
    }
    return IconButton(
      tooltip: context.l10n.refresh,
      onPressed: _run,
      icon: Icon(Symbols.refresh_rounded, color: context.shiori.color.fgMuted),
    );
  }
}
