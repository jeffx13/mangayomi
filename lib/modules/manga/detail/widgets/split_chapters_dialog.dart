import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// Asks whether to split an imported EPUB into one chapter per file: true to
/// split, false to import it whole, null when the user backs out (Cancel, a
/// tap outside, the back gesture). Shared by the detail page's tablet header
/// and its non-tablet [MangaInfoHeader] "add chapters" buttons.
Future<bool?> showSplitChaptersDialog(BuildContext context) {
  final l10n = l10nLocalizations(context)!;
  return showDialog<bool>(
    context: context,
    builder: (context) => ShioriDialog(
      title: l10n.split_epub_chapters,
      content: Text(l10n.split_epub_chapters_description),
      actions: [
        ShioriButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        ShioriButton.secondary(
          label: l10n.dont_split_epub_chapters,
          onPressed: () => Navigator.pop(context, false),
        ),
        ShioriButton(
          label: l10n.split_epub_chapters,
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    ),
  );
}
