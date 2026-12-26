import 'package:flutter/services.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/providers/color_sets.dart';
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
    // The app's own colors: the chosen ones may be what could not be read.
    ThemeData themed(Brightness brightness) => buildShioriTheme(
      brightness: brightness,
      colors: brightness == Brightness.light
          ? appColorSets.first.light
          : appColorSets.first.dark,
      tintSurfaces: false,
      blendLevel: 0,
      density: ShioriDensity.phone,
    );
    return MaterialApp(
      theme: themed(Brightness.light),
      darkTheme: themed(Brightness.dark),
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
                      textAlign: TextAlign.center,
                      style: context.shiori.caption,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      children: [
                        ShioriButton.secondary(
                          onPressed: () =>
                              Clipboard.setData(ClipboardData(text: error)),
                          label: l10n.copy_error,
                        ),
                        ShioriButton(onPressed: onRetry, label: l10n.retry),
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
