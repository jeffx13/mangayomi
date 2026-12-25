import 'package:flutter/services.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/utils/startup_error_hint.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Why the app could not start, to copy, with a way to try again.
class StartupErrorApp extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const StartupErrorApp({
    super.key,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Symbols.error_outline_rounded,
                      fill: 1,
                      size: 64,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.startup_failed,
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    if (startupErrorHint(error) case final hint?) ...[
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Text(hint, textAlign: TextAlign.center),
                      ),
                    ],
                    const SizedBox(height: 8),
                    SelectableText(
                      error,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      children: [
                        OutlinedButton(
                          onPressed: () =>
                              Clipboard.setData(ClipboardData(text: error)),
                          child: Text(l10n.copy_error),
                        ),
                        FilledButton(
                          onPressed: onRetry,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
