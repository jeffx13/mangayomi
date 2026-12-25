import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/extension/widgets/update_extension.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:shiori/shiori.dart';

/// Why a source's list did not open, with Retry and the site in the web view,
/// the way past a Cloudflare check.
class SourceListError extends ConsumerWidget {
  const SourceListError({
    super.key,
    required this.source,
    required this.error,
    required this.stackTrace,
    required this.onUpdated,
    required this.onRetry,
    required this.onWebView,
  });

  final Source source;
  final Object error;
  final StackTrace stackTrace;

  /// The extension was updated from here.
  final VoidCallback onUpdated;
  final VoidCallback onRetry;
  final VoidCallback onWebView;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final problem = sourceProblem(error);
    return ErrorState(
      message: problem.text(l10n),
      advice: problem.advice(l10n),
      // The stack too in developer mode, to see where it broke.
      detail: checkOf(error) == null && ref.watch(developerModeStateProvider)
          ? '$error\n\n$stackTrace'
          : error,
      action: updateSourceAction(source, onUpdated: onUpdated),
      onRetry: onRetry,
      secondaryLabel: l10n.webview,
      secondaryIcon: Symbols.public_rounded,
      onSecondary: onWebView,
    );
  }
}
