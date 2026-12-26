import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_page_theme.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';
import 'package:mangayomi/utils/extensions/others.dart' show FileFormatter;
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';

class BookFailureView extends StatelessWidget {
  const BookFailureView({
    super.key,
    required this.colors,
    required this.message,
    this.advice,
    this.cause,
    required this.problem,
    required this.inLibrary,
    required this.onRetry,
    required this.onFolders,
    required this.onDetails,
    required this.onRemove,
  });

  final BookTheme colors;
  final String message;
  final String? advice;
  final String? cause;
  final LocalFileProblem? problem;

  final bool inLibrary;
  final VoidCallback onRetry;
  final VoidCallback onFolders;
  final VoidCallback onDetails;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final folder = switch (problem) {
      LocalFileProblem.folderNotSetUp => l10n.set_up_folders,
      LocalFileProblem.folderUnreachable => l10n.repick_folder,
      _ => null,
    };
    final missing = problem == LocalFileProblem.missing;
    return Theme(
      data: bookPageTheme(context, colors),
      child: ErrorState(
        message: message,
        advice: advice,
        detail: cause,
        action: folder == null
            ? null
            : ShioriButton(
                label: folder,
                autofocus: isTv,
                onPressed: onFolders,
              ),
        onRetry: folder == null ? onRetry : null,
        secondaryLabel: missing ? l10n.details : null,
        onSecondary: missing ? onDetails : null,
        more: missing && inLibrary
            ? ShioriButton.quiet(
                label: l10n.remove_from_library,
                onPressed: onRemove,
              )
            : null,
      ),
    );
  }
}

class BookLoadingView extends StatelessWidget {
  const BookLoadingView({
    super.key,
    required this.colors,
    required this.download,
    this.fetched,
    required this.onCancel,
  });

  final double? fetched;

  final BookTheme colors;
  final ({String path, int? size})? download;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final download = this.download;
    return Theme(
      data: bookPageTheme(context, colors),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(value: fetched, color: colors.faint),
            if (download != null) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  download.size == null
                      ? l10n.book_downloading_name(p.basename(download.path))
                      : l10n.book_downloading(
                          p.basename(download.path),
                          download.size!.formattedFileSize(),
                        ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.fg),
                ),
              ),
              TextButton(onPressed: onCancel, child: Text(l10n.cancel)),
            ],
          ],
        ),
      ),
    );
  }
}
